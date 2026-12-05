// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:io';

import 'package:after_layout/after_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:libclash_vpn_service/state.dart';
import 'package:wmimo/app/clash/clash_config.dart';
import 'package:wmimo/app/clash/clash_http_api.dart';
import 'package:wmimo/app/local_services/vpn_service.dart';
import 'package:wmimo/app/modules/biz.dart';
import 'package:wmimo/app/modules/chain_proxy_manager.dart';
import 'package:wmimo/app/modules/clash_setting_manager.dart';
import 'package:wmimo/app/modules/profile_manager.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/home_widget_service.dart';
import 'package:wmimo/app/utils/node_region_helper.dart';
import 'package:wmimo/app/utils/profile_merger.dart';
import 'package:wmimo/app/utils/proxy_node_loader.dart';
import 'package:wmimo/app/utils/vpn_action_handler.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/add_profile_by_url_screen.dart';
import 'package:wmimo/screens/chain_proxy_screen.dart';
import 'package:wmimo/screens/theme_define.dart';
import 'package:wmimo/screens/widgets/brand_vector_icon.dart';
import 'package:wmimo/screens/widgets/wmimo_app_bar.dart';

class ProxyBoardScreen extends StatefulWidget {
  static RouteSettings routSettings() {
    return const RouteSettings(name: "ProxyBoardScreen");
  }

  static double extractMultiplier(String name) {
    final reg = RegExp(r'(\d+(?:\.\d+)?)\s*[xX倍]');
    final match = reg.firstMatch(name);
    if (match != null) {
      return double.tryParse(match.group(1)!) ?? 1.0;
    }
    return 1.0;
  }

  const ProxyBoardScreen({super.key});

  @override
  State<ProxyBoardScreen> createState() => _ProxyBoardScreenState();
}

class NodeLatencyState {
  final int? delay;
  final bool isTesting;
  const NodeLatencyState(this.delay, this.isTesting);
}

