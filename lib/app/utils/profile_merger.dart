import 'package:wmimo/app/utils/node_region_helper.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_writer/yaml_writer.dart';

class MergeSourceInput {
  final String id;
  final String name;
  final String yamlContent;

  const MergeSourceInput({
    required this.id,
    required this.name,
    required this.yamlContent,
  });
}

class MergeResult {
  final String yamlContent;
  final int totalProxies;
  final Map<String, int> sourceProxyCounts;
  final List<String> warnings;

  const MergeResult({
    required this.yamlContent,
    required this.totalProxies,
    required this.sourceProxyCounts,
    this.warnings = const [],
  });
}

class _TaggedProxy {
  final String finalName;
  final String origName;
  final String sourceName;

  const _TaggedProxy({
    required this.finalName,
    required this.origName,
    required this.sourceName,
  });
}

class ProfileMerger {
  static final RegExp _sourceTagRegex = RegExp(r'^\[([^\[\]]+)\]\s+');

  static const Set<String> _builtInRuleTargets = {
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'PASS',
    'COMPATIBLE',
    'NO-RESOLVE',
  };

  /// Extracts `[SourceName]` prefix from a merged proxy node name, or `null`
  /// if the name has no merged source tag prefix.
  static String? extractSourceTag(String nodeName) {
    final match = _sourceTagRegex.firstMatch(nodeName);
    if (match == null) return null;
    final tag = match.group(1)?.trim() ?? '';
    return tag.isEmpty ? null : tag;
  }

  /// Collects distinct source tags from a collection of proxy node names in
  /// order of first appearance.
  static List<String> extractAvailableSources(Iterable<String> nodeNames) {
    final seen = <String>{};
    final result = <String>[];
    for (final name in nodeNames) {
      final tag = extractSourceTag(name);
      if (tag != null && seen.add(tag)) {
        result.add(tag);
      }
    }
    return result;
  }

  static dynamic _toPlainDart(dynamic value) {
    if (value is YamlMap || value is Map) {
      final map = <String, dynamic>{};
      (value as Map).forEach((k, v) {
        map[k.toString()] = _toPlainDart(v);
      });
      return map;
    }
    if (value is YamlList || value is List) {
      return (value as List).map(_toPlainDart).toList();
    }
    return value;
  }

