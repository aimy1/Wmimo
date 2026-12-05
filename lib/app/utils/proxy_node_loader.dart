import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';
import 'package:yaml_writer/yaml_writer.dart';
import 'package:wmimo/app/clash/clash_http_api.dart';
import 'package:wmimo/app/modules/profile_manager.dart';
import 'package:wmimo/app/utils/path_utils.dart';
import 'package:wmimo/app/utils/subscription_converter.dart';

class _ProfileCacheEntry {
  final DateTime modified;
  final int size;
  final List<ClashProxiesNode> nodes;

  _ProfileCacheEntry({
    required this.modified,
    required this.size,
    required this.nodes,
  });
}

class _ProfileCountEntry {
  final DateTime modified;
  final int size;
  final int count;

  _ProfileCountEntry({
    required this.modified,
    required this.size,
    required this.count,
  });
}

class ProxyNodeLoader {
  static final Map<String, _ProfileCacheEntry> _nodesCache = {};
  static final Map<String, _ProfileCountEntry> _nodeCountCache = {};
  static final RegExp _proxyGroupsHeader = RegExp(r'(?:^|\n)\s*proxy-groups\s*:', caseSensitive: false);

  /// Clears in-memory profile node cache
  static void clearCache([String? profileId]) {
    if (profileId != null) {
      _nodesCache.remove(profileId);
      _nodeCountCache.remove(profileId);
    } else {
      _nodesCache.clear();
      _nodeCountCache.clear();
    }
  }

