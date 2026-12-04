// ignore_for_file: empty_catches

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:wmimo/app/clash/clash_config.dart';
import 'package:wmimo/app/clash/clash_http_api.dart';
import 'package:wmimo/app/local_services/vpn_service.dart';
import 'package:wmimo/app/modules/auto_update_manager.dart';
import 'package:wmimo/app/modules/biz.dart';
import 'package:wmimo/app/modules/board_provider_manager.dart';
import 'package:wmimo/app/modules/board_session_persistent_manager.dart';
import 'package:wmimo/app/modules/clash_setting_manager.dart';
import 'package:wmimo/app/modules/profile_manager.dart';
import 'package:wmimo/app/modules/remote_config_manager.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/app_args.dart';
import 'package:wmimo/app/utils/app_hotkey_manager.dart';
import 'package:wmimo/app/utils/app_lifecycle_state_notify.dart';
import 'package:wmimo/app/utils/app_utils.dart';
import 'package:wmimo/app/utils/device_utils.dart';
import 'package:wmimo/app/utils/log.dart';
import 'package:wmimo/app/utils/native_theme_helper.dart';
import 'package:wmimo/app/utils/path_utils.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/app/utils/node_region_helper.dart';
import 'package:wmimo/app/utils/proxy_node_loader.dart';
import 'package:wmimo/app/utils/system_scheme_utils.dart';
import 'package:wmimo/app/utils/windows_version_helper.dart';
import 'package:wmimo/app/utils/window_state_manager.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/home_screen.dart';
import 'package:wmimo/screens/launch_failed_screen.dart';
import 'package:wmimo/screens/theme_data_dark.dart';
import 'package:wmimo/screens/themes.dart';
import 'package:wmimo/app/utils/vpn_action_handler.dart';
import 'package:wmimo/screens/widgets/routes.dart';
import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:libclash_vpn_service/vpn_service.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_single_instance/flutter_single_instance.dart';

List<String> processArgs = [];
StartFailedReason? startFailedReason;
String? startFailedReasonDesc;
bool linuxRotate180Fix = false;

void main(List<String> args) async {
  processArgs = args;
  linuxRotate180Fix =
      Platform.isLinux && Platform.environment["WMIMO_ROTATE_180"] == "1";
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 150;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 30 << 20;
  _initLicenses();
  await LocaleSettings.useDeviceLocale();
  await VPNService.initABI();
  await RemoteConfigManager.init();
  await SettingManager.init();
  NativeThemeHelper.syncTheme(SettingManager.getConfig().ui.theme);
  if (Platform.isAndroid) {
    const platform = MethodChannel('com.wmimo.app/native_helper');
    platform.invokeMethod('setAppLocale', {
      'languageTag': LocaleSettings.currentLocale.languageTag,
    }).catchError((_) => null);
  }
  Log.setLevel(SettingManager.getConfig().logLevel);
  await BoardSessionPersistentManager.init();
  await BoardProviderManager.init();
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await _ensureSingleInstanceOrExit();
  }

  await run(args);
}

void _initLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Wmimo', 'Mihomo Core'],
      '''GNU GENERAL PUBLIC LICENSE
Version 3, 29 June 2007

Copyright (C) 2007 Free Software Foundation, Inc. <https://fsf.org/>
Everyone is permitted to copy and distribute verbatim copies
of this license document, but changing it is not allowed.

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

Rust Workspace Crates: Dual-licensed under MIT OR Apache-2.0.
Core Proxy Engine: Mihomo (MetaCubeX) licensed under GPL-3.0-or-later.
Project repository: https://github.com/aimy1/Wmimo''',
    );
  });
}