  static String _sanitizeSourceName(String rawName, int index) {
    var cleaned = rawName
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) {
      cleaned = 'Sub ${index + 1}';
    }
    return cleaned;
  }

  static String? _extractRuleTarget(String ruleLine) {
    final trimmed = ruleLine.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(',');
    if (parts.length < 2) return null;
    var last = parts.last.trim();
    if (last.toLowerCase() == 'no-resolve' || last.toLowerCase() == 'src') {
      if (parts.length < 3) return null;
      last = parts[parts.length - 2].trim();
    }
    if (last.isEmpty) return null;
    return last;
  }

  /// Merges 2 or more Clash YAML subscriptions into a single unified YAML config.
  static MergeResult merge({
    required List<MergeSourceInput> sources,
    String? ruleSourceId,
  }) {
    if (sources.isEmpty) {
      throw const FormatException('No source profiles provided');
    }

    final warnings = <String>[];
    final usedSourceNames = <String>{};
    final usedProxyNames = <String>{};

    final mergedProxies = <Map<String, dynamic>>[];
    final taggedProxies = <_TaggedProxy>[];
    final perSourceProxyNames = <String, List<String>>{};
    final sourceProxyCounts = <String, int>{};
    final parsedDocsById = <String, Map<String, dynamic>>{};

    for (var i = 0; i < sources.length; i++) {
      final src = sources[i];
      var sourceName = _sanitizeSourceName(src.name, i);
      if (usedSourceNames.contains(sourceName)) {
        var suffix = 2;
        while (usedSourceNames.contains('$sourceName #$suffix')) {
          suffix++;
        }
        sourceName = '$sourceName #$suffix';
      }
      usedSourceNames.add(sourceName);

      dynamic parsed;
      try {
        parsed = loadYaml(src.yamlContent);
      } catch (e) {
        warnings.add('Failed to parse YAML for ${src.name}: $e');
        sourceProxyCounts[src.id] = 0;
        continue;
      }

      if (parsed is! Map) {
        warnings.add('Source ${src.name} is not a valid YAML map');
        sourceProxyCounts[src.id] = 0;
        continue;
      }

      final plainDoc = _toPlainDart(parsed) as Map<String, dynamic>;
      parsedDocsById[src.id] = plainDoc;

      final rawProxies = plainDoc['proxies'];
      if (rawProxies is! List || rawProxies.isEmpty) {
        warnings.add('Source ${src.name} contains no proxies');
        sourceProxyCounts[src.id] = 0;
        continue;
      }

      var count = 0;
      final srcNodeList = <String>[];
      for (var pIdx = 0; pIdx < rawProxies.length; pIdx++) {
        final item = rawProxies[pIdx];
        if (item is! Map) continue;
        final proxyClone = Map<String, dynamic>.from(item);
        final rawOrigName = (proxyClone['name'] ?? '').toString().trim();
        final origName = rawOrigName.isNotEmpty
            ? rawOrigName
            : 'Node ${pIdx + 1}';

        final basePrefixed = '[$sourceName] $origName';
        var finalName = basePrefixed;
        if (usedProxyNames.contains(finalName)) {
          var suffix = 2;
          while (usedProxyNames.contains('$basePrefixed #$suffix')) {
            suffix++;
          }
          finalName = '$basePrefixed #$suffix';
        }
        usedProxyNames.add(finalName);

        proxyClone['name'] = finalName;
        mergedProxies.add(proxyClone);
        taggedProxies.add(
          _TaggedProxy(
            finalName: finalName,
            origName: origName,
            sourceName: sourceName,
          ),
        );
        srcNodeList.add(finalName);
        count++;
      }

      if (srcNodeList.isNotEmpty) {
        perSourceProxyNames[sourceName] = srcNodeList;
      }
      sourceProxyCounts[src.id] = count;
    }

    if (mergedProxies.isEmpty) {
      throw const FormatException(
        'No valid proxy nodes found in selected sources',
      );
    }

    final allProxyNames = mergedProxies
        .map((p) => p['name'].toString())
        .toList(growable: false);

    // Per-source selector groups
    final perSourceGroups = <Map<String, dynamic>>[];
    final perSourceGroupNames = <String>[];
    for (final entry in perSourceProxyNames.entries) {
      final groupName = '📦 ${entry.key}';
      perSourceGroupNames.add(groupName);
      perSourceGroups.add({
        'name': groupName,
        'type': 'select',
        'proxies': List<String>.from(entry.value),
      });
    }

    // Region auto-test groups (classify using original unprefixed name)
    final regionNodesMap = <String, List<String>>{};
    final regionMetaByName = <String, NodeRegion>{};
    for (final region in NodeRegionHelper.knownRegions) {
      final groupName = '${region.flag} ${region.name}节点';
      regionMetaByName[region.code] = region;
      regionNodesMap[groupName] = <String>[];
    }

    for (final tp in taggedProxies) {
      final region = NodeRegionHelper.getRegion(tp.origName);
      if (regionMetaByName.containsKey(region.code)) {
        final groupName = '${region.flag} ${region.name}节点';
        regionNodesMap[groupName]?.add(tp.finalName);
      }
    }

    final regionGroups = <Map<String, dynamic>>[];
    final regionGroupNames = <String>[];
    for (final entry in regionNodesMap.entries) {
      if (entry.value.isNotEmpty) {
        regionGroupNames.add(entry.key);
        regionGroups.add({
          'name': entry.key,
          'type': 'url-test',
          'url': 'http://www.gstatic.com/generate_204',
          'interval': 300,
          'proxies': entry.value,
        });
      }
    }

    final synthesizedGroups = <Map<String, dynamic>>[
      {
        'name': '节点选择',
        'type': 'select',
        'proxies': <String>[
          '自动选择',
          '负载均衡',
          '故障转移',
          ...perSourceGroupNames,
          ...regionGroupNames,
          ...allProxyNames,
          'DIRECT',
        ],
      },
      {
        'name': '自动选择',
        'type': 'url-test',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'tolerance': 50,
        'proxies': List<String>.from(allProxyNames),
      },
      {
        'name': '负载均衡',
        'type': 'load-balance',
        'strategy': 'round-robin',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'proxies': List<String>.from(allProxyNames),
      },
      {
        'name': '故障转移',
        'type': 'fallback',
        'url': 'http://www.gstatic.com/generate_204',
        'interval': 300,
        'proxies': List<String>.from(allProxyNames),
      },
      ...perSourceGroups,
      ...regionGroups,
    ];

    // Rules & rule-providers extraction
    List<String> finalRules = const [
      'GEOIP,LAN,DIRECT,no-resolve',
      'GEOIP,CN,DIRECT',
      'MATCH,节点选择',
    ];
    Map<String, dynamic>? ruleProvidersMap;

    if (ruleSourceId != null && ruleSourceId.isNotEmpty) {
      final ruleDoc = parsedDocsById[ruleSourceId];
      final rawRules = ruleDoc?['rules'];
      if (rawRules is List && rawRules.isNotEmpty) {
        final extracted = rawRules
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (extracted.isNotEmpty) {
          finalRules = extracted;
          final rawProviders = ruleDoc?['rule-providers'];
          if (rawProviders is Map && rawProviders.isNotEmpty) {
            ruleProvidersMap = Map<String, dynamic>.from(rawProviders);
          }

          // Synthesize any custom target groups referenced by copied rules
          final existingNames = synthesizedGroups
              .map((g) => g['name'].toString())
              .toSet();
          for (final ruleLine in finalRules) {
            final target = _extractRuleTarget(ruleLine);
            if (target == null) continue;
            if (_builtInRuleTargets.contains(target.toUpperCase())) continue;
            if (target == 'GLOBAL' || existingNames.contains(target)) continue;
            existingNames.add(target);
            synthesizedGroups.add({
              'name': target,
              'type': 'select',
              'proxies': <String>[
                '节点选择',
                '自动选择',
                '负载均衡',
                '故障转移',
                ...perSourceGroupNames,
                'DIRECT',
                'REJECT',
                ...allProxyNames,
              ],
            });
          }
        }
      }
    }

    synthesizedGroups.add({
      'name': 'GLOBAL',
      'type': 'select',
      'proxies': <String>[
        '节点选择',
        '自动选择',
        '负载均衡',
        '故障转移',
        ...perSourceGroupNames,
        ...allProxyNames,
        'DIRECT',
      ],
    });

    final outputMap = <String, dynamic>{
      'mixed-port': 7890,
      'allow-lan': true,
      'mode': 'rule',
      'log-level': 'info',
      'proxies': mergedProxies,
      'proxy-groups': synthesizedGroups,
      if (ruleProvidersMap != null && ruleProvidersMap.isNotEmpty)
        'rule-providers': ruleProvidersMap,
      'rules': finalRules,
    };

    final yamlWriter = YamlWriter();
    final yamlContent = yamlWriter.write(outputMap);

    return MergeResult(
      yamlContent: yamlContent,
      totalProxies: mergedProxies.length,
      sourceProxyCounts: sourceProxyCounts,
      warnings: warnings,
    );
  }
}
