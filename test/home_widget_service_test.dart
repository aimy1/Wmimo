import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libclash_vpn_service/state.dart';
import 'package:libclash_vpn_service/vpn_service.dart';
import 'package:wmimo/app/clash/clash_config.dart';
import 'package:wmimo/app/modules/core_watchdog.dart';
import 'package:wmimo/app/utils/app_scheme_actions.dart';
import 'package:wmimo/app/utils/app_utils.dart';
import 'package:wmimo/app/utils/home_widget_service.dart';
import 'package:wmimo/app/utils/vpn_action_handler.dart';
import 'package:wmimo/i18n/strings.g.dart';

void main() {
  group('HomeWidgetService - Traffic & Speed Formatting Tests', () {
    test('Formats byte counts and speeds accurately', () {
      expect(HomeWidgetService.formatBytes(0), '0 B');
      expect(HomeWidgetService.formatBytes(-50), '0 B');
      expect(HomeWidgetService.formatBytes(512), '512 B');
      expect(HomeWidgetService.formatBytes(1024 * 12), '12.0 KB');
      expect(HomeWidgetService.formatBytes(1024 * 1024 * 5), '5.0 MB');
      expect(HomeWidgetService.formatBytes(1024 * 1024 * 1024 * 2), '2.0 GB');

      expect(HomeWidgetService.formatSpeed(0), '0 B/s');
      expect(HomeWidgetService.formatSpeed(1024 * 256), '256.0 KB/s');
      expect(HomeWidgetService.formatSpeed(1024 * 1024 * 10), '10.0 MB/s');
    });

    test('Cycles and parses outbound modes cleanly', () {
      expect(
        HomeWidgetService.nextMode(ClashConfigsMode.rule),
        ClashConfigsMode.global,
      );
      expect(
        HomeWidgetService.nextMode(ClashConfigsMode.global),
        ClashConfigsMode.direct,
      );
      expect(
        HomeWidgetService.nextMode(ClashConfigsMode.direct),
        ClashConfigsMode.rule,
      );

      expect(HomeWidgetService.parseMode('rule'), ClashConfigsMode.rule);
      expect(HomeWidgetService.parseMode('GLOBAL'), ClashConfigsMode.global);
      expect(HomeWidgetService.parseMode('Direct'), ClashConfigsMode.direct);
      expect(HomeWidgetService.parseMode('invalid'), isNull);
    });

    test('Enriches node display names with region flags while preserving raw names', () {
      expect(HomeWidgetService.formatNodeDisplayName('香港 IEPL 01'), '🇭🇰 香港 IEPL 01');
      expect(HomeWidgetService.formatNodeDisplayName('🇭🇰 香港 IEPL 01'), '🇭🇰 香港 IEPL 01');
      expect(HomeWidgetService.formatNodeDisplayName('Tokyo BGP 02'), '🇯🇵 Tokyo BGP 02');
      expect(HomeWidgetService.formatNodeDisplayName('自动选择'), '⚡ 自动选择');
    });
  });

  group('HomeWidgetService - Snapshot Serialization & Quota Calculation Tests', () {
    test('Builds complete widget snapshot with quota and node list', () async {
      final zhTranslations = await AppLocale.zhCn.build();
      final labels = HomeWidgetService.buildLocalizedLabels(zhTranslations);

      final nodes = [
        const WmimoWidgetNodeItem(name: '自动选择', delay: 35, selected: false),
        const WmimoWidgetNodeItem(name: '🇭🇰 香港 IEPL 01', delay: 42, selected: true),
        const WmimoWidgetNodeItem(name: '🇯🇵 东京 BGP 02', delay: 68, selected: false),
      ];
      final profiles = [
        const WmimoWidgetProfileItem(id: 'sub1.yaml', name: '主力订阅', selected: true),
        const WmimoWidgetProfileItem(id: 'sub2.yaml', name: '备用线路', selected: false),
      ];

      final snap = HomeWidgetService.buildSnapshotMap(
        vpnState: FlutterVpnServiceState.connected,
        mode: 'rule',
        profileId: 'sub1.yaml',
        profileName: '主力订阅',
        groupName: '节点选择',
        currentNode: '🇭🇰 香港 IEPL 01',
        currentDelay: 42,
        controlPort: 9090,
        controlSecret: 'test-secret',
        upSpeed: 1024 * 512,
        downSpeed: 1024 * 1024 * 8,
        upTotal: 1024 * 1024 * 100,
        downTotal: 1024 * 1024 * 900,
        subUsed: 1024 * 1024 * 1024 * 25,
        subTotal: 1024 * 1024 * 1024 * 100,
        subExpire: '2026-12-31',
        nodes: nodes,
        profiles: profiles,
        actionToken: 'tok_123456',
        labels: labels,
      );

      expect(snap['connected'], isTrue);
      expect(snap['transitioning'], isFalse);
      expect(snap['vpnState'], 'connected');
      expect(snap['mode'], 'rule');
      expect(snap['currentNode'], '🇭🇰 香港 IEPL 01');
      expect(snap['currentDelay'], 42);
      expect(snap['upSpeedText'], '512.0 KB/s');
      expect(snap['downSpeedText'], '8.0 MB/s');
      expect(snap['subPercent'], 25);
      expect(snap['subRemainingText'], '75.0 GB');
      expect((snap['nodes'] as List).length, 3);
      expect((snap['profiles'] as List).length, 2);
      expect((snap['labels'] as Map)['statusTitle'], '节点状态');
      expect((snap['labels'] as Map)['trafficTitle'], '实时流量');
      expect((snap['labels'] as Map)['quickSwitchTitle'], '快捷切换');
    });

    test('All 9 locales provide non-empty widget localized labels', () async {
      for (final locale in AppLocale.values) {
        final tr = await locale.build();
        final labels = HomeWidgetService.buildLocalizedLabels(tr);
        for (final entry in labels.entries) {
          expect(
            entry.value.trim().isNotEmpty,
            isTrue,
            reason: '${locale.languageTag} widget.${entry.key} must not be empty',
          );
        }
      }
    });
  });

  group('HomeWidgetService - Authenticated Deep Link URI Parsing Tests', () {
    const validToken = 'a1b2c3d4e5f600112233445566778899';

    test('Rejects URIs with missing or mismatched action token', () {
      final noTokenUri = Uri.parse('wmimo://widget?action=connect');
      expect(
        HomeWidgetService.parseWidgetUri(noTokenUri, expectedToken: validToken),
        isNull,
      );

      final wrongTokenUri = Uri.parse('wmimo://widget?action=connect&token=forged');
      expect(
        HomeWidgetService.parseWidgetUri(wrongTokenUri, expectedToken: validToken),
        isNull,
      );
    });

    test('Parses valid authenticated widget commands accurately', () {
      expect(AppSchemeActions.widgetAction(), 'widget');

      final connectUri = Uri.parse(
        'wmimo://widget?action=connect&background=true&token=$validToken',
      );
      final connectCmd = HomeWidgetService.parseWidgetUri(
        connectUri,
        expectedToken: validToken,
      );
      expect(connectCmd, isNotNull);
      expect(connectCmd!.action, 'connect');
      expect(connectCmd.background, isTrue);

      final profileUri = Uri.parse(
        'wmimo://widget?action=switch-profile&profileId=sub_hk.yaml&token=$validToken',
      );
      final profileCmd = HomeWidgetService.parseWidgetUri(
        profileUri,
        expectedToken: validToken,
      );
      expect(profileCmd, isNotNull);
      expect(profileCmd!.action, 'switch-profile');
      expect(profileCmd.profileId, 'sub_hk.yaml');

      final openUri = Uri.parse(
        'wmimo://widget?action=open&tab=connections&token=$validToken',
      );
      final openCmd = HomeWidgetService.parseWidgetUri(
        openUri,
        expectedToken: validToken,
      );
      expect(openCmd, isNotNull);
      expect(openCmd!.action, 'open');
      expect(openCmd.tab, 'connections');
    });

    test('Deduplicates rapid identical widget URIs within window', () async {
      final prevConnect = VpnActionHandler.vpnConnect;
      final prevDisconnect = VpnActionHandler.vpnDisconnect;
      addTearDown(() {
        VpnActionHandler.vpnConnect = prevConnect;
        VpnActionHandler.vpnDisconnect = prevDisconnect;
        HomeWidgetService.resetForTesting();
      });

      HomeWidgetService.resetForTesting();
      HomeWidgetService.debugActionToken = validToken;

      int connectCalls = 0;
      int disconnectCalls = 0;
      VpnActionHandler.vpnConnect = (from, background) => connectCalls++;
      VpnActionHandler.vpnDisconnect = (from, background) => disconnectCalls++;

      final connectUri = Uri.parse(
        'wmimo://widget?action=connect&background=true&token=$validToken',
      );
      expect(await HomeWidgetService.handleWidgetUri(connectUri), isTrue);
      expect(await HomeWidgetService.handleWidgetUri(connectUri), isTrue);
      expect(connectCalls, 1);

      final disconnectUri = Uri.parse(
        'wmimo://widget?action=disconnect&background=true&token=$validToken',
      );
      expect(await HomeWidgetService.handleWidgetUri(disconnectUri), isTrue);
      expect(disconnectCalls, 1);

      final forgedUri = Uri.parse(
        'wmimo://widget?action=connect&background=true&token=bad',
      );
      expect(await HomeWidgetService.handleWidgetUri(forgedUri), isFalse);
      expect(connectCalls, 1);
    });

    test('Queues open tab navigation until HomeScreen registers callback', () async {
      addTearDown(() {
        HomeWidgetService.resetForTesting();
      });

      HomeWidgetService.resetForTesting();
      HomeWidgetService.debugActionToken = validToken;

      final openUri = Uri.parse(
        'wmimo://widget?action=open&tab=connections&token=$validToken',
      );
      expect(await HomeWidgetService.handleWidgetUri(openUri), isTrue);

      int? navigatedTab;
      HomeWidgetService.onNavigateToTab = (index) {
        navigatedTab = index;
      };
      expect(navigatedTab, 3);

      final proxiesUri = Uri.parse(
        'wmimo://widget?action=open&tab=proxies&token=$validToken',
      );
      expect(await HomeWidgetService.handleWidgetUri(proxiesUri), isTrue);
      expect(navigatedTab, 1);
    });

    test('Native vpnStopped clears CoreWatchdog intent even when already disconnected', () async {
      addTearDown(() {
        CoreWatchdog.setUserConnected(false);
        FlutterVpnService.debugResetStateForTest();
      });

      FlutterVpnService.debugResetStateForTest(FlutterVpnServiceState.disconnected);
      CoreWatchdog.setUserConnected(true);
      expect(CoreWatchdog.getUserWantsConnected(), isTrue);

      await HomeWidgetService.applyNativeStateDelta({'vpnStopped': true});
      expect(CoreWatchdog.getUserWantsConnected(), isFalse);
    });

    test('FlutterVpnService.currentState queries and syncs native VPN status', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      const channel = MethodChannel('com.wmimo.app/native_helper');
      String mockedStatus = 'connected';

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getVpnStatus') {
          return mockedStatus;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
        FlutterVpnService.debugResetStateForTest();
      });

      FlutterVpnService.debugResetStateForTest(FlutterVpnServiceState.disconnected);
      FlutterVpnService.debugForceNativeStatusQuery = true;

      expect(
        await FlutterVpnService.currentState,
        FlutterVpnServiceState.connected,
      );

      mockedStatus = 'disconnected';
      expect(
        await FlutterVpnService.currentState,
        FlutterVpnServiceState.disconnected,
      );
    });
  });

  group('Platform Native Widget Files Verification Tests', () {
    test('Android AppWidget providers, layouts, and metadata exist and are registered', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('.WmimoStatusWidgetProvider'));
      expect(manifest, contains('.WmimoTrafficWidgetProvider'));
      expect(manifest, contains('.WmimoQuickSwitchWidgetProvider'));

      expect(File('android/app/src/main/res/layout/widget_status.xml').existsSync(), isTrue);
      expect(File('android/app/src/main/res/layout/widget_traffic.xml').existsSync(), isTrue);
      expect(File('android/app/src/main/res/layout/widget_quick_switch.xml').existsSync(), isTrue);

      expect(File('android/app/src/main/res/xml/widget_status_info.xml').existsSync(), isTrue);
      expect(File('android/app/src/main/res/xml/widget_traffic_info.xml').existsSync(), isTrue);
      expect(File('android/app/src/main/res/xml/widget_quick_switch_info.xml').existsSync(), isTrue);

      final widgetUpdaterKt =
          File('android/app/src/main/kotlin/com/wmimo/app/WmimoWidgetUpdater.kt').readAsStringSync();
      expect(widgetUpdaterKt, isNot(contains('buildOpenAppPendingIntent')));
      expect(widgetUpdaterKt, contains('isEffectiveConnected(): Boolean = WmimoVpnService.isServiceRunning'));
      expect(widgetUpdaterKt, contains('/configs'));
      expect(widgetUpdaterKt, contains('/proxies/'));
      expect(
        File('android/app/src/main/kotlin/com/wmimo/app/WmimoWidgetProviders.kt').existsSync(),
        isTrue,
      );
      for (final layoutPath in [
        'android/app/src/main/res/layout/widget_status.xml',
        'android/app/src/main/res/layout/widget_traffic.xml',
        'android/app/src/main/res/layout/widget_quick_switch.xml',
      ]) {
        expect(
          File(layoutPath).readAsStringSync(),
          contains('android:clickable="true"'),
          reason: '$layoutPath should mark interactive views clickable',
        );
      }
    });

    test('iOS WidgetKit bundle registers Status, Traffic, QuickSwitch, and Control widgets', () {
      final bundleSwift = File('ios/wmimoWidget/wmimoWidgetBundle.swift').readAsStringSync();
      expect(bundleSwift, contains('wmimoWidgetControl()'));
      expect(bundleSwift, contains('wmimoWidget()'));
      expect(bundleSwift, contains('WmimoTrafficWidget()'));
      expect(bundleSwift, contains('WmimoQuickSwitchWidget()'));

      final widgetSwift = File('ios/wmimoWidget/wmimoWidget.swift').readAsStringSync();
      expect(widgetSwift, contains('com.wmimo.app.wmimoWidget'));
      expect(widgetSwift, contains('com.wmimo.app.wmimoWidget.traffic'));
      expect(widgetSwift, contains('com.wmimo.app.wmimoWidget.quickSwitch'));
      expect(widgetSwift, isNot(contains('.widgetURL(')));
      expect(widgetSwift, contains('.contentMarginsDisabled()'));
      expect(widgetSwift, contains('snap.connected = liveConnected'));
      expect(
        widgetSwift,
        isNot(contains('if status == .connected || status == .connecting || status == .reasserting')),
      );

      final intentsSwift = File('ios/wmimoWidget/AppIntent.swift').readAsStringSync();
      expect(intentsSwift, contains('ToggleVpnWidgetIntent'));
      expect(intentsSwift, contains('RefreshWmimoWidgetIntent'));
      expect(intentsSwift, contains('SetOutboundModeIntent'));
      expect(intentsSwift, contains('SwitchProxyNodeIntent'));
      expect(intentsSwift, contains('static var openAppWhenRun: Bool { false }'));
      expect(intentsSwift, contains('fetchSingleTrafficSample'));

      final controlSwift = File('ios/wmimoWidget/wmimoWidgetControl.swift').readAsStringSync();
      expect(controlSwift, contains(AppUtils.getControlKind()));

      final tileServiceKt =
          File('android/app/src/main/kotlin/com/wmimo/app/TileService.kt').readAsStringSync();
      expect(tileServiceKt, contains('requestTileUpdate'));
      expect(tileServiceKt, contains('currentNodeDisplay'));
      expect(tileServiceKt, contains('isLocked'));
      expect(tileServiceKt, contains('unlockAndRun'));
      expect(tileServiceKt, contains('canStartSilently'));
      expect(tileServiceKt, contains('startSilent'));
      expect(tileServiceKt, contains('tile_connecting'));

      final vpnServiceKt =
          File('android/app/src/main/kotlin/com/wmimo/app/WmimoVpnService.kt').readAsStringSync();
      expect(vpnServiceKt, contains('ACTION_START_SILENT'));
      expect(vpnServiceKt, contains('ACTION_STARTING'));
      expect(vpnServiceKt, contains('startSilentVpn'));
      expect(vpnServiceKt, contains('resolveCoreExecutable'));
      expect(vpnServiceKt, contains('fromFlutter'));
      expect(vpnServiceKt, contains('startForegroundCompat'));

      final mainActivityKt =
          File('android/app/src/main/kotlin/com/wmimo/app/MainActivity.kt').readAsStringSync();
      expect(mainActivityKt, contains('getVpnStatus'));
      expect(mainActivityKt, contains('saveNativeStartConfig'));
      expect(mainActivityKt, contains('isFinishing && !isChangingConfigurations'));
      expect(mainActivityKt, contains('WmimoWidgetUpdater.refreshAllWidgets(this)'));
      expect(
        RegExp(r'"saveNativeStartConfig"[\s\S]*?WmimoWidgetUpdater\.refreshAllWidgets\(this\)')
            .hasMatch(mainActivityKt),
        isTrue,
      );
      expect(
        RegExp(r'VPN_REQUEST_CODE[\s\S]*?WmimoWidgetUpdater\.refreshAllWidgets\(this\)')
            .hasMatch(mainActivityKt),
        isTrue,
      );

      final androidLocaleDirs = [
        'values',
        'values-zh-rCN',
        'values-zh-rTW',
        'values-ja',
        'values-ko',
        'values-ru',
        'values-es',
        'values-ar',
        'values-fa',
      ];
      for (final dir in androidLocaleDirs) {
        final content = File('android/app/src/main/res/$dir/strings.xml').readAsStringSync();
        expect(content, contains('tile_connecting'), reason: '$dir missing tile_connecting');
      }

      expect(controlSwift, contains('requiresAuthentication'));
      expect(controlSwift, contains('reloadControls'));
      expect(intentsSwift, contains('requiresAuthentication'));
      expect(intentsSwift, contains('reloadControls'));

      final handlerSwift = File('ios/wmimoWidget/VpnServiceHandler.swift').readAsStringSync();
      expect(handlerSwift, contains('providerConfig["mixedPort"]'));
      expect(handlerSwift, contains(r'"mixedPort": "\(mixedPort)" as NSString'));

      final appDelegateSwift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(appDelegateSwift, contains('reloadAllControls'));
      expect(appDelegateSwift, isNot(contains('if let existing = self.vpnManager')));
    });
  });
}