Future<void> run(List<String> args) async {
  try {
    do {
      String profileDir = await PathUtils.profileDir();
      if (profileDir.isEmpty) {
        startFailedReason = StartFailedReason.invalidProfile;
        break;
      }
      await Log.init();
      String buildVersion = AppUtils.getBuildinVersion();
      String exePath = Platform.resolvedExecutable;
      Log.w(
        'launch $buildVersion $exePath, $args, ${Directory.current.absolute.path}, $profileDir',
      );
      String cache = await PathUtils.cacheDir();
      if (cache.isEmpty) {
        startFailedReason = StartFailedReason.invalidProfile;
        break;
      }
      await AppUtils.getPackgetVersion();
      if (PlatformUtils.isPC()) {
        String baseExe = path.basename(exePath).toLowerCase();
        if (baseExe != PathUtils.getExeName().toLowerCase() &&
            baseExe != "wmimo.exe" &&
            baseExe != "wmimo") {
          startFailedReason = StartFailedReason.invalidProcess;
          break;
        }
      }
      const inProduction = bool.fromEnvironment("dart.vm.product");
      if (inProduction) {
        if (Platform.isMacOS) {
          if (exePath.startsWith("/Volumes/")) {
            startFailedReason = StartFailedReason.invalidInstallPath;
            startFailedReasonDesc = t.meta.macMoveToApplications;
            break;
          }
        }
      }
      if (Platform.isWindows) {
        var tmp = await getTemporaryDirectory();
        if (exePath.contains("UNC/") ||
            exePath.contains("UNC\\") ||
            path.isWithin(tmp.absolute.path, exePath)) {
          startFailedReason = StartFailedReason.invalidInstallPath;
          break;
        }

        if (VersionHelper.instance.majorVersion != 0 &&
            VersionHelper.instance.majorVersion < 10) {
          startFailedReason = StartFailedReason.systemVersionLow;
          startFailedReasonDesc =
              "Current: ${VersionHelper.instance.majorVersion}\nMinimum required: >= 10.0";
          break;
        }
      }
    } while (false);

    if (PlatformUtils.isPC()) {
      await windowManager.ensureInitialized();
      await WindowStateManager.init();
    }

    await AutoUpdateManager.init();

    bool disableOrientation = await DeviceUtils.disableOrientation();
    if (!disableOrientation) {
      if (SettingManager.getConfig().ui.autoOrientation) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      }
    }
  } catch (err) {
    startFailedReason = StartFailedReason.exception;
    startFailedReasonDesc = err.toString();
    String cmdline = args.toString();
    Log.w("main.run exception: ${err.toString()}, $cmdline");
  }
  try {
    await FastCachedImageConfig.init(subDir: AppUtils.getName());
  } catch (err) {
    Log.w("FastCachedImageConfig.init() exception: ${err.toString()}");
  }
  if (Platform.isAndroid) {
    SystemUiOverlayStyle systemUiOverlayStyle = const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    );
    SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  runApp(TranslationProvider(child: const MyApp()));
}