class _ProxyBoardScreenState extends State<ProxyBoardScreen>
    with WidgetsBindingObserver, AfterLayoutMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _regionScrollController = ScrollController();
  final ScrollController _sourceScrollController = ScrollController();
  List<ClashProxiesNode> _allNodes = [];
  Map<String, ClashProxiesNode> _nodeMap = {};
  bool _loading = false;

  final Map<String, ValueNotifier<NodeLatencyState>> _nodeLatencyNotifiers = {};

  ValueNotifier<NodeLatencyState> _getLatencyNotifier(
    String nodeName,
    int? initialDelay,
    bool initialTesting,
  ) {
    var notifier = _nodeLatencyNotifiers[nodeName];
    if (notifier == null) {
      notifier = ValueNotifier(NodeLatencyState(initialDelay, initialTesting));
      _nodeLatencyNotifiers[nodeName] = notifier;
    } else {
      if (notifier.value.isTesting != initialTesting || notifier.value.delay != initialDelay) {
        notifier.value = NodeLatencyState(initialDelay, initialTesting);
      }
    }
    return notifier;
  }

  void _updateNodeLatency(String nodeName, {int? delay, bool? isTesting}) {
    final notifier = _nodeLatencyNotifiers[nodeName];
    if (notifier != null) {
      final nextDelay = delay ?? notifier.value.delay;
      final nextTesting = isTesting ?? notifier.value.isTesting;
      notifier.value = NodeLatencyState(nextDelay, nextTesting);
    }
  }

  void _updateAllNodes(List<ClashProxiesNode> nodes) {
    _allNodes = nodes;
    _nodeMap = {for (var n in nodes) n.name: n};
    _recalculateGroupDelays();
    for (var n in nodes) {
      if (_nodeLatencyNotifiers.containsKey(n.name)) {
        _nodeLatencyNotifiers[n.name]!.value =
            NodeLatencyState(n.delay, _nodesTesting.contains(n.name));
      }
    }
  }

  void _recalculateGroupDelays() {
    if (_allNodes.isEmpty) return;
    final helper = ClashProxies()..proxies = _allNodes;
    for (final n in _allNodes) {
      if (ClashProtocolType.isGroupType(n.type)) {
        n.delay = helper.updateGroupDelay(n);
        _updateNodeLatency(
          n.name,
          delay: n.delay,
          isTesting: _nodesTesting.contains(n.name),
        );
      }
    }
    if (_nodesTesting.isEmpty) {
      unawaited(HomeWidgetService.refreshNodesAndSync(forceReload: true));
    }
  }

  String _resolveActivePrimaryNodeName({String fallback = ""}) {
    final groups = _allNodes
        .where((n) => ClashProtocolType.isGroupType(n.type) && !n.hidden)
        .toList();
    if (groups.isEmpty) return fallback;

    ClashProxiesNode? rootGroup;
    if (_currentMode == "global") {
      for (final g in groups) {
        if (g.name.toUpperCase() == "GLOBAL") {
          rootGroup = g;
          break;
        }
      }
    }
    rootGroup ??= ClashHttpApi.findPrimaryRuleGroup(groups) ?? groups.first;
    final chain = ClashHttpApi.getNowChain(_allNodes, rootGroup, _currentMode);
    if (chain.isNotEmpty && chain.first.name.isNotEmpty) {
      return chain.first.name;
    }
    if (rootGroup.now.isNotEmpty) {
      return rootGroup.now;
    }
    return fallback;
  }

  bool _isVpnStarted = false;
  String _searchKeyword = "";
  String _sortMode = "default"; // "default", "delay_asc", "name_asc", "region"
  bool _hideTimeoutNodes = false;
  String _selectedRegionCode = "ALL";
  String _selectedSourceTag = "ALL";
  LatencyTestTarget _activeLatencyTarget = LatencyTestTarget.defaultTarget;

  String _getEffectiveTestUrl() {
    final setting = SettingManager.getConfig();
    if (_activeLatencyTarget.id == "default") {
      final sUrl = setting.delayTestUrl.trim();
      return sUrl.isNotEmpty ? sUrl : "https://www.gstatic.com/generate_204";
    }
    return _activeLatencyTarget.url.isNotEmpty
        ? _activeLatencyTarget.url
        : setting.delayTestUrl;
  }
  String _currentMode = "rule"; // rule, global, direct
  final Set<String> _nodesTesting = {};
  final Map<String, bool> _groupExpanded = {};
  final Map<String, String> _pendingGroupSelections = {};
  Timer? _debounceFetchTimer;
  bool _isFetchingProxies = false;
  bool _hasPendingFetch = false;

  void _debouncedFetchProxies({
    Duration delay = const Duration(milliseconds: 300),
    bool showLoading = false,
  }) {
    if (showLoading && _allNodes.isEmpty && mounted) {
      setState(() {
        _loading = true;
      });
    }
    _debounceFetchTimer?.cancel();
    _debounceFetchTimer = Timer(delay, () async {
      if (!mounted) return;
      await _fetchProxies(showLoadingIndicator: showLoading);
    });
  }

  @override
  void initState() {
    super.initState();
    final setting = SettingManager.getConfig();
    _activeLatencyTarget = LatencyTestTarget.fromSettings(setting.delayTestUrl);
    _currentMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
    if (_currentMode.isEmpty) _currentMode = "rule";

    _searchController.addListener(() {
      setState(() {
        _searchKeyword = _searchController.text.trim().toLowerCase();
      });
    });

    VPNService.onEventStateChanged.add(_onVpnStateChanged);
    ProfileManager.onEventCurrentChanged.add(_onProfileChanged);
    ProfileManager.onEventAdd.add(_onProfileChanged);
    ProfileManager.onEventUpdate.add(_onProfileUpdate);
    ProfileManager.onEventRemove.add(_onProfileChanged);
    ClashSettingManager.onEventModeChanged.add(_onModeChangedEvent);
    Biz.onEventInitAllFinish.add(_onInitAllFinish);
  }

  void _onInitAllFinish() {
    if (!mounted) return;
    final savedMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
    if (_currentMode != savedMode) {
      setState(() {
        _currentMode = savedMode;
      });
      _debouncedFetchProxies();
    }
  }

  @override
  FutureOr<void> afterFirstLayout(BuildContext context) async {
    _currentMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
    _isVpnStarted = await VPNService.getStarted();
    setState(() {});
    if (_isVpnStarted) {
      unawaited(ClashHttpApi.setConfigsMode(_currentMode));
    }
    await _fetchProxies();
    await _fetchMode();
  }

  @override
  void dispose() {
    _debounceFetchTimer?.cancel();
    VPNService.onEventStateChanged.remove(_onVpnStateChanged);
    ProfileManager.onEventCurrentChanged.remove(_onProfileChanged);
    ProfileManager.onEventAdd.remove(_onProfileChanged);
    ProfileManager.onEventUpdate.remove(_onProfileUpdate);
    ProfileManager.onEventRemove.remove(_onProfileChanged);
    ClashSettingManager.onEventModeChanged.remove(_onModeChangedEvent);
    Biz.onEventInitAllFinish.remove(_onInitAllFinish);
    _searchController.dispose();
    _regionScrollController.dispose();
    _sourceScrollController.dispose();
    for (final notifier in _nodeLatencyNotifiers.values) {
      notifier.dispose();
    }
    _nodeLatencyNotifiers.clear();
    super.dispose();
  }

  void _onProfileUpdate(String id, bool finish) {
    if (finish && mounted) {
      _debouncedFetchProxies();
    }
  }

  void _onVpnStateChanged(
    FlutterVpnServiceState state,
    Map<String, String> params,
  ) {
    if (!mounted) return;
    final isConnected = state == FlutterVpnServiceState.connected;
    if (_isVpnStarted != isConnected) {
      _isVpnStarted = isConnected;
      if (isConnected) {
        final savedMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
        unawaited(ClashHttpApi.setConfigsMode(savedMode));
      }
      _debouncedFetchProxies(delay: const Duration(milliseconds: 350));
    }
  }

  void _onProfileChanged(String id) {
    _pendingGroupSelections.clear();
    if (mounted) {
      setState(() {
        _selectedSourceTag = "ALL";
        _selectedRegionCode = "ALL";
      });
      _debouncedFetchProxies();
    }
  }

  void _onModeChangedEvent() {
    if (!mounted) return;
    final newMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
    if (_currentMode != newMode) {
      setState(() {
        _currentMode = newMode;
      });
      _debouncedFetchProxies();
    }
  }

  Future<void> _fetchMode() async {
    final res = await ClashHttpApi.getConfigs();
    if (res.data != null && res.data!.mode.isNotEmpty && mounted) {
      final coreMode = res.data!.mode.toLowerCase();
      final savedMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
      if (coreMode != savedMode) {
        // App's persisted configuration takes precedence over core default on restart
        await ClashHttpApi.setConfigsMode(savedMode);
        if (_currentMode != savedMode) {
          setState(() {
            _currentMode = savedMode;
          });
        }
      } else {
        if (_currentMode != coreMode) {
          setState(() {
            _currentMode = coreMode;
          });
        }
      }
    }
  }

  static bool isRealLeafProxy(ClashProxiesNode n) {
    if (ClashProtocolType.isGroupType(n.type)) return false;
    if (ChainProxyManager.isIntermediateHopNodeName(n.name)) return false;
    final lowerType = n.type.toLowerCase().replaceAll('-', '').replaceAll('_', '').trim();
    if (lowerType == "direct" ||
        lowerType == "reject" ||
        lowerType == "rejectdrop" ||
        lowerType == "pass" ||
        lowerType == "passrule" ||
        lowerType == "compatible" ||
        lowerType == "dns") {
      return false;
    }
    final upperName = n.name.toUpperCase().trim();
    if (upperName == "DIRECT" ||
        upperName == "REJECT" ||
        upperName == "REJECT-DROP" ||
        upperName == "PASS" ||
        upperName == "PASS-RULE" ||
        upperName == "COMPATIBLE" ||
        upperName == "GLOBAL" ||
        upperName == "PROXY" ||
        upperName.startsWith("🎯")) {
      return false;
    }
    return true;
  }

  Future<void> _fetchProxies({bool showLoadingIndicator = false}) async {
    if (_isFetchingProxies) {
      _hasPendingFetch = true;
      return;
    }
    _isFetchingProxies = true;
    _hasPendingFetch = false;

    if ((_allNodes.isEmpty || showLoadingIndicator) && mounted) {
      setState(() {
        _loading = true;
      });
    }

    try {
      final existingDelays = <String, int?>{
        for (var n in _allNodes)
          if (n.delay != null) n.name: n.delay,
      };

      final started = await VPNService.getStarted();
      _isVpnStarted = started;

      List<ClashProxiesNode> targetNodes = [];

      if (started) {
        if (_pendingGroupSelections.isNotEmpty) {
          final pendingCopy = Map<String, String>.from(_pendingGroupSelections);
          _pendingGroupSelections.clear();
          for (final entry in pendingCopy.entries) {
            await ClashHttpApi.setProxiesNode(entry.key, entry.value)
                .catchError((_) => null);
          }
        }
        final result = await ClashHttpApi.getProxies();
        if (result.data != null && result.data!.isNotEmpty) {
          final groups = result.data!.where((n) {
            return ClashProtocolType.isGroupType(n.type);
          }).toList();

          final leafProxies = result.data!.where((n) => isRealLeafProxy(n)).toList();

          if (groups.isNotEmpty && leafProxies.isNotEmpty) {
            targetNodes = result.data!;
          }
        }
      }

      if (targetNodes.isEmpty) {
        targetNodes = await ProxyNodeLoader.loadCurrentProfileNodes();
      }

      if (targetNodes.isNotEmpty) {
        for (var n in targetNodes) {
          if (n.delay == null && existingDelays.containsKey(n.name)) {
            n.delay = existingDelays[n.name];
          }
          if (!started && _pendingGroupSelections.containsKey(n.name)) {
            n.now = _pendingGroupSelections[n.name]!;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _updateAllNodes(targetNodes);
        _loading = false;
      });
    } finally {
      _isFetchingProxies = false;
      if (_hasPendingFetch && mounted) {
        _debouncedFetchProxies(delay: const Duration(milliseconds: 150));
      }
    }
  }

  Future<void> _changeMode(String mode) async {
    setState(() {
      _currentMode = mode;
    });
    ClashConfigsMode type = ClashConfigsMode.rule;
    if (mode == "global") type = ClashConfigsMode.global;
    if (mode == "direct") type = ClashConfigsMode.direct;
    await ClashSettingManager.setConfigsMode(type);
    await _fetchProxies();
  }

  Future<void> _selectNode(ClashProxiesNode group, ClashProxiesNode node) async {
    final lowerType = group.type.toLowerCase().replaceAll('-', '').replaceAll('_', '');
    final isSelector = lowerType == "selector" || lowerType == "select";

    if (!isSelector) {
      if (mounted) {
        final tcontext = Translations.of(context);
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tcontext.meta.autoGroupTip(group: group.name, type: group.type),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    setState(() {
      group.now = node.name;
      _recalculateGroupDelays();
    });

    if (_isVpnStarted) {
      _pendingGroupSelections.remove(group.name);
      ClashHttpApi.setProxiesNode(group.name, node.name).then((err) {
        if (err != null) {
          final primary = ClashHttpApi.findPrimaryRuleGroup(
            _allNodes
                .where((n) => ClashProtocolType.isGroupType(n.type))
                .toList(),
          );
          final fallbackGroupName = (_currentMode == "global")
              ? "GLOBAL"
              : (primary?.name ?? "GLOBAL");
          if (fallbackGroupName != group.name) {
            ClashHttpApi.setProxiesNode(fallbackGroupName, node.name)
                .catchError((_) => null);
          }
        }
      }).catchError((_) {});
    } else {
      _pendingGroupSelections[group.name] = node.name;
    }

    final effectiveNodeName =
        _resolveActivePrimaryNodeName(fallback: node.name);
    if (effectiveNodeName.isNotEmpty) {
      Biz.proxySelected(effectiveNodeName);
      VPNService.updateAndroidNotificationInfo(nodeName: effectiveNodeName);
    }

    if (mounted) {
      final tcontext = Translations.of(context);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tcontext.meta.nodeSelected(p: node.name)),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _testNodeDelay(ClashProxiesNode node) async {
    if (!_isVpnStarted) {
      final tcontext = Translations.of(context);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tcontext.meta.startingCoreAndTesting),
          duration: const Duration(seconds: 2),
        ),
      );
      VpnActionHandler.vpnConnect?.call("proxy_test", false);
      for (int i = 0; i < 15; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        final started = await VPNService.getStarted();
        if (started) {
          _isVpnStarted = true;
          break;
        }
      }
      if (!_isVpnStarted) return;
      await _fetchProxies();
    }

    if (_nodesTesting.contains(node.name)) return;
    _nodesTesting.add(node.name);
    _updateNodeLatency(node.name, isTesting: true);
    final setting = SettingManager.getConfig();
    final testUrl = _getEffectiveTestUrl();

    try {
      final res = await ClashHttpApi.getDelay(
        node.name,
        url: testUrl,
        timeout: Duration(milliseconds: setting.delayTestTimeout),
      );
      final testDelay = (res.data != null && res.data! > 0) ? res.data : -1;
      _nodeMap[node.name]?.delay = testDelay;
      node.delay = testDelay;
      _updateNodeLatency(node.name, delay: testDelay, isTesting: false);
    } catch (_) {
      _nodeMap[node.name]?.delay = -1;
      node.delay = -1;
      _updateNodeLatency(node.name, delay: -1, isTesting: false);
    } finally {
      _nodesTesting.remove(node.name);
      _updateNodeLatency(node.name, isTesting: false);
      _recalculateGroupDelays();
    }
  }

  Future<void> _testGroupDelay(ClashProxiesNode group) async {
    if (!_isVpnStarted) {
      final tcontext = Translations.of(context);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tcontext.meta.startingCoreAndTesting),
          duration: const Duration(seconds: 2),
        ),
      );
      VpnActionHandler.vpnConnect?.call("proxy_test", false);
      for (int i = 0; i < 15; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        final started = await VPNService.getStarted();
        if (started) {
          _isVpnStarted = true;
          break;
        }
      }
      if (!_isVpnStarted) return;
      await _fetchProxies();
    }

    if (_nodeMap.isEmpty && _allNodes.isNotEmpty) {
      _nodeMap = {for (var n in _allNodes) n.name: n};
    }
    final nodeMap = _nodeMap;
    final nodesToTest = <String>[];
    for (var name in group.all) {
      final n = nodeMap[name];
      if (n != null) {
        if (!ClashProtocolType.isGroupType(n.type)) {
          if (!nodesToTest.contains(n.name)) {
            nodesToTest.add(n.name);
          }
        } else {
          for (var subName in n.all) {
            final subNode = nodeMap[subName];
            if (subNode != null &&
                !ClashProtocolType.isGroupType(subNode.type) &&
                !nodesToTest.contains(subName)) {
              nodesToTest.add(subName);
            }
          }
        }
      }
    }

    if (nodesToTest.isEmpty) return;

    for (var name in nodesToTest) {
      _nodesTesting.add(name);
      _updateNodeLatency(name, isTesting: true);
    }
    setState(() {});

    final setting = SettingManager.getConfig();
    final testUrl = _getEffectiveTestUrl();
    final timeout = Duration(milliseconds: setting.delayTestTimeout);

    // Try Mihomo native group delay test first (core-level batch test)
    bool groupDelaySucceeded = false;
    try {
      final res = await ClashHttpApi.getGroupDelay(
        group.name,
        url: testUrl,
        timeout: timeout,
      );
      if (res.data != null && res.data!.isNotEmpty) {
        final groupDelays = res.data!;
        for (var name in nodesToTest) {
          final n = _nodeMap[name];
          if (n != null) {
            if (groupDelays.containsKey(name)) {
              final d = groupDelays[name]!;
              n.delay = d > 0 ? d : -1;
            } else {
              n.delay = -1;
            }
            _updateNodeLatency(name, delay: n.delay, isTesting: false);
          }
        }
        _nodesTesting.removeAll(nodesToTest);
        _recalculateGroupDelays();
        groupDelaySucceeded = true;
        if (mounted) setState(() {});
      }
    } catch (_) {
      groupDelaySucceeded = false;
    }

    if (!groupDelaySucceeded) {
      int nextIndex = 0;
      Future<void> worker() async {
        while (true) {
          if (nextIndex >= nodesToTest.length) break;
          final nodeName = nodesToTest[nextIndex++];
          try {
            final res = await ClashHttpApi.getDelay(
              nodeName,
              url: testUrl,
              timeout: timeout,
            );
            final testDelay = (res.data != null && res.data! > 0) ? res.data : -1;
            _nodeMap[nodeName]?.delay = testDelay;
            _updateNodeLatency(nodeName, delay: testDelay, isTesting: false);
          } catch (_) {
            _nodeMap[nodeName]?.delay = -1;
            _updateNodeLatency(nodeName, delay: -1, isTesting: false);
          } finally {
            _nodesTesting.remove(nodeName);
          }
        }
      }

      final workerCount = nodesToTest.length < 16 ? nodesToTest.length : 16;
      final workers = List.generate(workerCount, (_) => worker());
      await Future.wait(workers);
      _recalculateGroupDelays();

      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _testAllDelay() async {
    if (!_isVpnStarted) {
      final tcontext = Translations.of(context);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tcontext.meta.startingCoreAndTesting),
          duration: const Duration(seconds: 2),
        ),
      );
      VpnActionHandler.vpnConnect?.call("proxy_test", false);
      for (int i = 0; i < 15; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        final started = await VPNService.getStarted();
        if (started) {
          _isVpnStarted = true;
          break;
        }
      }
      if (!_isVpnStarted) return;
      await _fetchProxies();
    }

    final groups = _getProxyGroups();
    final Set<String> testedNames = {};
    final List<String> allLeafNodeNames = [];

    for (var g in groups) {
      final nodes = _getNodesForGroup(g);
      for (var n in nodes) {
        if (isRealLeafProxy(n) && !testedNames.contains(n.name)) {
          testedNames.add(n.name);
          allLeafNodeNames.add(n.name);
        }
      }
    }

    for (var n in _allNodes) {
      if (isRealLeafProxy(n) && !testedNames.contains(n.name)) {
        testedNames.add(n.name);
        allLeafNodeNames.add(n.name);
      }
    }

    if (allLeafNodeNames.isEmpty) return;

    for (var name in allLeafNodeNames) {
      _nodesTesting.add(name);
      _updateNodeLatency(name, isTesting: true);
    }
    setState(() {});

    final setting = SettingManager.getConfig();
    final testUrl = _getEffectiveTestUrl();

    int nextIndex = 0;
    Future<void> worker() async {
      while (true) {
        if (nextIndex >= allLeafNodeNames.length) break;
        final nodeName = allLeafNodeNames[nextIndex++];
        try {
          final res = await ClashHttpApi.getDelay(
            nodeName,
            url: testUrl,
            timeout: Duration(milliseconds: setting.delayTestTimeout),
          );
          final testDelay = (res.data != null && res.data! > 0) ? res.data : -1;
          _nodeMap[nodeName]?.delay = testDelay;
          _updateNodeLatency(nodeName, delay: testDelay, isTesting: false);
        } catch (_) {
          _nodeMap[nodeName]?.delay = -1;
          _updateNodeLatency(nodeName, delay: -1, isTesting: false);
        } finally {
          _nodesTesting.remove(nodeName);
        }
      }
    }

    final workerCount = allLeafNodeNames.length < 20 ? allLeafNodeNames.length : 20;
    final workers = List.generate(workerCount, (_) => worker());
    await Future.wait(workers);
    _recalculateGroupDelays();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _testTimeoutNodesDelay() async {
    if (!_isVpnStarted) {
      final tcontext = Translations.of(context);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tcontext.meta.startingCoreAndTesting),
          duration: const Duration(seconds: 2),
        ),
      );
      VpnActionHandler.vpnConnect?.call("proxy_test", false);
      for (int i = 0; i < 15; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        final started = await VPNService.getStarted();
        if (started) {
          _isVpnStarted = true;
          break;
        }
      }
      if (!_isVpnStarted) return;
      await _fetchProxies();
    }

    final targetNodes = _allNodes
        .where((n) => isRealLeafProxy(n) && (n.delay == null || n.delay! <= 0))
        .map((n) => n.name)
        .toSet()
        .toList();

    if (targetNodes.isEmpty) {
      if (mounted) {
        final tcontext = Translations.of(context);
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tcontext.meta.allNodesNormal),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    for (var name in targetNodes) {
      _nodesTesting.add(name);
      _updateNodeLatency(name, isTesting: true);
    }
    setState(() {});

    final setting = SettingManager.getConfig();
    final testUrl = _getEffectiveTestUrl();
    final timeout = Duration(milliseconds: setting.delayTestTimeout);

    int nextIndex = 0;
    Future<void> worker() async {
      while (true) {
        if (nextIndex >= targetNodes.length) break;
        final nodeName = targetNodes[nextIndex++];
        try {
          final res = await ClashHttpApi.getDelay(
            nodeName,
            url: testUrl,
            timeout: timeout,
          );
          final testDelay = (res.data != null && res.data! > 0) ? res.data : -1;
          _nodeMap[nodeName]?.delay = testDelay;
          _updateNodeLatency(nodeName, delay: testDelay, isTesting: false);
        } catch (_) {
          _nodeMap[nodeName]?.delay = -1;
          _updateNodeLatency(nodeName, delay: -1, isTesting: false);
        } finally {
          _nodesTesting.remove(nodeName);
        }
      }
    }

    final workerCount = targetNodes.length < 16 ? targetNodes.length : 16;
    final workers = List.generate(workerCount, (_) => worker());
    await Future.wait(workers);
    _recalculateGroupDelays();

    if (mounted) {
      setState(() {});
    }
  }

  List<ClashProxiesNode> _getProxyGroups() {
    List<ClashProxiesNode> groups = _allNodes.where((n) {
      return ClashProtocolType.isGroupType(n.type) && !n.hidden;
    }).toList();

    final leafNodes = _allNodes.where((n) => isRealLeafProxy(n)).toList();

    // Check if existing groups contain actual leaf nodes
    bool hasLeafNodesInGroups = false;
    for (var g in groups) {
      if (g.name.toUpperCase() != "GLOBAL" &&
          g.all.any((name) => leafNodes.any((l) => l.name == name))) {
        hasLeafNodesInGroups = true;
        break;
      }
    }

    if (!hasLeafNodesInGroups && leafNodes.isNotEmpty) {
      final List<ClashProxiesNode> synthesizedGroups = [];

      final t = Translations.of(context);
      final selName = t.meta.proxySelection;
      final autoName = t.meta.autoSelect;
      final hkName = t.meta.regionHk;
      final jpName = t.meta.regionJp;
      final sgName = t.meta.regionSg;
      final twName = t.meta.regionTw;
      final usName = t.meta.regionUs;
      final krName = t.meta.regionKr;

      // 1. Selector Group
      synthesizedGroups.add(
        ClashProxiesNode()
          ..name = selName
          ..type = "Selector"
          ..all = leafNodes.map((n) => n.name).toList()
          ..now = leafNodes.first.name,
      );

      // 2. URLTest Group
      synthesizedGroups.add(
        ClashProxiesNode()
          ..name = autoName
          ..type = "URLTest"
          ..all = leafNodes.map((n) => n.name).toList()
          ..now = leafNodes.first.name,
      );

      // 3. Regional groups (using NodeRegionHelper)
      final regions = <String, List<String>>{
        hkName: [],
        jpName: [],
        sgName: [],
        twName: [],
        usName: [],
        krName: [],
      };

      for (var node in leafNodes) {
        final reg = NodeRegionHelper.getRegion(node.name);
        if (reg.code == "HK") {
          regions[hkName]!.add(node.name);
        } else if (reg.code == "JP") {
          regions[jpName]!.add(node.name);
        } else if (reg.code == "SG") {
          regions[sgName]!.add(node.name);
        } else if (reg.code == "TW") {
          regions[twName]!.add(node.name);
        } else if (reg.code == "US") {
          regions[usName]!.add(node.name);
        } else if (reg.code == "KR") {
          regions[krName]!.add(node.name);
        }
      }

      regions.forEach((regionName, nodeNames) {
        if (nodeNames.isNotEmpty) {
          synthesizedGroups.add(
            ClashProxiesNode()
              ..name = regionName
              ..type = "Selector"
              ..all = nodeNames
              ..now = nodeNames.first,
          );
        }
      });

      final otherGroups = groups
          .where((g) => g.name != "Proxy" && g.name.toUpperCase() != "GLOBAL")
          .toList();
      groups = [...synthesizedGroups, ...otherGroups];
    }

    if (_currentMode == "global") {
      final globalGroups =
          groups.where((g) => g.name.toUpperCase() == "GLOBAL").toList();
      if (globalGroups.isNotEmpty) {
        return globalGroups;
      }
      if (leafNodes.isNotEmpty) {
        final primary = ClashHttpApi.findPrimaryRuleGroup(groups);
        final defaultNow = _pendingGroupSelections["GLOBAL"] ??
            (primary != null && primary.now.isNotEmpty
                ? primary.now
                : leafNodes.first.name);
        final allNames = <String>[
          ...leafNodes.map((n) => n.name),
          ...groups.map((g) => g.name),
        ];
        return [
          ClashProxiesNode()
            ..name = "GLOBAL"
            ..type = "Selector"
            ..all = allNames
            ..now = defaultNow,
        ];
      }
      return groups;
    } else {
      final nonGlobal =
          groups.where((g) => g.name.toUpperCase() != "GLOBAL").toList();
      if (nonGlobal.isNotEmpty) {
        return nonGlobal;
      }
      return groups;
    }
  }

  bool _isGroupExpandedByDefault(ClashProxiesNode group, int index) {
    if (_groupExpanded.containsKey(group.name)) {
      return _groupExpanded[group.name]!;
    }
    // Default to true (expanded) so all nodes under all proxy groups are immediately visible
    return true;
  }

  List<ClashProxiesNode> _getNodesForGroup(ClashProxiesNode group) {
    if (_nodeMap.isEmpty && _allNodes.isNotEmpty) {
      _nodeMap = {for (var n in _allNodes) n.name: n};
    }
    final nodeMap = _nodeMap;
    List<ClashProxiesNode> list = group.all
        .map((name) => nodeMap[name] ?? (ClashProxiesNode()..name = name))
        .where((n) {
          if (group.name.toUpperCase() == "GLOBAL") return true;
          return isRealLeafProxy(n) || ClashProtocolType.isGroupType(n.type);
        })
        .toList();

    // 1. Region filter: when a specific region is chosen, only keep real leaf nodes in that region
    if (_selectedRegionCode != "ALL") {
      list = list.where((n) {
        if (!isRealLeafProxy(n)) return false;
        final region = NodeRegionHelper.getRegion(n.name);
        return region.code == _selectedRegionCode;
      }).toList();
    }

    // 1.5. Source filter: when a specific subscription source is chosen, keep only its leaf nodes
    if (_selectedSourceTag != "ALL") {
      list = list.where((n) {
        if (!isRealLeafProxy(n)) return false;
        return ProfileMerger.extractSourceTag(n.name) == _selectedSourceTag;
      }).toList();
    }

    // 2. Hide timeout nodes filter
    if (_hideTimeoutNodes) {
      list = list.where((n) {
        if (ClashProtocolType.isGroupType(n.type)) {
          return n.delay == null || n.delay! >= 0;
        }
        if (!isRealLeafProxy(n)) return false;
        return n.delay == null || n.delay! >= 0;
      }).toList();
    }

    // 3. Search keyword & regex filter
    if (_searchKeyword.isNotEmpty) {
      RegExp? regex;
      try {
        if (_searchKeyword.contains('|') ||
            _searchKeyword.contains('.*') ||
            _searchKeyword.contains('^') ||
            _searchKeyword.contains(r'$') ||
            _searchKeyword.contains(r'\d') ||
            _searchKeyword.contains('[') ||
            _searchKeyword.contains('(')) {
          regex = RegExp(_searchKeyword, caseSensitive: false);
        }
      } catch (_) {
        regex = null;
      }

      list = list.where((n) {
        final region = NodeRegionHelper.getRegion(n.name);
        if (regex != null) {
          return regex.hasMatch(n.name) ||
              regex.hasMatch(region.name) ||
              regex.hasMatch(region.nameEn) ||
              regex.hasMatch(region.code) ||
              regex.hasMatch(n.type);
        }
        return n.name.toLowerCase().contains(_searchKeyword) ||
            region.name.toLowerCase().contains(_searchKeyword) ||
            region.nameEn.toLowerCase().contains(_searchKeyword) ||
            region.code.toLowerCase().contains(_searchKeyword) ||
            n.type.toLowerCase().contains(_searchKeyword);
      }).toList();
    }

    // 4. Sorting
    if (_sortMode == "delay_asc") {
      list.sort((a, b) {
        final aDelay = a.delay ?? 999999;
        final bDelay = b.delay ?? 999999;
        final aScore = aDelay < 0 ? 9999999 : (aDelay == 0 ? 999999 : aDelay);
        final bScore = bDelay < 0 ? 9999999 : (bDelay == 0 ? 999999 : bDelay);
        final cmp = aScore.compareTo(bScore);
        if (cmp != 0) return cmp;
        return a.name.compareTo(b.name);
      });
    } else if (_sortMode == "delay_desc") {
      list.sort((a, b) {
        final aDelay = a.delay ?? -1;
        final bDelay = b.delay ?? -1;
        final cmp = bDelay.compareTo(aDelay);
        if (cmp != 0) return cmp;
        return a.name.compareTo(b.name);
      });
    } else if (_sortMode == "name_asc") {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortMode == "name_desc") {
      list.sort((a, b) => b.name.compareTo(a.name));
    } else if (_sortMode == "region") {
      list.sort((a, b) {
        final regA = NodeRegionHelper.getRegion(a.name).name;
        final regB = NodeRegionHelper.getRegion(b.name).name;
        final cmp = regA.compareTo(regB);
        if (cmp != 0) return cmp;
        return a.name.compareTo(b.name);
      });
    } else if (_sortMode == "multiplier") {
      list.sort((a, b) {
        final multA = extractMultiplier(a.name);
        final multB = extractMultiplier(b.name);
        final cmp = multA.compareTo(multB);
        if (cmp != 0) return cmp;
        return a.name.compareTo(b.name);
      });
    }

    return list;
  }

  static double extractMultiplier(String name) => ProxyBoardScreen.extractMultiplier(name);

  static String getFlagEmoji(String name) => NodeRegionHelper.getFlag(name);

  void _showSortFilterBottomSheet() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tcontext = Translations.of(context);
    final isZh = tcontext.$meta.locale.languageCode.startsWith('zh');

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Header
                    Row(
                      children: [
                        const Icon(Icons.tune_rounded, size: 20, color: ThemeDefine.kColorBlue),
                        const SizedBox(width: 8),
                        Text(
                          tcontext.meta.sortAndFilterNodes,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _sortMode = "default";
                              _hideTimeoutNodes = false;
                              _selectedRegionCode = "ALL";
                              _selectedSourceTag = "ALL";
                            });
                            setSheetState(() {});
                            Navigator.pop(context);
                          },
                          child: Text(tcontext.meta.reset, style: const TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                    const Divider(height: 16),

                    // Sort section
                    Text(
                      tcontext.meta.sortOptions,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildSortOptionChip(
                          title: tcontext.meta.sortDefault,
                          icon: Icons.list_rounded,
                          mode: "default",
                          setSheetState: setSheetState,
                        ),
                        _buildSortOptionChip(
                          title: tcontext.meta.sortLatency,
                          icon: Icons.bolt_rounded,
                          mode: "delay_asc",
                          setSheetState: setSheetState,
                        ),
                        _buildSortOptionChip(
                          title: tcontext.meta.sortLatencyDesc,
                          icon: Icons.speed_rounded,
                          mode: "delay_desc",
                          setSheetState: setSheetState,
                        ),
                        _buildSortOptionChip(
                          title: tcontext.meta.sortName,
                          icon: Icons.sort_by_alpha_rounded,
                          mode: "name_asc",
                          setSheetState: setSheetState,
                        ),
                        _buildSortOptionChip(
                          title: tcontext.meta.sortNameDesc,
                          icon: Icons.sort_by_alpha_rounded,
                          mode: "name_desc",
                          setSheetState: setSheetState,
                        ),
                        _buildSortOptionChip(
                          title: tcontext.meta.sortRegion,
                          icon: Icons.public_rounded,
                          mode: "region",
                          setSheetState: setSheetState,
                        ),
                        _buildSortOptionChip(
                          title: tcontext.meta.sortMultiplier,
                          icon: Icons.percent_rounded,
                          mode: "multiplier",
                          setSheetState: setSheetState,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Filter section
                    Text(
                      tcontext.meta.filterOptions,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF262629) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.dividerColor.withValues(alpha: 0.3),
                          width: 0.8,
                        ),
                      ),
                      child: SwitchListTile(
                        title: Text(
                          tcontext.meta.hideTimeoutNodes,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          tcontext.meta.hideTimeoutNodesDesc,
                          style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                        ),
                        value: _hideTimeoutNodes,
                        activeThumbColor: ThemeDefine.kColorBlue,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                        onChanged: (val) {
                          setState(() {
                            _hideTimeoutNodes = val;
                          });
                          setSheetState(() {});
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Target Selector Shortcut
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        Navigator.pop(context);
                        _showLatencyTargetBottomSheet();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF262629) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: theme.dividerColor.withValues(alpha: 0.3),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            BrandVectorIcon(
                              id: _activeLatencyTarget.id,
                              size: 26,
                              borderRadius: 6,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tcontext.meta.speedtestScenario,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${_activeLatencyTarget.getDisplayName(isZh)} • ${_getEffectiveTestUrl()}",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortOptionChip({
    required String title,
    required IconData icon,
    required String mode,
    required StateSetter setSheetState,
  }) {
    final isSelected = _sortMode == mode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        setState(() {
          _sortMode = mode;
        });
        setSheetState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? ThemeDefine.kColorBlue
              : (isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? ThemeDefine.kColorBlue : theme.dividerColor.withValues(alpha: 0.3),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? Colors.white : theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLatencyTargetBottomSheet() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tcontext = Translations.of(context);
    final isZh = tcontext.$meta.locale.languageCode.startsWith('zh');
    final setting = SettingManager.getConfig();
    final presets = LatencyTestTarget.getPresets(setting.delayTestUrl);
    final customController = TextEditingController(
      text: _activeLatencyTarget.id == "custom" ? _activeLatencyTarget.url : "",
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Header
                    Row(
                      children: [
                        const Icon(Icons.radar_rounded, size: 20, color: ThemeDefine.kColorBlue),
                        const SizedBox(width: 8),
                        Text(
                          tcontext.meta.speedtestScenarioSwitch,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tcontext.meta.speedtestScenarioDesc,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    const Divider(height: 16),

                    // Quick Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              side: BorderSide(color: ThemeDefine.kColorBlue.withValues(alpha: 0.4)),
                            ),
                            icon: const Icon(Icons.bolt_rounded, size: 16, color: ThemeDefine.kColorBlue),
                            label: Text(
                              tcontext.meta.speedtestAllNodes,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            onPressed: _nodesTesting.isNotEmpty
                                ? null
                                : () {
                                    Navigator.pop(context);
                                    _testAllDelay();
                                  },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              side: BorderSide(color: Colors.orange.withValues(alpha: 0.4)),
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 16, color: Colors.orange),
                            label: Text(
                              tcontext.meta.retestTimeoutNodes,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            onPressed: _nodesTesting.isNotEmpty
                                ? null
                                : () {
                                    Navigator.pop(context);
                                    _testTimeoutNodesDelay();
                                  },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Preset target list
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: presets.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, idx) {
                          final target = presets[idx];
                          final isSelected = _activeLatencyTarget.id == target.id;

                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              setState(() {
                                _activeLatencyTarget = target;
                              });
                              setSheetState(() {});
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tcontext.meta.switchedTargetScenario(
                                      target: target.getDisplayName(isZh),
                                    ),
                                  ),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? ThemeDefine.kColorBlue.withValues(alpha: 0.12)
                                    : (isDark ? const Color(0xFF262629) : const Color(0xFFF8FAFC)),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? ThemeDefine.kColorBlue
                                      : theme.dividerColor.withValues(alpha: 0.25),
                                  width: isSelected ? 1.2 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  BrandVectorIcon(
                                    id: target.id,
                                    size: 32,
                                    borderRadius: 8,
                                    isSelected: isSelected,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          target.getDisplayName(isZh),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                            color: isSelected ? ThemeDefine.kColorBlue : null,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          target.url,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Custom URL input
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _activeLatencyTarget.id == "custom"
                              ? ThemeDefine.kColorBlue
                              : theme.dividerColor.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          BrandVectorIcon(
                            id: 'custom',
                            size: 26,
                            borderRadius: 6,
                            isSelected: _activeLatencyTarget.id == "custom",
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: customController,
                              decoration: InputDecoration(
                                hintText: tcontext.meta.customUrlPrompt,
                                hintStyle: const TextStyle(fontSize: 12),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ThemeDefine.kColorBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            onPressed: () {
                              final text = customController.text.trim();
                              if (text.isNotEmpty && text.contains("://")) {
                                setState(() {
                                  _activeLatencyTarget = LatencyTestTarget(
                                    id: "custom",
                                    name: tcontext.meta.customTarget,
                                    nameEn: "Custom Target",
                                    icon: "🌐",
                                    url: text,
                                  );
                                });
                                Navigator.pop(context);
                              }
                            },
                            child: Text(tcontext.meta.apply, style: const TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showNodeDetailDialog(ClashProxiesNode group, ClashProxiesNode node) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tcontext = Translations.of(context);
    final isZh = tcontext.$meta.locale.languageCode.startsWith('zh');
    final region = NodeRegionHelper.getRegion(node.name);

    String delayInfo = tcontext.meta.notTested;
    Color delayColor = Colors.grey;
    if (node.delay != null) {
      if (node.delay! < 0) {
        delayInfo = tcontext.meta.timeoutOrFailed;
        delayColor = Colors.redAccent;
      } else if (node.delay! > 0) {
        delayInfo = "${node.delay} ms";
        if (node.delay! < 300) {
          delayColor = ThemeDefine.kColorGreenBright;
        } else if (node.delay! < 800) {
          delayColor = Colors.lightGreen;
        } else if (node.delay! < 1200) {
          delayColor = Colors.amber;
        } else {
          delayColor = Colors.orange;
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          titlePadding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          actionsPadding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          title: Row(
            children: [
              Text(
                region.flag,
                style: TextStyle(
                  fontSize: 22,
                  fontFamily: Platform.isWindows ? 'Emoji' : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  NodeRegionHelper.getDisplayNameWithoutFlag(node.name),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 12),
              _buildDetailRow(tcontext.meta.identifiedRegion, "${region.flag} ${region.getDisplayName(isZh)} (${region.code})"),
              _buildDetailRow(tcontext.meta.nodeProtocol, node.type.isEmpty ? "Unknown" : node.type.toUpperCase()),
              _buildDetailRow(tcontext.meta.currentLatency, delayInfo, valueColor: delayColor, isBold: true),
              _buildDetailRow(
                tcontext.meta.testScenario,
                _activeLatencyTarget.getDisplayName(isZh),
                customValue: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BrandVectorIcon(
                      id: _activeLatencyTarget.id,
                      size: 16,
                      borderRadius: 4,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _activeLatencyTarget.getDisplayName(isZh),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDetailRow(tcontext.meta.belongsToGroup, group.name),
              const Divider(height: 16),
            ],
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: Text(tcontext.meta.copyNodeName),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: node.name));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tcontext.meta.nodeNameCopied),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.bolt_rounded, size: 16),
              label: Text(tcontext.meta.testSingleNode),
              onPressed: () {
                Navigator.pop(context);
                _testNodeDelay(node);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeDefine.kColorBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(context);
                _selectNode(group, node);
              },
              child: Text(tcontext.meta.selectThisNode),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
    Widget? customValue,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: customValue ??
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                    color: valueColor ?? theme.colorScheme.onSurface,
                    fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null,
                  ),
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalChipBar({
    required ScrollController controller,
    required List<Widget> items,
    EdgeInsetsGeometry margin = const EdgeInsets.only(bottom: 2),
  }) {
    return Container(
      height: 32,
      margin: margin,
      child: Listener(
        onPointerSignal: (pointerSignal) {
          if (pointerSignal is PointerScrollEvent) {
            final delta = pointerSignal.scrollDelta.dy != 0
                ? pointerSignal.scrollDelta.dy
                : pointerSignal.scrollDelta.dx;
            if (delta != 0 && controller.hasClients) {
              controller.position.pointerScroll(delta);
            }
          }
        },
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          child: ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) => items[index],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required bool isSelected,
    required String label,
    IconData? icon,
    Color? accentColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = accentColor ?? ThemeDefine.kColorBlue;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: ThemeDefine.duration(const Duration(milliseconds: 200)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor
              : (isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? activeColor
                : theme.dividerColor.withValues(alpha: 0.25),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: isSelected ? Colors.white : activeColor,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceFilterBar(List<ClashProxiesNode> leafNodes) {
    if (leafNodes.isEmpty) return const SizedBox.shrink();
    final counts = <String, int>{};
    for (final n in leafNodes) {
      final tag = ProfileMerger.extractSourceTag(n.name);
      if (tag != null) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final availableSources = ProfileMerger.extractAvailableSources(
      leafNodes.map((n) => n.name),
    );
    if (availableSources.length < 2) return const SizedBox.shrink();

    final tcontext = Translations.of(context);
    final items = <Widget>[
      _buildFilterPill(
        isSelected: _selectedSourceTag == "ALL",
        label: "${tcontext.meta.allSources} (${leafNodes.length})",
        icon: Icons.layers_rounded,
        accentColor: Colors.teal,
        onTap: () {
          setState(() {
            _selectedSourceTag = "ALL";
          });
        },
      ),
      for (final source in availableSources)
        _buildFilterPill(
          isSelected: _selectedSourceTag == source,
          label: "$source (${counts[source] ?? 0})",
          accentColor: Colors.teal,
          onTap: () {
            setState(() {
              _selectedSourceTag =
                  (_selectedSourceTag == source) ? "ALL" : source;
            });
          },
        ),
    ];

    return _buildHorizontalChipBar(
      controller: _sourceScrollController,
      items: items,
      margin: const EdgeInsets.only(bottom: 6),
    );
  }

  Widget _buildRegionFilterBar(List<ClashProxiesNode> leafNodes) {
    if (leafNodes.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tcontext = Translations.of(context);
    final isZh = tcontext.$meta.locale.languageCode.startsWith('zh');
    final regionSummaries = NodeRegionHelper.extractAvailableRegions(leafNodes);

    final List<Widget> items = [];

    // 1. Quick Latency Sort Pill
    final isDelayAsc = _sortMode == "delay_asc";
    items.add(
      InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _sortMode = isDelayAsc ? "default" : "delay_asc";
          });
        },
        child: AnimatedContainer(
          duration: ThemeDefine.duration(const Duration(milliseconds: 200)),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isDelayAsc
                ? ThemeDefine.kColorBlue
                : (isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDelayAsc
                  ? ThemeDefine.kColorBlue
                  : theme.dividerColor.withValues(alpha: 0.25),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 14,
                color: isDelayAsc ? Colors.white : ThemeDefine.kColorBlue,
              ),
              const SizedBox(width: 4),
              Text(
                isDelayAsc ? "${tcontext.meta.fastest} ✓" : tcontext.meta.sortLatency,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isDelayAsc ? FontWeight.w700 : FontWeight.w500,
                  color: isDelayAsc
                      ? Colors.white
                      : theme.colorScheme.onSurface.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // 2. Quick Hide Timeout Pill
    final timeoutCount = leafNodes.where((n) => n.delay != null && n.delay! < 0).length;
    final hideTimeoutText = _hideTimeoutNodes
        ? (timeoutCount > 0
            ? "${tcontext.meta.filteredTimeout} ($timeoutCount) ✓"
            : "${tcontext.meta.filteredTimeout} ✓")
        : (timeoutCount > 0
            ? "${tcontext.meta.hideTimeout} ($timeoutCount)"
            : tcontext.meta.hideTimeout);

    items.add(
      InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _hideTimeoutNodes = !_hideTimeoutNodes;
          });
        },
        child: AnimatedContainer(
          duration: ThemeDefine.duration(const Duration(milliseconds: 200)),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _hideTimeoutNodes
                ? ThemeDefine.kColorBlue
                : (isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hideTimeoutNodes
                  ? ThemeDefine.kColorBlue
                  : theme.dividerColor.withValues(alpha: 0.25),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.visibility_off_rounded,
                size: 13,
                color: _hideTimeoutNodes
                    ? Colors.white
                    : (timeoutCount > 0 ? Colors.orange : theme.colorScheme.onSurface.withValues(alpha: 0.6)),
              ),
              const SizedBox(width: 4),
              Text(
                hideTimeoutText,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: _hideTimeoutNodes ? FontWeight.w700 : FontWeight.w500,
                  color: _hideTimeoutNodes
                      ? Colors.white
                      : theme.colorScheme.onSurface.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // 3. Divider & Region Chips
    if (regionSummaries.length > 1) {
      items.add(
        Center(
          child: Container(
            width: 1,
            height: 16,
            color: theme.dividerColor.withValues(alpha: 0.4),
          ),
        ),
      );

      for (final summary in regionSummaries) {
        final isSelected = _selectedRegionCode == summary.region.code;
        items.add(
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                if (_selectedRegionCode == summary.region.code) {
                  _selectedRegionCode = "ALL";
                } else {
                  _selectedRegionCode = summary.region.code;
                }
              });
            },
            child: AnimatedContainer(
              duration: ThemeDefine.duration(const Duration(milliseconds: 200)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? ThemeDefine.kColorBlue
                    : (isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9)),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                    ? ThemeDefine.kColorBlue
                    : theme.dividerColor.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    summary.region.flag,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: Platform.isWindows ? 'Emoji' : null,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${summary.region.getDisplayName(isZh)} (${summary.count})",
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : theme.colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    return _buildHorizontalChipBar(
      controller: _regionScrollController,
      items: items,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
    if (_currentMode.isEmpty || _currentMode != activeMode) {
      _currentMode = activeMode;
    }
    final tcontext = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isZh = tcontext.$meta.locale.languageCode.startsWith('zh');
    final leafNodes = _allNodes.where((n) => isRealLeafProxy(n)).toList();
    if (_selectedSourceTag != "ALL" && leafNodes.isNotEmpty) {
      final sources = ProfileMerger.extractAvailableSources(
        leafNodes.map((n) => n.name),
      );
      if (!sources.contains(_selectedSourceTag)) {
        _selectedSourceTag = "ALL";
      }
    }
    final rawGroups = _getProxyGroups();
    final isFilteringNodes = _selectedRegionCode != "ALL" ||
        _selectedSourceTag != "ALL" ||
        _searchKeyword.isNotEmpty ||
        _hideTimeoutNodes;
    final groups = isFilteringNodes
        ? rawGroups.where((g) => _getNodesForGroup(g).isNotEmpty).toList()
        : rawGroups;

    final hasFilterActive =
        _sortMode != "default" ||
        _hideTimeoutNodes ||
        _selectedRegionCode != "ALL" ||
        _selectedSourceTag != "ALL";

    return Scaffold(
      appBar: WmimoAppBar(
        title: tcontext.meta.proxy,
        actions: [
          // Running Mode Switch: [ 规则 | 全局 | 直连 ]
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF262629) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildModeButton("rule", tcontext.meta.rule),
                  _buildModeButton("global", tcontext.meta.global),
                  _buildModeButton("direct", tcontext.meta.direct),
                ],
              ),
            ),
          ),

          // Toggle Collapse / Expand All button
          IconButton(
            tooltip: groups.any((g) => _isGroupExpandedByDefault(g, groups.indexOf(g)))
                ? tcontext.meta.collapseAll
                : tcontext.meta.expandAll,
            onPressed: () {
              final anyExpanded = groups.any(
                (g) => _isGroupExpandedByDefault(g, groups.indexOf(g)),
              );
              setState(() {
                for (var g in groups) {
                  _groupExpanded[g.name] = !anyExpanded;
                }
              });
            },
            icon: Icon(
              groups.any((g) => _isGroupExpandedByDefault(g, groups.indexOf(g)))
                  ? Icons.unfold_less_rounded
                  : Icons.unfold_more_rounded,
            ),
          ),

          // Sort & Filter button
          IconButton(
            tooltip: tcontext.meta.sortAndFilterNodes,
            onPressed: _showSortFilterBottomSheet,
            style: hasFilterActive
                ? IconButton.styleFrom(
                    backgroundColor: ThemeDefine.kColorBlue.withValues(alpha: 0.16),
                    foregroundColor: ThemeDefine.kColorBlue,
                  )
                : null,
            icon: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: hasFilterActive ? ThemeDefine.kColorBlue : null,
                ),
                if (hasFilterActive)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: ThemeDefine.kColorBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Chain Proxy button
          IconButton(
            tooltip: "${tcontext.chain_proxy.title} (Beta)",
            icon: Builder(
              builder: (context) {
                final enabledChains = ChainProxyManager.enabledCount;
                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.link_rounded,
                      color: enabledChains > 0 ? ThemeDefine.kColorBlue : null,
                    ),
                    if (enabledChains > 0)
                      Positioned(
                        top: -4,
                        right: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                          decoration: BoxDecoration(
                            color: ThemeDefine.kColorBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            enabledChains > 9 ? "9+" : "$enabledChains",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  settings: ChainProxyScreen.routSettings(),
                  builder: (context) => const ChainProxyScreen(),
                ),
              );
              if (mounted) {
                setState(() {});
              }
              _fetchProxies();
            },
          ),

          // Latency Test All button
          GestureDetector(
            onLongPress: _showLatencyTargetBottomSheet,
            child: IconButton(
              tooltip:
                  "${tcontext.meta.latencyTest} (${_activeLatencyTarget.getDisplayName(isZh)})",
              onPressed: _nodesTesting.isNotEmpty ? null : _testAllDelay,
              icon: _nodesTesting.isNotEmpty
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                          ThemeDefine.kColorBlue,
                        ),
                      ),
                    )
                  : const Icon(Icons.bolt_rounded),
            ),
          ),

          // Refresh button
          IconButton(
            tooltip: tcontext.meta.refresh,
            onPressed: () => _fetchProxies(showLoadingIndicator: true),
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 0),
          child: Column(
            children: [
              // Search Bar + Target Selector Chip Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: WmimoSearchBar(
                        controller: _searchController,
                        hintText: tcontext.meta.searchProxies,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Test Target Selector Chip
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: _showLatencyTargetBottomSheet,
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF262629)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: theme.dividerColor.withValues(alpha: 0.25),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.radar_rounded,
                              size: 15,
                              color: ThemeDefine.kColorBlue,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _activeLatencyTarget
                                  .getDisplayName(isZh)
                                  .replaceAll(
                                    RegExp(r'^[^\w\s\u4e00-\u9fa5]+'),
                                    '',
                                  )
                                  .trim(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Source Filter Chips Bar (when 2+ merged sources exist)
              _buildSourceFilterBar(leafNodes),

              // Region Filter Chips Bar
              _buildRegionFilterBar(leafNodes),
              const SizedBox(height: 6),

              // Active Chain Proxy Status Banner
              if (ChainProxyManager.enabledCount > 0)
                Builder(
                  builder: (context) {
                    final primaryGroup =
                        ClashHttpApi.findPrimaryRuleGroup(groups);
                    final activeChain = primaryGroup != null
                        ? ChainProxyManager.findChainByName(primaryGroup.now)
                        : null;
                    final bannerColor = activeChain != null
                        ? ThemeDefine.kColorGreenBright
                        : ThemeDefine.kColorBlue;
                    final label = activeChain != null
                        ? "${tcontext.chain_proxy.title}: ${activeChain.name}"
                        : tcontext.chain_proxy.active_count(
                            active: ChainProxyManager.enabledCount,
                            total: ChainProxyManager.items.length,
                          );

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              settings: ChainProxyScreen.routSettings(),
                              builder: (context) => const ChainProxyScreen(),
                            ),
                          );
                          if (mounted) {
                            setState(() {});
                          }
                          _fetchProxies();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: bannerColor.withValues(
                              alpha: isDark ? 0.14 : 0.08,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: bannerColor.withValues(alpha: 0.3),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.link_rounded,
                                size: 16,
                                color: bannerColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: bannerColor,
                                    fontFamilyFallback: Platform.isWindows
                                        ? const ['Emoji']
                                        : null,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: bannerColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

              // Direct Mode Notice Banner
              if (_currentMode == "direct")
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF262629) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ThemeDefine.kColorAmber.withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.swap_horiz_rounded,
                        size: 18,
                        color: ThemeDefine.kColorAmber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tcontext.meta.directModeBannerTip,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.85)
                                : const Color(0xFF92400E),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ThemeDefine.kColorBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () => _changeMode("rule"),
                        child: Text(
                          tcontext.meta.rule,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Offline Status Notice Banner (when VPN not connected but groups exist)
              if (!_isVpnStarted && groups.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF262629) : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ThemeDefine.kColorBlue.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 18,
                        color: ThemeDefine.kColorBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tcontext.meta.offlinePreviewPrompt,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.8)
                                : const Color(0xFF1E40AF),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ThemeDefine.kColorBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () {
                          VpnActionHandler.vpnConnect?.call("proxy_page", false);
                        },
                        child: Text(
                          tcontext.meta.connect,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Proxy Groups & Node Cards Grid
              Expanded(
                child: groups.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.alt_route_rounded,
                              size: 52,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.25),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ProfileManager.getProfiles().isEmpty
                                  ? tcontext.meta.noProfilesYet
                                  : tcontext.meta.noFilterResults,
                              style: TextStyle(
                                fontSize: 14,
                                color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ThemeDefine.kColorBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: Icon(
                                ProfileManager.getProfiles().isEmpty
                                    ? Icons.add_rounded
                                    : Icons.refresh_rounded,
                                size: 18,
                              ),
                              label: Text(
                                ProfileManager.getProfiles().isEmpty
                                    ? tcontext.meta.addProfile
                                    : tcontext.meta.refresh,
                              ),
                              onPressed: () async {
                                if (ProfileManager.getProfiles().isEmpty) {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      settings:
                                          AddProfileByUrlScreen.routSettings(),
                                      builder: (context) =>
                                          const AddProfileByUrlScreen(),
                                    ),
                                  );
                                  _debouncedFetchProxies(showLoading: true);
                                } else {
                                  _debouncedFetchProxies(showLoading: true);
                                }
                              },
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        itemCount: groups.length,
                        itemBuilder: (context, index) {
                          final group = groups[index];
                          return _buildGroupSection(group, index);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton(String modeKey, String label) {
    final activeMode = ClashSettingManager.getConfigsMode().name.toLowerCase();
    final isSelected = (_currentMode.isNotEmpty ? _currentMode : activeMode) == modeKey;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => _changeMode(modeKey),
      child: AnimatedContainer(
        duration: ThemeDefine.duration(const Duration(milliseconds: 160)),
        curve: ThemeDefine.kCurveStandard,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? ThemeDefine.kColorBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: AnimatedDefaultTextStyle(
          duration: ThemeDefine.duration(const Duration(milliseconds: 160)),
          curve: ThemeDefine.kCurveStandard,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildGroupSection(ClashProxiesNode group, int index) {
    final tcontext = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isZh = tcontext.$meta.locale.languageCode.startsWith('zh');
    final isExpanded = _isGroupExpandedByDefault(group, index);
    final nodes = _getNodesForGroup(group);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.dividerColor.withValues(alpha: 0.4),
            width: 0.8,
          ),
        ),
        child: AnimatedSize(
          duration: ThemeDefine.durationView,
          curve: ThemeDefine.kCurveStandard,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Header
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    _groupExpanded[group.name] = !isExpanded;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      // Group Name
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: (screenWidth - 220).clamp(80.0, screenWidth >= 640 ? 280.0 : 140.0),
                        ),
                        child: Text(
                          group.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Group Type Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (group.type.toLowerCase() == "selector" || group.type.toLowerCase() == "select")
                              ? ThemeDefine.kColorBlue.withValues(alpha: 0.15)
                              : Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          (group.type.toLowerCase() == "selector" || group.type.toLowerCase() == "select")
                              ? tcontext.meta.manualSelect
                              : "${group.type} ${tcontext.meta.autoSelect}",
                          style: TextStyle(
                            color: (group.type.toLowerCase() == "selector" || group.type.toLowerCase() == "select")
                                ? ThemeDefine.kColorBlue
                                : Colors.orange.shade700,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Currently Selected Node Badge
                      if (group.now.isNotEmpty)
                        Builder(
                          builder: (context) {
                            final flag = getFlagEmoji(group.now);
                            final displayName = NodeRegionHelper.getDisplayNameWithoutFlag(group.now);
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: AnimatedSwitcher(
                                  duration: ThemeDefine.durationMicro,
                                  layoutBuilder: (currentChild, previousChildren) {
                                    return Stack(
                                      alignment: AlignmentDirectional.centerStart,
                                      children: <Widget>[
                                        ...previousChildren,
                                        if (currentChild != null) currentChild,
                                      ],
                                    );
                                  },
                                  child: Row(
                                    key: ValueKey<String>(group.now),
                                    children: [
                                      Text(
                                        flag,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontFamily: Platform.isWindows ? 'Emoji' : null,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          displayName,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: ThemeDefine.kColorBlue,
                                            fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      else
                        const Spacer(),

                      // Ping this group button
                      Tooltip(
                        message: "${tcontext.meta.speedTestGroup} (${_activeLatencyTarget.getDisplayName(isZh)})",
                        child: InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => _testGroupDelay(group),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.bolt_rounded,
                              size: 18,
                              color: Colors.orangeAccent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Node Count Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "${nodes.length}",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Expand/Collapse Chevron
                      AnimatedRotation(
                        turns: isExpanded ? 0.0 : 0.5,
                        duration: ThemeDefine.durationState,
                        curve: ThemeDefine.kCurveStandard,
                        child: Icon(
                          Icons.keyboard_arrow_up_rounded,
                          size: 20,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Nodes Grid (Clash Verge Card Grid)
              if (isExpanded && nodes.isNotEmpty) ...[
                const Divider(height: 1, thickness: 0.6),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive columns: 1 on small width, 2 on medium, 3 or 4 on desktop
                      int crossAxisCount = (constraints.maxWidth / 240).floor().clamp(1, 4);
                      final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                      final cardExtent = (56.0 * textScale).clamp(54.0, 74.0);

                      return GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: nodes.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisExtent: cardExtent,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                        ),
                        itemBuilder: (context, nodeIndex) {
                          final node = nodes[nodeIndex];
                          final isSelected = group.now == node.name;
                          return _buildNodeCard(group, node, isSelected);
                        },
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNodeLatencyBadge(BuildContext context, ClashProxiesNode node) {
    final theme = Theme.of(context);
    final notifier = _getLatencyNotifier(
      node.name,
      node.delay,
      _nodesTesting.contains(node.name),
    );

    return ValueListenableBuilder<NodeLatencyState>(
      valueListenable: notifier,
      builder: (context, state, _) {
        final isTesting = state.isTesting;
        final delay = state.delay;

        Color delayColor = ThemeDefine.kColorGreenBright;
        String delayText = "";

        if (isTesting) {
          delayText = "...";
          delayColor = theme.colorScheme.onSurface.withValues(alpha: 0.4);
        } else if (delay == null || delay == 0) {
          delayText = "";
        } else if (delay < 0) {
          delayText = "Error";
          delayColor = Colors.redAccent;
        } else {
          delayText = "$delay";
          if (delay < 300) {
            delayColor = ThemeDefine.kColorGreenBright;
          } else if (delay < 800) {
            delayColor = Colors.lightGreen;
          } else if (delay < 1200) {
            delayColor = Colors.amber;
          } else {
            delayColor = Colors.orange;
          }
        }

        return InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () => _testNodeDelay(node),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: AnimatedSwitcher(
              duration: ThemeDefine.durationMicro,
              child: isTesting
                  ? const SizedBox(
                      key: ValueKey<String>('testing'),
                      width: 10,
                      height: 10,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    )
                  : Text(
                      delayText,
                      key: ValueKey<String>(delayText),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                        color: delayColor,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNodeCard(ClashProxiesNode group, ClashProxiesNode node, bool isSelected) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final flag = getFlagEmoji(node.name);
    final displayName = NodeRegionHelper.getDisplayNameWithoutFlag(node.name);

    return RepaintBoundary(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(ThemeDefine.kRadiusSmall),
        child: InkWell(
          borderRadius: BorderRadius.circular(ThemeDefine.kRadiusSmall),
          onTap: () {
            HapticFeedback.selectionClick();
            _selectNode(group, node);
          },
          onLongPress: () {
            HapticFeedback.mediumImpact();
            _showNodeDetailDialog(group, node);
          },
          child: AnimatedContainer(
            duration: ThemeDefine.duration(const Duration(milliseconds: 160)),
            curve: ThemeDefine.kCurveStandard,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.14 : 0.08)
                  : (isDark
                      ? const Color(0xFF141416).withValues(alpha: 0.6)
                      : const Color(0xFFFFFFFF)),
              borderRadius: BorderRadius.circular(ThemeDefine.kRadiusSmall),
              border: Border.all(
                color: isSelected
                    ? ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.55 : 0.45)
                    : theme.dividerColor.withValues(alpha: isDark ? 0.2 : 0.3),
                width: isSelected ? 1.1 : 0.8,
              ),
            ),
            child: Row(
              children: [
                // Flag emoji
                Text(
                  flag,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: Platform.isWindows ? 'Emoji' : null,
                  ),
                ),
                const SizedBox(width: 6),

                // Node Name & Protocol Tags
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: ThemeDefine.duration(const Duration(milliseconds: 160)),
                        curve: ThemeDefine.kCurveStandard,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? ThemeDefine.kColorBlue
                              : theme.colorScheme.onSurface,
                          fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null,
                        ),
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (node.type.isNotEmpty && node.type != ClashProtocolType.selector.name)
                        Row(
                          children: [
                            if (ChainProxyManager.findChainByName(node.name) != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0.5),
                                decoration: BoxDecoration(
                                  color: ThemeDefine.kColorBlue.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Text(
                                  Translations.of(context).chain_proxy.hop_count_badge(
                                    count: ChainProxyManager.findChainByName(node.name)!.hops.length,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeDefine.kColorBlue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 3),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                node.type.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            const SizedBox(width: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                "UDP",
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),

                // Latency Badge / Test Trigger
                _buildNodeLatencyBadge(context, node),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
