import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:libclash_vpn_service/vpn_service.dart';
import 'package:wmimo/app/modules/diversion_template_manager.dart';
import 'package:wmimo/app/modules/profile_manager.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/profile_merger.dart';
import 'package:wmimo/app/utils/proxy_node_loader.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('ProfileMerger multi-subscription aggregation', () {
    const yamlA = '''
proxies:
  - name: "🇭🇰 HK 01"
    type: ss
    server: 1.1.1.1
    port: 443
    cipher: aes-128-gcm
    password: secret
  - name: "SharedNode"
    type: trojan
    server: 1.1.1.2
    port: 443
    password: pass
rules:
  - DOMAIN-SUFFIX,openai.com,AI
  - GEOIP,CN,DIRECT
  - MATCH,Proxy
''';

    const yamlB = '''
proxies:
  - name: "SharedNode"
    type: vmess
    server: 2.2.2.1
    port: 8443
    uuid: 11111111-1111-1111-1111-111111111111
    alterId: 0
  - name: "🇯🇵 Tokyo 01"
    type: vless
    server: 2.2.2.2
    port: 443
    uuid: 22222222-2222-2222-2222-222222222222
rule-providers:
  reject:
    type: http
    behavior: domain
    url: https://example.com/reject.yaml
    path: ./ruleset/reject.yaml
rules:
  - RULE-SET,reject,REJECT
  - DOMAIN-SUFFIX,claude.ai,CustomAI
  - IP-CIDR,10.0.0.0/8,DIRECT,no-resolve
  - MATCH,Proxy
''';

    test('merges nodes with prefixes, deduplicates names, creates per-source, region, and round-robin load-balance groups', () {
      const yamlDupWithinA = '''
proxies:
  - name: "🇭🇰 HK 01"
    type: ss
    server: 1.1.1.1
    port: 443
    cipher: aes-128-gcm
    password: secret
  - name: "🇭🇰 HK 01"
    type: ss
    server: 1.1.1.3
    port: 443
    cipher: aes-128-gcm
    password: secret
''';

      final result = ProfileMerger.merge(
        sources: const [
          MergeSourceInput(
            id: 'a.yaml',
            name: 'Airport [US] One',
            yamlContent: yamlDupWithinA,
          ),
          MergeSourceInput(
            id: 'b.yaml',
            name: 'Airport Two',
            yamlContent: yamlB,
          ),
        ],
      );

      expect(result.totalProxies, 4);
      expect(result.sourceProxyCounts['a.yaml'], 2);
      expect(result.sourceProxyCounts['b.yaml'], 2);

      final parsed = loadYaml(result.yamlContent) as YamlMap;
      final proxies = (parsed['proxies'] as YamlList).cast<YamlMap>();
      final proxyNames = proxies.map((p) => p['name'].toString()).toList();

      expect(proxyNames, contains('[Airport (US) One] 🇭🇰 HK 01'));
      expect(proxyNames, contains('[Airport (US) One] 🇭🇰 HK 01 #2'));
      expect(proxyNames, contains('[Airport Two] SharedNode'));
      expect(proxyNames, contains('[Airport Two] 🇯🇵 Tokyo 01'));

      final groups = (parsed['proxy-groups'] as YamlList).cast<YamlMap>();
      final groupMap = {for (final g in groups) g['name'].toString(): g};

      expect(groupMap.containsKey('节点选择'), isTrue);
      expect(groupMap.containsKey('自动选择'), isTrue);
      expect(groupMap.containsKey('负载均衡'), isTrue);
      expect(groupMap.containsKey('故障转移'), isTrue);
      expect(groupMap.containsKey('📦 Airport (US) One'), isTrue);
      expect(groupMap.containsKey('📦 Airport Two'), isTrue);
      expect(groupMap.containsKey('🇭🇰 香港节点'), isTrue);
      expect(groupMap.containsKey('🇯🇵 日本节点'), isTrue);
      // Should NOT classify [Airport (US) One] nodes into US region based on source tag!
      expect(groupMap.containsKey('🇺🇸 美国节点'), isFalse);

      final lbGroup = groupMap['负载均衡']!;
      expect(lbGroup['type'], 'load-balance');
      expect(lbGroup['strategy'], 'round-robin');
      expect(
        (groupMap['节点选择']!['proxies'] as YamlList).toList(),
        containsAll(['自动选择', '负载均衡', '故障转移', '📦 Airport (US) One', '📦 Airport Two']),
      );

      final rules = (parsed['rules'] as YamlList).map((e) => e.toString()).toList();
      expect(rules, contains('MATCH,节点选择'));
    });

    test('copies selected rule source, rule-providers, and synthesizes referenced rule target groups', () {
      final result = ProfileMerger.merge(
        sources: const [
          MergeSourceInput(id: 'a.yaml', name: 'SubA', yamlContent: yamlA),
          MergeSourceInput(id: 'b.yaml', name: 'SubB', yamlContent: yamlB),
        ],
        ruleSourceId: 'b.yaml',
      );

      final parsed = loadYaml(result.yamlContent) as YamlMap;
      expect(parsed['rule-providers'], isA<YamlMap>());
      expect((parsed['rule-providers'] as YamlMap).containsKey('reject'), isTrue);

      final rules = (parsed['rules'] as YamlList).map((e) => e.toString()).toList();
      expect(rules, contains('RULE-SET,reject,REJECT'));
      expect(rules, contains('DOMAIN-SUFFIX,claude.ai,CustomAI'));
      expect(rules, contains('MATCH,Proxy'));

      final groups = (parsed['proxy-groups'] as YamlList).cast<YamlMap>();
      final groupNames = groups.map((g) => g['name'].toString()).toSet();
      expect(groupNames, contains('CustomAI'));
      expect(groupNames, contains('Proxy'));
      expect(groupNames, contains('GLOBAL'));
    });

    test('handles empty/invalid source with warning and throws when all sources lack proxies', () {
      final partial = ProfileMerger.merge(
        sources: const [
          MergeSourceInput(id: 'bad.yaml', name: 'Broken', yamlContent: 'not: [valid: yaml'),
          MergeSourceInput(id: 'good.yaml', name: 'Good', yamlContent: yamlA),
        ],
      );
      expect(partial.totalProxies, 2);
      expect(partial.warnings, isNotEmpty);

      expect(
        () => ProfileMerger.merge(
          sources: const [
            MergeSourceInput(id: 'empty.yaml', name: 'Empty', yamlContent: 'mixed-port: 7890'),
          ],
        ),
        throwsFormatException,
      );
    });

    test('extractSourceTag and extractAvailableSources parse prefixed node names accurately', () {
      expect(ProfileMerger.extractSourceTag('[Airport A] HK 01'), 'Airport A');
      expect(ProfileMerger.extractSourceTag('[Sub 2] 日本 Tokyo'), 'Sub 2');
      expect(ProfileMerger.extractSourceTag('HK 01 Regular Node'), isNull);

      final sources = ProfileMerger.extractAvailableSources([
        '自动选择',
        '[Alpha] Node 1',
        '[Beta] Node 2',
        '[Alpha] Node 3',
        'NoTag Node',
      ]);
      expect(sources, ['Alpha', 'Beta']);
    });
  });

  group('Load-balance strategy & backwards-compatible serialization', () {
    test('ProxyGroupTemplate defaults and roundtrips load-balance strategy cleanly', () {
      final legacy = ProxyGroupTemplate();
      legacy.fromJson({'name': 'LB', 'type': 'load-balance', 'proxies': ['n1']});
      expect(legacy.strategy, 'round-robin');

      final consistent = ProxyGroupTemplate(
        name: 'StickyLB',
        type: 'load-balance',
        strategy: 'consistent-hashing',
        proxies: ['n1', 'n2'],
      );
      final encoded = consistent.toJson();
      expect(encoded['strategy'], 'consistent-hashing');

      final cloned = consistent.clone();
      expect(cloned.strategy, 'consistent-hashing');

      final selector = ProxyGroupTemplate(
        name: 'Manual',
        type: 'select',
        strategy: 'round-robin',
      );
      expect(selector.toJson().containsKey('strategy'), isFalse);
    });

    test('ProfileSetting & SettingConfig serialize new fields and stay compatible with legacy JSON', () {
      final legacyProfile = ProfileSetting();
      legacyProfile.fromJson({'id': 'old.yaml', 'remark': 'Old', 'url': 'https://a.com'});
      expect(legacyProfile.isMerged(), isFalse);
      expect(legacyProfile.getType(), 'URL');
      expect(legacyProfile.isRemote(), isTrue);

      final mergedProfile = ProfileSetting(id: 'merged_1.yaml', remark: 'All')
        ..mergedSourceIds = ['s1.yaml', 's2.yaml']
        ..mergedRuleSourceId = 's1.yaml';
      final json = mergedProfile.toJson();
      final restored = ProfileSetting()..fromJson(json);
      expect(restored.isMerged(), isTrue);
      expect(restored.getType(), 'Merged');
      expect(restored.isRemote(), isFalse);
      expect(restored.mergedSourceIds, ['s1.yaml', 's2.yaml']);
      expect(restored.mergedRuleSourceId, 's1.yaml');

      final cloned = restored.clone();
      expect(cloned.mergedSourceIds, ['s1.yaml', 's2.yaml']);
      expect(cloned.mergedRuleSourceId, 's1.yaml');

      final legacySetting = SettingConfig();
      legacySetting.fromJson({'log_level': 'info'});
      expect(legacySetting.keepVpnOnTaskRemoved, isTrue);

      legacySetting.keepVpnOnTaskRemoved = false;
      final restoredSetting = SettingConfig();
      final decodedSettingJson =
          jsonDecode(jsonEncode(legacySetting.toJson())) as Map<String, dynamic>;
      restoredSetting.fromJson(decodedSettingJson);
      expect(restoredSetting.keepVpnOnTaskRemoved, isFalse);

      final vpnCfg = VpnServiceConfig();
      expect(vpnCfg.tun_mtu, 1500);
      expect(vpnCfg.keep_vpn_on_task_removed, isTrue);
      vpnCfg.tun_mtu = 9000;
      vpnCfg.keep_vpn_on_task_removed = false;
      final restoredVpnCfg = VpnServiceConfig()
        ..fromJson(jsonDecode(jsonEncode(vpnCfg.toJson())) as Map<String, dynamic>);
      expect(restoredVpnCfg.tun_mtu, 9000);
      expect(restoredVpnCfg.keep_vpn_on_task_removed, isFalse);
    });

    test('ProxyNodeLoader.ensureProfileHasProxyGroups synthesizes round-robin load-balance group', () async {
      final tempDir = await Directory.systemTemp.createTemp('wmimo_lb_loader_');
      try {
        final file = File('${tempDir.path}/sub.yaml');
        await file.writeAsString('''
proxies:
  - name: "HK 1"
    type: ss
    server: 1.1.1.1
    port: 443
    cipher: aes-128-gcm
    password: pass
rules:
  - MATCH,节点选择
''');
        await ProxyNodeLoader.ensureProfileHasProxyGroups(file.path);
        final parsed = loadYaml(await file.readAsString()) as YamlMap;
        final groups = (parsed['proxy-groups'] as YamlList).cast<YamlMap>();
        final lb = groups.firstWhere((g) => g['name'] == '负载均衡');
        expect(lb['type'], 'load-balance');
        expect(lb['strategy'], 'round-robin');
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