  /// Fast non-allocating scanner to check if content already has a non-empty proxy-groups block
  static bool hasProxyGroups(String content) {
    int idx = content.indexOf('proxy-groups:');
    int startPos = -1;
    if (idx != -1) {
      startPos = idx + 'proxy-groups:'.length;
    } else {
      final match = _proxyGroupsHeader.firstMatch(content);
      if (match != null) {
        startPos = match.end;
      }
    }
    if (startPos == -1) return false;

    // Scan forward to see if there is at least one YAML list item ('-') under proxy-groups
    int pos = startPos;
    final len = content.length;
    while (pos < len) {
      final nextNewline = content.indexOf('\n', pos);
      final lineEnd = nextNewline == -1 ? len : nextNewline;
      final line = content.substring(pos, lineEnd).trim();
      pos = lineEnd + 1;

      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('-')) return true;
      // If we encounter another unindented top-level key without finding any items, then proxy-groups was empty
      if (!line.startsWith(' ') && !line.startsWith('\t')) {
        break;
      }
    }
    return false;
  }

  static final Map<String, Future<List<ClashProxiesNode>>> _loadingFutures = {};

  /// Load proxies and proxy groups from the currently active profile
  static Future<List<ClashProxiesNode>> loadCurrentProfileNodes() async {
    final current = ProfileManager.getCurrent();
    if (current == null) return [];
    return loadNodesFromProfile(current.id);
  }

  /// Load proxies and proxy groups from a specific profile ID
  static Future<List<ClashProxiesNode>> loadNodesFromProfile(String profileId) async {
    if (profileId.isEmpty) return [];

    if (_loadingFutures.containsKey(profileId)) {
      return _loadingFutures[profileId]!;
    }

    final future = _loadNodesFromProfileInternal(profileId);
    _loadingFutures[profileId] = future;
    try {
      return await future;
    } finally {
      _loadingFutures.remove(profileId);
    }
  }

  static Future<List<ClashProxiesNode>> _loadNodesFromProfileInternal(String profileId) async {
    try {
      final profilesDir = await PathUtils.profilesDir();
      final filePath = path.join(profilesDir, profileId);
      final file = File(filePath);

      if (!await file.exists()) {
        return [];
      }

      final stat = await file.stat();
      final cached = _nodesCache[profileId];
      if (cached != null &&
          cached.modified == stat.modified &&
          cached.size == stat.size) {
        return cached.nodes;
      }

      // Ensure profile has proxy-groups written into the file
      await ensureProfileHasProxyGroups(filePath);

      final freshStat = await file.stat();
      final content = await file.readAsString();
      if (content.trim().isEmpty) return [];

      final nodes = await Isolate.run(() => parseProfileContent(content));
      final leafCount = nodes.where((n) => n.all.isEmpty).length;
      _nodesCache[profileId] = _ProfileCacheEntry(
        modified: freshStat.modified,
        size: freshStat.size,
        nodes: nodes,
      );
      _nodeCountCache[profileId] = _ProfileCountEntry(
        modified: freshStat.modified,
        size: freshStat.size,
        count: leafCount,
      );
      return nodes;
    } catch (_) {
      return [];
    }
  }

  /// Fast lightweight node counter for subscription cards without rewriting files
  /// or constructing full YAML DOMs on the main UI thread.
  static Future<int> countNodesInProfile(String profileId) async {
    if (profileId.isEmpty) return 0;
    try {
      final profilesDir = await PathUtils.profilesDir();
      final filePath = path.join(profilesDir, profileId);
      final file = File(filePath);
      if (!await file.exists()) return 0;

      final stat = await file.stat();
      final cachedNodes = _nodesCache[profileId];
      if (cachedNodes != null &&
          cachedNodes.modified == stat.modified &&
          cachedNodes.size == stat.size) {
        return cachedNodes.nodes.where((n) => n.all.isEmpty).length;
      }
      final cachedCount = _nodeCountCache[profileId];
      if (cachedCount != null &&
          cachedCount.modified == stat.modified &&
          cachedCount.size == stat.size) {
        return cachedCount.count;
      }

      final count = await Isolate.run(() => _fastCountFileNodes(filePath));
      _nodeCountCache[profileId] = _ProfileCountEntry(
        modified: stat.modified,
        size: stat.size,
        count: count,
      );
      return count;
    } catch (_) {
      return 0;
    }
  }

  static int _fastCountFileNodes(String filePath) {
    try {
      final file = File(filePath);
      if (!file.existsSync()) return 0;
      var content = file.readAsStringSync();
      if (content.trim().isEmpty) return 0;
      if (!SubscriptionConverter.isClashYaml(content)) {
        final converted = SubscriptionConverter.convertToClashYaml(content);
        if (SubscriptionConverter.isClashYaml(converted)) {
          content = converted;
        }
      }
      final proxiesBlock = extractBlock(content, 'proxies');
      if (proxiesBlock.isEmpty) return 0;
      int count = 0;
      final lines = proxiesBlock.split('\n');
      for (final raw in lines) {
        final trimmed = raw.trimLeft();
        if (trimmed.startsWith('- ') || trimmed.startsWith('-{')) {
          count++;
        }
      }
      return count;
    } catch (_) {
      return 0;
    }
  }

  /// Checks if the YAML profile file contains proxy-groups, and if not, generates and appends them
  static Future<void> ensureProfileHasProxyGroups(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return;

      var content = await file.readAsString();
      if (content.trim().isEmpty) return;

      // Fast-path: if the file already contains non-empty proxy-groups, skip all heavy processing immediately
      if (hasProxyGroups(content)) {
        return;
      }

      // Preserve raw original subscription content in companion backup if not already present
      final origFile = File("$filePath.orig");
      if (!await origFile.exists()) {
        try {
          await file.copy(origFile.path);
        } catch (_) {}
      }

      final newContent = await Isolate.run(
        () => _synthesizeProfileProxyGroupsSync(content),
      );
      if (newContent != null && newContent.isNotEmpty && newContent != content) {
        await _atomicWrite(file, newContent);
      }
    } catch (_) {}
  }

  static String? _synthesizeProfileProxyGroupsSync(String rawContent) {
    try {
      var content = rawContent;
      // Automatically convert Base64 subscription or node URIs into valid Clash YAML
      final convertedYaml = SubscriptionConverter.convertToClashYaml(content);
      if (convertedYaml != content && SubscriptionConverter.isClashYaml(convertedYaml)) {
        content = convertedYaml;
      }

      content = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      if (hasProxyGroups(content)) {
        return content != rawContent ? content : null;
      }

      final proxiesList = extractProxiesList(content);
      if (proxiesList.isEmpty) return content != rawContent ? content : null;

      final List<String> allProxyNames = [];
      for (var item in proxiesList) {
        final name = item['name']?.toString() ?? "";
        if (name.isNotEmpty) {
          allProxyNames.add(name);
        }
      }

      if (allProxyNames.isEmpty) return content != rawContent ? content : null;

      final existingGroupsList = extractProxyGroupsList(content);
      if (existingGroupsList.isNotEmpty) {
        return content != rawContent ? content : null;
      }

      // Extract referenced target groups from 'rules:'
      final Set<String> ruleTargets = extractRuleTargets(content);

      // Region nodes classification
      final hkNodes = _filterNodes(allProxyNames, ["香港", "HK", "HONG KONG"]);
      final jpNodes = _filterNodes(allProxyNames, ["日本", "JP", "JAPAN", "东京", "大阪"]);
      final sgNodes = _filterNodes(allProxyNames, ["新加坡", "SG", "SINGAPORE", "狮城"]);
      final twNodes = _filterNodes(allProxyNames, ["台湾", "TW", "TAIWAN", "台北"]);
      final usNodes = _filterNodes(allProxyNames, ["美国", "US", "USA", "UNITED STATES"]);
      final krNodes = _filterNodes(allProxyNames, ["韩国", "KR", "KOREA", "首尔"]);
      final gbNodes = _filterNodes(allProxyNames, ["英国", "UK", "GB", "UNITED KINGDOM", "LONDON"]);
      final deNodes = _filterNodes(allProxyNames, ["德国", "DE", "GERMANY", "FRANKFURT"]);
      final frNodes = _filterNodes(allProxyNames, ["法国", "FR", "FRANCE", "PARIS"]);
      final caNodes = _filterNodes(allProxyNames, ["加拿大", "CA", "CANADA"]);
      final auNodes = _filterNodes(allProxyNames, ["澳大利亚", "澳洲", "AU", "AUSTRALIA", "SYDNEY"]);
      final thNodes = _filterNodes(allProxyNames, ["泰国", "TH", "THAILAND", "BANGKOK"]);
      final idNodes = _filterNodes(allProxyNames, ["印尼", "ID", "INDONESIA", "JAKARTA"]);
      final trNodes = _filterNodes(allProxyNames, ["土耳其", "TR", "TURKEY", "ISTANBUL"]);

      final List<Map<String, dynamic>> synthesizedGroups = [];

      // Synthesize primary selector & region groups
      final List<String> primaryGroupMembers = [
        "自动选择",
        "负载均衡",
        "故障转移",
        ...allProxyNames,
        "DIRECT",
      ];
      synthesizedGroups.add({
        'name': '节点选择',
        'type': 'select',
        'proxies': primaryGroupMembers,
      });

      synthesizedGroups.add({
        'name': '自动选择',
        'type': 'url-test',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'tolerance': 50,
        'proxies': List<String>.from(allProxyNames),
      });

      synthesizedGroups.add({
        'name': '负载均衡',
        'type': 'load-balance',
        'strategy': 'round-robin',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'proxies': List<String>.from(allProxyNames),
      });

      synthesizedGroups.add({
        'name': '故障转移',
        'type': 'fallback',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'proxies': List<String>.from(allProxyNames),
      });

      _addRegionGroup(synthesizedGroups, '🇭🇰 香港节点', hkNodes);
      _addRegionGroup(synthesizedGroups, '🇯🇵 日本节点', jpNodes);
      _addRegionGroup(synthesizedGroups, '🇸🇬 新加坡节点', sgNodes);
      _addRegionGroup(synthesizedGroups, '🇹🇼 台湾节点', twNodes);
      _addRegionGroup(synthesizedGroups, '🇺🇸 美国节点', usNodes);
      _addRegionGroup(synthesizedGroups, '🇰🇷 韩国节点', krNodes);
      _addRegionGroup(synthesizedGroups, '🇬🇧 英国节点', gbNodes);
      _addRegionGroup(synthesizedGroups, '🇩🇪 德国节点', deNodes);
      _addRegionGroup(synthesizedGroups, '🇫🇷 法国节点', frNodes);
      _addRegionGroup(synthesizedGroups, '🇨🇦 加拿大节点', caNodes);
      _addRegionGroup(synthesizedGroups, '🇦🇺 澳大利亚节点', auNodes);
      _addRegionGroup(synthesizedGroups, '🇹🇭 泰国节点', thNodes);
      _addRegionGroup(synthesizedGroups, '🇮🇩 印尼节点', idNodes);
      _addRegionGroup(synthesizedGroups, '🇹🇷 土耳其节点', trNodes);

      for (var target in ruleTargets) {
        if (!synthesizedGroups.any((g) => g['name'] == target)) {
          synthesizedGroups.add({
            'name': target,
            'type': 'select',
            'proxies': [
              '节点选择',
              '自动选择',
              '负载均衡',
              'DIRECT',
              'REJECT',
              ...allProxyNames,
            ],
          });
        }
      }

      if (!synthesizedGroups.any((g) => g['name'] == "GLOBAL")) {
        synthesizedGroups.add({
          'name': 'GLOBAL',
          'type': 'select',
          'proxies': [
            '节点选择',
            '自动选择',
            '负载均衡',
            '故障转移',
            ...allProxyNames,
            'DIRECT',
          ],
        });
      }

      if (synthesizedGroups.isEmpty) return content != rawContent ? content : null;

      final yamlWriter = YamlWriter();
      String groupsYaml = yamlWriter.write({'proxy-groups': synthesizedGroups});

      return "${content.trimRight()}\n\n$groupsYaml\n";
    } catch (_) {
      return null;
    }
  }

  /// Safely writes content to target file atomically using a temporary file
  static Future<void> _atomicWrite(File targetFile, String content) async {
    final tempPath = "${targetFile.path}.tmp_${DateTime.now().microsecondsSinceEpoch}";
    final tempFile = File(tempPath);
    await tempFile.writeAsString(content, flush: true);
    try {
      if (await targetFile.exists()) {
        if (Platform.isWindows) {
          final oldBackup = "${targetFile.path}.old_${DateTime.now().microsecondsSinceEpoch}";
          final oldFile = File(oldBackup);
          await targetFile.rename(oldBackup);
          await tempFile.rename(targetFile.path);
          if (await oldFile.exists()) {
            await oldFile.delete();
          }
        } else {
          await tempFile.rename(targetFile.path);
        }
      } else {
        await tempFile.rename(targetFile.path);
      }
    } catch (_) {
      // Direct write fallback
      await targetFile.writeAsString(content, flush: true);
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  static List<String> _filterNodes(List<String> allNodes, List<String> keywords) {
    return allNodes.where((n) {
      final u = n.toUpperCase();
      for (var kw in keywords) {
        if (n.contains(kw) || u.contains(kw.toUpperCase())) {
          return true;
        }
      }
      return false;
    }).toList();
  }

  static void _addRegionGroup(List<Map<String, dynamic>> groups, String name, List<String> nodes) {
    if (nodes.isNotEmpty) {
      groups.add({
        'name': name,
        'type': 'url-test',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'proxies': nodes,
      });
    }
  }

  /// Extract proxies section as a List of Maps safely
  static List<Map<String, dynamic>> extractProxiesList(String content) {
    // 1. Fast block-level parse (skips thousands of lines of rules, rule-providers, etc.)
    final block = extractBlock(content, 'proxies');
    if (block.isNotEmpty) {
      try {
        final parsed = loadYaml('proxies:\n$block');
        if (parsed is Map && parsed['proxies'] is List) {
          return (parsed['proxies'] as List)
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
      } catch (_) {}
    }

    // 2. Direct node URIs extraction
    final nodes = SubscriptionConverter.parseAllNodes(content);
    if (nodes.isNotEmpty) return nodes;

    // 3. Base64 decoded node URIs extraction
    final decoded = SubscriptionConverter.safeBase64Decode(content);
    if (decoded != null && decoded.isNotEmpty) {
      final decodedNodes = SubscriptionConverter.parseAllNodes(decoded);
      if (decodedNodes.isNotEmpty) return decodedNodes;
    }

    // 4. Fallback: full document parse
    try {
      final parsed = loadYaml(content);
      if (parsed is Map && parsed['proxies'] is List) {
        return (parsed['proxies'] as List)
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }
    } catch (_) {}

    return [];
  }

  /// Extract proxy-groups section as a List of Maps safely
  static List<Map<String, dynamic>> extractProxyGroupsList(String content) {
    // 1. Fast block-level parse (skips thousands of lines of rules, rule-providers, etc.)
    final block = extractBlock(content, 'proxy-groups');
    if (block.isNotEmpty) {
      try {
        final parsed = loadYaml('proxy-groups:\n$block');
        if (parsed is Map && parsed['proxy-groups'] is List) {
          return (parsed['proxy-groups'] as List)
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
      } catch (_) {}
    }

    // 2. Fallback: full document parse
    try {
      final parsed = loadYaml(content);
      if (parsed is Map && parsed['proxy-groups'] is List) {
        return (parsed['proxy-groups'] as List)
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }
    } catch (_) {}

    return [];
  }

  /// Extract a named top-level section block from YAML string
  static String extractBlock(String content, String sectionName) {
    final lines = content.split('\n');
    bool inSection = false;
    final blockLines = <String>[];
    final sectionHeader = RegExp('^\\s*$sectionName\\s*:', caseSensitive: false);
    final topLevelHeader = RegExp('^[a-zA-Z0-9_-]+\\s*:');

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) {
        if (inSection) blockLines.add(line);
        continue;
      }

      if (!inSection) {
        if (sectionHeader.hasMatch(line) && !line.startsWith(' ') && !line.startsWith('\t')) {
          inSection = true;
        }
      } else {
        // A new section only begins if the line is unindented and matches top-level key
        if (!line.startsWith(' ') && !line.startsWith('\t') && !line.startsWith('-')) {
          if (topLevelHeader.hasMatch(line) && !sectionHeader.hasMatch(line)) {
            break;
          }
        }
        blockLines.add(line);
      }
    }
    return blockLines.join('\n');
  }

  /// Extract all target proxy group names from 'rules:' section
  static Set<String> extractRuleTargets(String content) {
    final targets = <String>{};
    final lines = content.split('\n');
    bool inRules = false;
    final ruleHeader = RegExp('^\\s*rules\\s*:', caseSensitive: false);
    final topLevelHeader = RegExp('^[a-zA-Z0-9_-]+\\s*:');

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

      if (!inRules) {
        if (ruleHeader.hasMatch(line) && !line.startsWith(' ') && !line.startsWith('\t')) {
          inRules = true;
        }
      } else {
        if (!line.startsWith(' ') && !line.startsWith('\t') && !line.startsWith('-')) {
          if (topLevelHeader.hasMatch(line) && !ruleHeader.hasMatch(line)) {
            break;
          }
        }
        if (trimmed.startsWith('-')) {
          var ruleBody = trimmed.substring(1).trim();
          if ((ruleBody.startsWith("'") && ruleBody.endsWith("'")) ||
              (ruleBody.startsWith('"') && ruleBody.endsWith('"'))) {
            ruleBody = ruleBody.substring(1, ruleBody.length - 1);
          }
          final parts = ruleBody.split(',');
          if (parts.length >= 2) {
            var target = parts[parts.length - 1].trim();
            if (target.toUpperCase() == "NO-RESOLVE" && parts.length >= 3) {
              target = parts[parts.length - 2].trim();
            }
            final upper = target.toUpperCase();
            if (upper != "DIRECT" &&
                upper != "REJECT" &&
                upper != "REJECT-DROP" &&
                upper != "PASS" &&
                !target.contains("🎯Direct")) {
              targets.add(target);
            }
          }
        }
      }
    }
    return targets;
  }

  /// Parse YAML or JSON content to extract ClashProxiesNode items
  static List<ClashProxiesNode> parseProfileContent(String rawContent) {
    var content = SubscriptionConverter.convertToClashYaml(rawContent);
    content = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final List<ClashProxiesNode> result = [];
    final List<String> allProxyNames = [];

    // 1. Parse 'proxies' (individual nodes)
    final proxiesList = extractProxiesList(content);
    for (var item in proxiesList) {
      final name = item['name']?.toString() ?? "";
      final type = item['type']?.toString() ?? "Shadowsocks";
      final upperName = name.toUpperCase().trim();
      final lowerType = type.toLowerCase().replaceAll('-', '').replaceAll('_', '').trim();

      // Filter out internal Clash Meta dummy adapters
      if (upperName == "DIRECT" ||
          upperName == "REJECT" ||
          upperName == "REJECT-DROP" ||
          upperName == "PASS" ||
          upperName == "PASS-RULE" ||
          upperName == "COMPATIBLE" ||
          lowerType == "direct" ||
          lowerType == "reject" ||
          lowerType == "rejectdrop" ||
          lowerType == "pass" ||
          lowerType == "passrule" ||
          lowerType == "compatible" ||
          lowerType == "dns") {
        continue;
      }

      if (name.isNotEmpty) {
        allProxyNames.add(name);
        final node = ClashProxiesNode()
          ..name = name
          ..type = type
          ..delay = null;
        result.add(node);
      }
    }

    // 2. Parse 'proxy-groups' (groups)
    final groupsList = extractProxyGroupsList(content);
    bool hasGroups = groupsList.isNotEmpty;
    for (var item in groupsList) {
      final name = item['name']?.toString() ?? "";
      final rawType = item['type']?.toString() ?? "Selector";
      final icon = item['icon']?.toString() ?? "";
      final proxies = item['proxies'];
      List<String> allMembers = [];
      if (proxies is List) {
        allMembers = proxies.map((e) => e.toString()).toList();
      }

      String normalizedType = rawType;
      final lowerType = rawType.toLowerCase().replaceAll('-', '').replaceAll('_', '');
      if (lowerType == "select" || lowerType == "selector") {
        normalizedType = "Selector";
      } else if (lowerType == "urltest") {
        normalizedType = "URLTest";
      } else if (lowerType == "loadbalance") {
        normalizedType = "LoadBalance";
      } else if (lowerType == "fallback") {
        normalizedType = "Fallback";
      } else if (lowerType == "relay") {
        normalizedType = "Relay";
      }

      if (name.isNotEmpty) {
        final group = ClashProxiesNode()
          ..name = name
          ..type = normalizedType
          ..icon = icon
          ..all = allMembers
          ..now = allMembers.isNotEmpty ? allMembers.first : ""
          ..delay = null;
        result.add(group);
      }
    }

    // 3. Fallback: If no groups in raw content, synthesize standard groups
    if (!hasGroups && allProxyNames.isNotEmpty) {
      final selectGroup = ClashProxiesNode()
        ..name = "节点选择"
        ..type = "Selector"
        ..all = ["自动选择", "负载均衡", "故障转移", ...allProxyNames, "DIRECT"]
        ..now = allProxyNames.first
        ..delay = null;

      final autoGroup = ClashProxiesNode()
        ..name = "自动选择"
        ..type = "URLTest"
        ..all = List.from(allProxyNames)
        ..now = allProxyNames.first
        ..delay = null;

      final loadBalanceGroup = ClashProxiesNode()
        ..name = "负载均衡"
        ..type = "LoadBalance"
        ..all = List.from(allProxyNames)
        ..now = allProxyNames.first
        ..delay = null;

      final fallbackGroup = ClashProxiesNode()
        ..name = "故障转移"
        ..type = "Fallback"
        ..all = List.from(allProxyNames)
        ..now = allProxyNames.first
        ..delay = null;

      final globalGroup = ClashProxiesNode()
        ..name = "GLOBAL"
        ..type = "Selector"
        ..all = [
          "节点选择",
          "自动选择",
          "负载均衡",
          "故障转移",
          ...allProxyNames,
          "DIRECT",
        ]
        ..now = "节点选择"
        ..delay = null;

      result.insertAll(0, [
        selectGroup,
        autoGroup,
        loadBalanceGroup,
        fallbackGroup,
        globalGroup,
      ]);
    }

    // 4. Ensure DIRECT and REJECT node stubs exist
    if (!result.any((n) => n.name == "DIRECT")) {
      result.add(ClashProxiesNode()..name = "DIRECT"..type = "Direct");
    }
    if (!result.any((n) => n.name == "REJECT")) {
      result.add(ClashProxiesNode()..name = "REJECT"..type = "Reject");
    }

    return result;
  }

  static Future<List<Map<String, dynamic>>> loadCurrentProfileRules() async {
    try {
      final currentProfile = ProfileManager.getCurrent();
      if (currentProfile == null) return [];
      final profilesDir = await PathUtils.profilesDir();
      final filePath = path.join(profilesDir, currentProfile.id);
      final file = File(filePath);
      if (!await file.exists()) return [];
      final content = await file.readAsString();

      final block = extractBlock(content, 'rules');
      if (block.isEmpty) return [];

      final lines = block.split('\n');
      final List<Map<String, dynamic>> rulesList = [];
      for (var line in lines) {
        var trimmed = line.trim();
        if (trimmed.startsWith('-')) {
          trimmed = trimmed.substring(1).trim();
        }
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final parts = trimmed.split(',');
        if (parts.length >= 3) {
          rulesList.add({
            'type': parts[0].trim(),
            'payload': parts[1].trim(),
            'proxy': parts[2].trim(),
          });
        } else if (parts.length == 2) {
          rulesList.add({
            'type': parts[0].trim(),
            'payload': '',
            'proxy': parts[1].trim(),
          });
        }
      }
      return rulesList;
    } catch (_) {
      return [];
    }
  }
}