Future<void> _ensureSingleInstanceOrExit() async {
  const inProduction = bool.fromEnvironment("dart.vm.product");
  if (!inProduction) {
    return;
  }
  FlutterSingleInstance.debugMode = false;
  // Use a stable lock file key. On Linux, process names can vary by launch
  // path (e.g. xdg-open/AppImage), which breaks single-instance detection.
  FlutterSingleInstance.processName = AppUtils.getId();
  FlutterSingleInstance.onFocus = (metadata) {
    var args = metadata["args"] as List<dynamic>?;
    if (args != null && args.isNotEmpty) {
      String schemeArg = args.firstWhere((element) {
        final arg = element.toString().trim();
        return arg.startsWith(SystemSchemeUtils.getWmimoSchemeWith()) ||
            arg.startsWith(SystemSchemeUtils.getClashSchemeWith());
      }, orElse: () => '');
      if (schemeArg.isNotEmpty) {
        Biz.onEventSingletonInstance?.call(schemeArg);
      }
    }
  };

  final singleInstance = FlutterSingleInstance();
  final isFirst = await singleInstance.isFirstInstance(
    maxRetries: Platform.isLinux ? 5 : 1,
    retryInterval: const Duration(milliseconds: 250),
  );

  if (!isFirst) {
    try {
      await singleInstance.focus({"args": processArgs});
    } catch (err) {
      Log.w("single instance focus exception: ${err.toString()}");
    }

    // Never continue launching a second process.
    exit(0);
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp>
    with WidgetsBindingObserver, WindowListener, TrayListener {
  static const kMenuStatus = "status_info";
  static const kMenuConnect = "connect";
  static const kMenuDisconnect = "disconnect";
  static const kMenuRestartCore = "restart_core";
  static const kMenuSystemProxy = "toggle_system_proxy";
  static const kMenuTunMode = "toggle_tun_mode";
  static const kMenuModeRule = "mode_rule";
  static const kMenuModeGlobal = "mode_global";
  static const kMenuModeDirect = "mode_direct";
  static const kMenuUpdateAllProfiles = "update_all_profiles";
  static const kMenuCopyProxyCmd = "copy_proxy_cmd";
  static const kMenuCopyProxyCmdPs = "copy_proxy_cmd_ps";
  static const kMenuCopyProxyCmdCmd = "copy_proxy_cmd_cmd";
  static const kMenuCopyProxyCmdBash = "copy_proxy_cmd_bash";
  static const kMenuResetSystemProxy = "reset_system_proxy";
  static const kMenuDelayTest = "delay_test_all";
  static const kMenuOpenConfigDir = "open_config_dir";
  static const kMenuOpenLogs = "open_logs";
  static const kMenuOpen = "show_window";
  static const kMenuExit = "exit_app";
  bool _launchAtStartup = false;
  bool _windowVisibleForMac = false;
  bool _trayGrey = true;
  Menu? _menu;
  String _trafficOld = "";
  String _speedOld = "";
  final Themes _themes = Themes();
  StreamSubscription<AppLocale>? _localeSubscription;

  void _onTrafficChanged(String traffic, String speed) {
    if (!SettingManager.getConfig().showTrayTraffic) {
      traffic = "";
      speed = "";
    }
    if (_trafficOld != traffic || _speedOld != speed) {
      _trafficOld = traffic;
      _speedOld = speed;
      if (traffic.isEmpty && speed.isEmpty) {
        trayManager.setTitle("");
      }
      if (traffic.isNotEmpty && speed.isNotEmpty) {
        trayManager.setTitle("$traffic $speed");
      } else if (traffic.isNotEmpty) {
        trayManager.setTitle(traffic);
      } else if (speed.isNotEmpty) {
        trayManager.setTitle(speed);
      }
    }
  }

  void _onProfileCurrentChanged(String id) {
    if (PlatformUtils.isPC()) {
      _setTray(_trayGrey, false, false);
    }
  }

  void _onModeChanged() {
    if (PlatformUtils.isPC()) {
      _setTrayMenu(_trayGrey);
    }
  }

  void _onInitHomeFinish() {
    firstShowWindow(false);
  }

  void _onThemeChanged() {
    if (PlatformUtils.isPC()) {
      _setTrayMenu(_trayGrey);
    }
  }

  void _onAnimationsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _themes.addListener(_onThemeChanged);
    SettingManager.onAnimationsChanged.add(_onAnimationsChanged);
    SettingManager.onTvModeChanged.add(_onAnimationsChanged);
    _themes.setTheme(SettingManager.getConfig().ui.theme, false);
    WidgetsBinding.instance.addObserver(this);
    if (PlatformUtils.isPC()) {
      windowManager.addListener(this);
      windowManager.setPreventClose(true);
      trayManager.addListener(this);
      AppHotkeyManager.stateChangeTick.addListener(_onHotkeyStateChanged);
      _setTray(true, false, true);
    }
    if (Platform.isMacOS) {
      if (!Biz.onEventTrafficChanged.contains(_onTrafficChanged)) {
        Biz.onEventTrafficChanged.add(_onTrafficChanged);
      }
    }

    AppLifecycleStateNofity.init();
    _localeSubscription = LocaleSettings.getLocaleStream().listen((event) {
      if (Platform.isAndroid) {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        platform.invokeMethod('setAppLocale', {
          'languageTag': event.languageTag,
        }).catchError((_) => null);
        platform.invokeMethod('updateNotification', {
          'notificationContent': t.meta.notifVpnConnected,
          'notificationDisconnect': t.meta.notifDisconnect,
        }).catchError((_) => null);
      }
    });
    String launchStartupArg = processArgs.firstWhere(
      (element) => element == AppArgs.launchStartup,
      orElse: () => '',
    );
    _launchAtStartup = launchStartupArg.isNotEmpty;

    AppLifecycleStateNofity.stateLaunch(_launchAtStartup);
    _init();
  }

  @override
  void dispose() {
    _localeSubscription?.cancel();
    _localeSubscription = null;
    Biz.onEventTrafficChanged.remove(_onTrafficChanged);
    ProfileManager.onEventCurrentChanged.remove(_onProfileCurrentChanged);
    ClashSettingManager.onEventModeChanged.remove(_onModeChanged);
    Biz.onEventInitHomeFinish.remove(_onInitHomeFinish);
    _themes.removeListener(_onThemeChanged);
    SettingManager.onAnimationsChanged.remove(_onAnimationsChanged);
    SettingManager.onTvModeChanged.remove(_onAnimationsChanged);
    AppLifecycleStateNofity.uninit();
    WidgetsBinding.instance.removeObserver(this);
    if (PlatformUtils.isPC()) {
      AppHotkeyManager.stateChangeTick.removeListener(_onHotkeyStateChanged);
      windowManager.removeListener(this);
      trayManager.removeListener(this);
      trayManager.destroy();
    }

    super.dispose();
  }

  void _onHotkeyStateChanged() {
    if (!mounted) return;
    _setTrayMenu(_trayGrey);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        AppLifecycleStateNofity.stateResumed("resumed");
        break;
      case AppLifecycleState.inactive:
        AppLifecycleStateNofity.stateInactive("inactive");
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.paused:
        AppLifecycleStateNofity.statePaused("paused");
        break;
      case AppLifecycleState.hidden:
        AppLifecycleStateNofity.stateInactive("hidden");
        break;
    }
  }

  @override
  Future<AppExitResponse> didRequestAppExit() async {
    await _quit();
    return AppExitResponse.cancel;
  }

  @override
  void didHaveMemoryPressure() {
    Log.w("memoryPressure");
  }

  @override
  Widget build(BuildContext context) {
    String schemeArg = processArgs.firstWhere((element) {
      final arg = element.trim();
      return arg.startsWith(SystemSchemeUtils.getWmimoSchemeWith()) ||
          arg.startsWith(SystemSchemeUtils.getClashSchemeWith());
    }, orElse: () => '');

    List<NavigatorObserver> observers = [];

    observers.add(AppRouteObserver.instance);

    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: _themes)],
      child: Consumer<Themes>(
        builder: (context, appTheme, _) {
          if (appTheme.theme().isEmpty) {
            appTheme.setTheme(SettingManager.getConfig().ui.theme, false);
          }
          Widget app = Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
            },
            child: MaterialApp(
              //showSemanticsDebugger: false,
              debugShowCheckedModeBanner: false,
              locale: TranslationProvider.of(context).flutterLocale,
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              navigatorObservers: observers,
              home: startFailedReason != null
                  ? LaunchFailedScreen(
                      startFailedReason: startFailedReason!,
                      startFailedReasonDesc: startFailedReasonDesc,
                    )
                  : HomeScreen(launchUrl: schemeArg.trim()),
              builder: (context, widget) {
                final ui = SettingManager.getConfig().ui;
                if (!ui.disableFontScaler && ui.enableAnimations) {
                  return widget!;
                }
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler:
                        ui.disableFontScaler ? TextScaler.noScaling : null,
                    disableAnimations: !ui.enableAnimations ? true : null,
                  ),
                  child: widget!,
                );
              },
              themeMode: appTheme.themeMode(),
              theme: appTheme.themeData(context),
              darkTheme: ThemeDataDark.theme(context),
            ),
          );

          if (linuxRotate180Fix) {
            // Workaround for some Linux devices where Flutter content is upside down.
            app = RotatedBox(quarterTurns: 2, child: app);
          }

          return app;
        },
      ),
    );
  }

  @override
  void onWindowClose() async {
    Log.d("onWindowClose");
    await WindowStateManager.saveImmediate();
    await SettingManager.save();
    await windowManager.hide();
    _windowVisibleForMac = false;
    AppLifecycleStateNofity.statePaused("close");
  }

  @override
  void onWindowMinimize() {
    _windowVisibleForMac = false;
    Log.d("onWindowMinimize");
    AppLifecycleStateNofity.statePaused("minimize");
  }

  @override
  void onWindowRestore() {
    _windowVisibleForMac = true;
    Log.d("onWindowRestore");
    NativeThemeHelper.syncTheme(SettingManager.getConfig().ui.theme);
    AppLifecycleStateNofity.stateResumed("restore");
  }

  @override
  void onWindowFocus() {
    if (Platform.isMacOS) {
      if (!_windowVisibleForMac) {
        Log.d("onWindowFocus");
        _windowVisibleForMac = true;
        AppLifecycleStateNofity.stateResumed("restore");
      }
    }
  }

  @override
  void onWindowDeviceShutdown() {
    Log.d("main.dart onWindowDeviceShutdown");
    SettingManager.saveSync();
    _quit();
  }

  @override
  void onWindowUserSessionDisconnect() {
    Log.d("main.dart onWindowUserSessionDisconnect");
  }

  void firstShowWindow(bool forceShow) {
    if (!PlatformUtils.isPC()) {
      return;
    }
    Future.microtask(() async {
      try {
        final settings = SettingManager.getConfig();
        if (Platform.isMacOS && settings.hideDockIcon) {
          FlutterVpnService.hideDockIcon(true);
        }
        if (settings.ui.hideAfterLaunch && !forceShow) {
          await windowManager.hide();
          return;
        }
        await windowManager.show();
        await windowManager.focus();
        onWindowRestore();
      } catch (e) {
        Log.w("firstShowWindow exception: $e");
      }
    });
  }

  Future<void> _init() async {
    Biz.onEventExit = (() {
      _quit();
    });

    Biz.onEventVPNStateChanged = ((bool connected) {
      if (PlatformUtils.isPC()) {
        _setTray(!connected, false, false);
        if (Platform.isMacOS && !connected) {
          _trafficOld = "";
          _speedOld = "";
          trayManager.setTitle("");
        }
      }
    });
    if (!ProfileManager.onEventCurrentChanged.contains(_onProfileCurrentChanged)) {
      ProfileManager.onEventCurrentChanged.add(_onProfileCurrentChanged);
    }
    if (!ClashSettingManager.onEventModeChanged.contains(_onModeChanged)) {
      ClashSettingManager.onEventModeChanged.add(_onModeChanged);
    }
    if (startFailedReason == null) {
      if (!SettingManager.getConfig().ui.hideAfterLaunch) {
        firstShowWindow(true);
      }
      if (!Biz.onEventInitHomeFinish.contains(_onInitHomeFinish)) {
        Biz.onEventInitHomeFinish.add(_onInitHomeFinish);
      }

      await Biz.init(_launchAtStartup);
    } else {
      firstShowWindow(true);
    }
  }

  Future<void> _uninit() async {
    if (PlatformUtils.isPC()) {
      await windowManager.hide();
    }
    if (startFailedReason == null) {
      await Biz.uninit();
    }
    if (PlatformUtils.isPC()) {
      await trayManager.destroy();
    }
  }

  Future<void> _quit() async {
    SettingManager.saveSync();
    await WindowStateManager.saveImmediate();
    await SettingManager.save();
    await _uninit();
    Future.delayed(const Duration(seconds: 0), () async {
      await Log.uninit();
      await ServicesBinding.instance.exitApplication(AppExitType.required);
    });
  }

  Future<void> _toggleWindowVisibility() async {
    try {
      bool isVisible = await windowManager.isVisible();
      bool isMinimized = await windowManager.isMinimized();
      if (!isVisible || isMinimized) {
        await windowManager.show();
        await windowManager.restore();
        await windowManager.focus();
        onWindowRestore();
      } else {
        bool isFocused = await windowManager.isFocused();
        if (!isFocused) {
          await windowManager.focus();
        } else {
          await windowManager.hide();
          _windowVisibleForMac = false;
          AppLifecycleStateNofity.statePaused("tray_hide");
        }
      }
    } catch (e) {
      Log.w("toggleWindowVisibility error: $e");
      await windowManager.show();
      await windowManager.focus();
    }
  }

  void _setTray(bool grey, bool destroy, bool quitIfFailed) {
    Future.delayed(const Duration(milliseconds: 100), () async {
      if (destroy || Platform.isLinux) {
        try {
          await trayManager.destroy();
        } catch (_) {}
      }

      try {
        if (Platform.isWindows) {
          String iconFile = grey ? 'grey_tray.ico' : 'tray.ico';
          String iconPath = path.join(
            PathUtils.appAssetsDir(),
            "flutter_assets",
            "assets",
            "images",
            iconFile,
          );
          if (!await File(iconPath).exists()) {
            iconPath = path.join("assets", "images", iconFile);
          }
          await trayManager.setIcon(iconPath, isTemplate: false);
        } else {
          await trayManager.setIcon(
            grey ? 'assets/images/grey_tray.png' : 'assets/images/tray.png',
            isTemplate: Platform.isMacOS,
          );
        }
        _trayGrey = grey;
      } catch (err) {
        Log.w("setIcon exception: ${err.toString()}");
      }
      try {
        final curProfile = ProfileManager.getCurrent();
        final profileName = (curProfile != null && curProfile.remark.isNotEmpty)
            ? curProfile.remark
            : (curProfile?.url.isNotEmpty == true ? curProfile!.url : (curProfile?.id ?? ''));
        String tip = AppUtils.getName();
        if (!grey) {
          tip = "$tip - ${t.meta.connected}${profileName.isNotEmpty ? ' ($profileName)' : ''}";
        } else {
          tip = "$tip - ${t.meta.disconnected}";
        }
        if (!Platform.isLinux) {
          await trayManager.setToolTip(tip);
        }
      } catch (e) {
        Log.w("setToolTip exception: $e");
      }
      try {
        await _setTrayMenu(grey);
      } catch (e) {
        Log.w("setTrayMenu exception: $e");
      }
    });
  }

  Future<void> _setTrayMenu(bool grey) async {
    if (!PlatformUtils.isPC()) {
      return;
    }
    final mode = ClashSettingManager.getConfigsMode();
    final isSysProxy = SettingManager.getConfig().autoSetSystemProxy;
    final tunEnable = ClashSettingManager.getConfig().Tun?.Enable ?? false;
    final profiles = ProfileManager.getProfiles();
    final currentProfile = ProfileManager.getCurrent();
    final mixedPort = ClashSettingManager.getMixedPort();

    // Proxy Nodes Submenu
    List<MenuItem> nodeItems = [];
    try {
      List<ClashProxiesNode> allNodes = [];
      if (!grey) {
        final res = await ClashHttpApi.getProxies();
        if (res.data != null && res.data!.isNotEmpty) {
          allNodes = res.data!;
        }
      }
      if (allNodes.isEmpty) {
        allNodes = await ProxyNodeLoader.loadCurrentProfileNodes();
      }

      final groups = allNodes.where((n) => ClashProtocolType.isGroupType(n.type)).toList();
      ClashProxiesNode? selectorGroup;
      for (var g in groups) {
        final upper = g.name.toUpperCase();
        if (upper == "PROXY" || upper == "PROXIES" || g.name == "节点选择" || g.name == "節點選擇") {
          selectorGroup = g;
          break;
        }
      }
      selectorGroup ??= groups.isNotEmpty ? groups.first : null;

      if (selectorGroup != null) {
        final groupName = selectorGroup.name;
        final currentSelected = selectorGroup.now;
        final groupNodeNames = selectorGroup.all;

        final leafNodes = allNodes
            .where((n) => groupNodeNames.contains(n.name) && !ClashProtocolType.isGroupType(n.type))
            .toList();

        final displayNodes = leafNodes.take(30).toList();
        for (var n in displayNodes) {
          final isCurrent = n.name == currentSelected;
          final flag = NodeRegionHelper.getFlag(n.name);
          String label = "$flag ${n.name}";
          if (n.delay != null && n.delay! > 0) {
            label += " (${n.delay}ms)";
          }
          nodeItems.add(
            MenuItem.checkbox(
              key: "node_${groupName}___${n.name}",
              checked: isCurrent,
              label: label,
            ),
          );
        }
        if (leafNodes.length > 30) {
          nodeItems.add(MenuItem.separator());
          nodeItems.add(MenuItem(
            key: kMenuOpen,
            label: "${t.meta.more}... (${leafNodes.length})",
          ));
        }
      }
    } catch (e) {
      Log.w("Error populating tray node items: $e");
    }

    List<MenuItem> items = [
      MenuItem(key: kMenuOpen, label: t.main.tray.menuOpen),
      MenuItem.separator(),
      if (grey) ...[
        MenuItem(key: kMenuConnect, label: t.main.tray.startProxy),
      ],
      if (!grey) ...[
        MenuItem(key: kMenuDisconnect, label: t.main.tray.stopProxy),
        MenuItem(key: kMenuRestartCore, label: t.main.tray.restartCore),
      ],
      MenuItem.separator(),

      // System Proxy & TUN Switch
      MenuItem.checkbox(
        key: kMenuSystemProxy,
        checked: isSysProxy,
        label: t.main.tray.systemProxyItem,
      ),
      MenuItem.checkbox(
        key: kMenuTunMode,
        checked: tunEnable,
        label: t.main.tray.tunModeItem,
      ),
      MenuItem.separator(),

      // Outbound Mode Submenu
      MenuItem.submenu(
        label: t.main.tray.outboundMode,
        submenu: Menu(
          items: [
            MenuItem.checkbox(
              key: kMenuModeRule,
              checked: mode == ClashConfigsMode.rule,
              label: t.main.tray.modeRule,
            ),
            MenuItem.checkbox(
              key: kMenuModeGlobal,
              checked: mode == ClashConfigsMode.global,
              label: t.main.tray.modeGlobal,
            ),
            MenuItem.checkbox(
              key: kMenuModeDirect,
              checked: mode == ClashConfigsMode.direct,
              label: t.main.tray.modeDirect,
            ),
          ],
        ),
      ),

      // Proxy Nodes Submenu
      if (nodeItems.isNotEmpty)
        MenuItem.submenu(
          label: t.main.tray.proxyNodes,
          submenu: Menu(items: nodeItems),
        ),

      // Profiles Submenu
      MenuItem.submenu(
        label: t.main.tray.profilesMenu,
        submenu: Menu(
          items: [
            if (profiles.isNotEmpty) ...[
              for (var p in profiles)
                MenuItem.checkbox(
                  key: "profile_${p.id}",
                  checked: currentProfile?.id == p.id,
                  label: p.remark.isNotEmpty ? p.remark : (p.url.isNotEmpty ? p.url : p.id),
                ),
              MenuItem.separator(),
            ],
            MenuItem(
              key: kMenuUpdateAllProfiles,
              label: t.main.tray.updateAllProfiles,
            ),
          ],
        ),
      ),
      MenuItem.separator(),

      // Copy Proxy Command Submenu
      MenuItem.submenu(
        label: t.main.tray.copyProxyCmd,
        submenu: Menu(
          items: [
            if (Platform.isWindows) ...[
              MenuItem(
                key: kMenuCopyProxyCmd,
                label: "${t.main.tray.copyCmdPowerShell} (127.0.0.1:$mixedPort)",
              ),
              MenuItem(
                key: kMenuCopyProxyCmdCmd,
                label: "${t.main.tray.copyCmdCmd} (127.0.0.1:$mixedPort)",
              ),
            ],
            MenuItem(
              key: kMenuCopyProxyCmdBash,
              label: "${t.main.tray.copyCmdBash} (127.0.0.1:$mixedPort)",
            ),
          ],
        ),
      ),

      MenuItem(
        key: kMenuDelayTest,
        label: t.meta.latencyTest,
      ),
      MenuItem(
        key: kMenuOpenConfigDir,
        label: t.meta.openProfilesDir,
      ),

      // Reset System Proxy / Repair Network
      MenuItem(
        key: kMenuResetSystemProxy,
        label: t.main.tray.resetSystemProxy,
      ),
      MenuItem.separator(),

      MenuItem(key: kMenuExit, label: t.main.tray.menuExit),
    ];

    _menu = Menu(items: items);
    await trayManager.setContextMenu(_menu!);
  }

  @override
  void onTrayIconMouseDown() async {
    await _toggleWindowVisibility();
  }

  @override
  void onTrayIconRightMouseDown() async {
    await _setTrayMenu(_trayGrey);
    if (!Platform.isLinux) {
      // ignore: deprecated_member_use
      await trayManager.popUpContextMenu(bringAppToFront: true);
    }
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    final key = menuItem.key ?? "";
    if (key == kMenuConnect) {
      VpnActionHandler.vpnConnect?.call("menu", false);
    } else if (key == kMenuDisconnect) {
      VpnActionHandler.vpnDisconnect?.call("menu", false);
    } else if (key == kMenuRestartCore) {
      VpnActionHandler.vpnReconnect?.call("menu", false);
    } else if (key == kMenuSystemProxy) {
      final cur = SettingManager.getConfig().autoSetSystemProxy;
      SettingManager.getConfig().autoSetSystemProxy = !cur;
      SettingManager.save();
      if (PlatformUtils.isPC()) {
        if (!_trayGrey) {
          await VPNService.setSystemProxy(!cur);
        }
      }
      await _setTrayMenu(_trayGrey);
    } else if (key == kMenuTunMode) {
      final config = ClashSettingManager.getConfig();
      final currentTun = config.Tun?.Enable ?? false;
      config.Tun?.OverWrite = true;
      config.Tun?.Enable = !currentTun;
      await ClashSettingManager.save();
      if (!_trayGrey) {
        VpnActionHandler.vpnReconnect?.call("tun", false);
      }
      await _setTrayMenu(_trayGrey);
    } else if (key == kMenuModeRule) {
      await ClashSettingManager.setConfigsMode(ClashConfigsMode.rule);
      await _setTrayMenu(_trayGrey);
    } else if (key == kMenuModeGlobal) {
      await ClashSettingManager.setConfigsMode(ClashConfigsMode.global);
      await _setTrayMenu(_trayGrey);
    } else if (key == kMenuModeDirect) {
      await ClashSettingManager.setConfigsMode(ClashConfigsMode.direct);
      await _setTrayMenu(_trayGrey);
    } else if (key.startsWith("profile_")) {
      final profileId = key.substring("profile_".length);
      ProfileManager.setCurrent(profileId);
      if (!_trayGrey) {
        VpnActionHandler.vpnReconnect?.call("profile_change", false);
      }
      await _setTrayMenu(_trayGrey);
    } else if (key == kMenuUpdateAllProfiles) {
      for (var p in ProfileManager.getProfiles()) {
        if (p.isRemote()) {
          ProfileManager.update(p.id);
        }
      }
    } else if (key.startsWith("node_")) {
      final parts = key.substring("node_".length).split("___");
      if (parts.length == 2) {
        final groupName = parts[0];
        final nodeName = parts[1];
        await ClashHttpApi.setProxiesNode(groupName, nodeName);
        if (groupName != "GLOBAL") {
          ClashHttpApi.setProxiesNode("GLOBAL", nodeName).catchError((_) => null);
        }
        Biz.proxySelected(nodeName);
        VPNService.updateAndroidNotificationInfo(nodeName: nodeName);
        await _setTrayMenu(_trayGrey);
      }
    } else if (key == kMenuCopyProxyCmd || key == kMenuCopyProxyCmdPs) {
      final port = ClashSettingManager.getMixedPort();
      final cmd = Platform.isWindows
          ? '\$env:http_proxy="http://127.0.0.1:$port"; \$env:https_proxy="http://127.0.0.1:$port"; \$env:all_proxy="socks5://127.0.0.1:$port"'
          : 'export http_proxy=http://127.0.0.1:$port; export https_proxy=http://127.0.0.1:$port; export all_proxy=socks5://127.0.0.1:$port; export HTTP_PROXY=http://127.0.0.1:$port; export HTTPS_PROXY=http://127.0.0.1:$port; export ALL_PROXY=socks5://127.0.0.1:$port';
      await Clipboard.setData(ClipboardData(text: cmd));
    } else if (key == kMenuCopyProxyCmdCmd) {
      final port = ClashSettingManager.getMixedPort();
      final cmd =
          'set http_proxy=http://127.0.0.1:$port & set https_proxy=http://127.0.0.1:$port & set all_proxy=socks5://127.0.0.1:$port';
      await Clipboard.setData(ClipboardData(text: cmd));
    } else if (key == kMenuCopyProxyCmdBash) {
      final port = ClashSettingManager.getMixedPort();
      final cmd =
          'export http_proxy=http://127.0.0.1:$port; export https_proxy=http://127.0.0.1:$port; export all_proxy=socks5://127.0.0.1:$port; export HTTP_PROXY=http://127.0.0.1:$port; export HTTPS_PROXY=http://127.0.0.1:$port; export ALL_PROXY=socks5://127.0.0.1:$port';
      await Clipboard.setData(ClipboardData(text: cmd));
    } else if (key == kMenuResetSystemProxy) {
      await VPNService.resetAndCleanSystemProxy();
      await _setTrayMenu(_trayGrey);
      if (!Platform.isLinux) {
        await trayManager.setToolTip(
          "${AppUtils.getName()} - ${t.meta.resetSystemProxySuccess}",
        );
      }
    } else if (key == kMenuDelayTest) {
      final setting = SettingManager.getConfig();
      final testUrl = setting.delayTestUrl.isNotEmpty
          ? setting.delayTestUrl
          : "https://cp.cloudflare.com/generate_204";
      final timeout = Duration(milliseconds: setting.delayTestTimeout);
      final nodes = await ProxyNodeLoader.loadCurrentProfileNodes();
      final leafNodes =
          nodes.where((n) => !ClashProtocolType.isGroupType(n.type)).toList();

      int nextIdx = 0;
      const workerCount = 12;
      Future<void> worker() async {
        while (nextIdx < leafNodes.length) {
          final node = leafNodes[nextIdx++];
          try {
            await ClashHttpApi.getDelay(
              node.name,
              url: testUrl,
              timeout: timeout,
            );
          } catch (_) {}
        }
      }

      final workers = List.generate(
        leafNodes.length < workerCount ? leafNodes.length : workerCount,
        (_) => worker(),
      );
      await Future.wait(workers);
    } else if (key == kMenuOpenConfigDir) {
      final dir = await PathUtils.profileDir();
      if (Platform.isWindows) {
        Process.run('explorer.exe', [dir]);
      } else if (Platform.isMacOS) {
        Process.run('open', [dir]);
      } else if (Platform.isLinux) {
        Process.run('xdg-open', [dir]);
      }
    } else if (key == kMenuOpenLogs) {
      final logPath = await PathUtils.serviceLogFilePath();
      final logFile = File(logPath);
      if (await logFile.exists()) {
        if (Platform.isWindows) {
          Process.run('notepad.exe', [logPath]);
        } else if (Platform.isMacOS) {
          Process.run('open', [logPath]);
        } else if (Platform.isLinux) {
          Process.run('xdg-open', [logPath]);
        }
      }
    } else if (key == kMenuOpen) {
      await windowManager.show();
      await windowManager.restore();
      await windowManager.focus();
      onWindowRestore();
    } else if (key == kMenuExit) {
      await _quit();
    }
  }
}
