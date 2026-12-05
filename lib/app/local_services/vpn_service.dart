// ignore_for_file: empty_catches

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:wmimo/app/clash/clash_config.dart';
import 'package:wmimo/app/clash/clash_http_api.dart';
import 'package:wmimo/app/modules/clash_setting_manager.dart';
import 'package:wmimo/app/modules/core_watchdog.dart';
import 'package:wmimo/app/modules/profile_manager.dart';
import 'package:wmimo/app/modules/profile_patch_manager.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/runtime/return_result.dart';
import 'package:wmimo/app/utils/app_args.dart';
import 'package:wmimo/app/utils/app_utils.dart';
import 'package:wmimo/app/utils/desktop_autostart_manager.dart';
import 'package:wmimo/app/utils/did.dart';
import 'package:wmimo/app/utils/error_reporter_utils.dart';
import 'package:wmimo/app/utils/file_utils.dart';
import 'package:wmimo/app/utils/install_referrer_utils.dart';
import 'package:wmimo/app/utils/log.dart';
import 'package:wmimo/app/utils/network_utils.dart';
import 'package:wmimo/app/utils/path_utils.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/app/utils/proxy_node_loader.dart';
import 'package:wmimo/app/utils/vpn_action_handler.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:libclash_vpn_service/proxy_manager.dart';
import 'package:libclash_vpn_service/state.dart';
import 'package:libclash_vpn_service/vpn_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as path;
import 'package:wmimo/i18n/strings.g.dart';

class VPNServiceSetServerOptions {
  String disabledServerError = "";
  String invalidServerError = "";
  String expiredServerError = "";
  Set<String> allOutboundsTags = {};
}

class VPNService {
  static const localhost = "127.0.0.1";
  static bool _runAsAdmin = false;
  static bool _isOperating = false;
  static bool _cancelRequested = false;
  static bool get isOperating => _isOperating;
  static final bool _systemExtension = true;
  static String _packageAppName = "";
  static List<String> _abis = [];
  static final List<
    void Function(FlutterVpnServiceState state, Map<String, String> params)
  >
  onEventStateChanged = [];

  static void notifyStateChanged(
    FlutterVpnServiceState state, [
    Map<String, String> params = const {},
  ]) {
    VpnActionHandler.updateUiStatus(
      state: state,
      clearDesiredConnected: state == FlutterVpnServiceState.connected ||
          state == FlutterVpnServiceState.disconnected,
      isOperating: _isOperating,
    );
    for (var callback in List.of(onEventStateChanged)) {
      callback(state, params);
    }
  }

  static Future<void> initABI() async {
    if (Platform.isAndroid) {
      String abisAll = await FlutterVpnService.getABIs();
      _abis = abisAll.replaceAll("[", "").replaceAll("]", "").split(",");
    } else {
      String ver = Platform.version.toLowerCase();
      if (ver.contains("arm64") || ver.contains("aarch64")) {
        _abis = ["arm64", "aarch64"];
      } else if (ver.contains("x64") || ver.contains("x86_64")) {
        _abis = ["x86_64", "x64"];
      } else if (ver.contains("arm")) {
        _abis = ["arm", "armeabi-v7a"];
      } else if (ver.contains("ia32") || ver.contains("x86")) {
        _abis = ["x86"];
      } else {
        _abis = ["x86_64", "x64"];
      }
    }
  }

  static Future<void> init() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    _packageAppName = packageInfo.appName;
    if (Platform.isWindows) {
      _runAsAdmin = await FlutterVpnService.isRunAsAdmin();
      FlutterVpnService.firewallAddApp(
        Platform.resolvedExecutable,
        PathUtils.getExeName(),
      );
      FlutterVpnService.firewallAddApp(
        PathUtils.serviceExePath(),
        PathUtils.serviceExeName(),
      );
    }

    String appPath = Platform.resolvedExecutable;
    if (Platform.isLinux &&
        Platform.environment['APPIMAGE'] != null &&
        Platform.environment['APPIMAGE']!.isNotEmpty) {
      appPath = Platform.environment['APPIMAGE']!;
    }

    launchAtStartup.setup(
      appName: packageInfo.appName,
      appPath: appPath,
      args: [AppArgs.launchStartup],
    );
    if (Platform.isMacOS || Platform.isLinux) {
      await DesktopAutoStartManager.syncIfEnabled(
        legacyAppName: _packageAppName,
      );
    }

    FlutterVpnService.onStateChanged((
      FlutterVpnServiceState state,
      Map<String, String> params,
    ) async {
      notifyStateChanged(state, params);

      if (getSupportSystemProxy()) {
        if (state == FlutterVpnServiceState.disconnected) {
          bool enable = await getSystemProxyEnable();
          if (enable &&
              await getState() == FlutterVpnServiceState.disconnected) {
            await FlutterVpnService.cleanSystemProxy();
          }
        }
      }
    });

    final profile = ProfileManager.getCurrent();
    if (profile != null) {
      final prepareResult = await ProfileManager.prepare(profile);
      if (prepareResult == null) {
        await _prepareConfig(profile);
      }
    }

    if (Platform.isWindows) {
      final isRunning = await getStarted();
      if (isRunning) {
        Log.i("VPNService: Orphaned running core detected on startup, stopping...");
        await stop();
      }
    }

    if (PlatformUtils.isPC()) {
      final isRunning = await getStarted();
      if (!isRunning) {
        final enabled = await getSystemProxyEnable();
        if (enabled) {
          Log.i("Proxy Guard: Lingering system proxy detected on startup, cleaning...");
          await FlutterVpnService.cleanSystemProxy();
        }
      }
    }

    CoreWatchdog.init();
  }

  static Future<void> uninit() async {
    CoreWatchdog.destroy();
    if (PlatformUtils.isPC()) {
      await stop();
    }
  }

  static List<String> getABIs() {
    return _abis;
  }

  static ReturnResultError? convertErr(VpnServiceResultError? err) {
    if (err == null) {
      return null;
    }
    return ReturnResultError(err.message);
  }

  static String durationToString(Duration? duration) {
    if (duration == null) {
      return "";
    }
    var microseconds = duration.inMicroseconds;
    var sign = "";
    var negative = microseconds < 0;

    var hours = microseconds ~/ Duration.microsecondsPerHour;
    microseconds = microseconds.remainder(Duration.microsecondsPerHour);

    // Correcting for being negative after first division, instead of before,
    // to avoid negating min-int, -(2^31-1), of a native int64.
    if (negative) {
      hours = 0 - hours; // Not using `-hours` to avoid creating -0.0 on web.
      microseconds = 0 - microseconds;
      sign = "-";
    }

    var minutes = microseconds ~/ Duration.microsecondsPerMinute;
    microseconds = microseconds.remainder(Duration.microsecondsPerMinute);

    var minutesPadding = minutes < 10 ? "0" : "";

    var seconds = microseconds ~/ Duration.microsecondsPerSecond;
    microseconds = microseconds.remainder(Duration.microsecondsPerSecond);

    var secondsPadding = seconds < 10 ? "0" : "";

    return "$sign$hours:"
        "$minutesPadding$minutes:"
        "$secondsPadding$seconds";
  }

  static Future<bool> _prepareConfig(ProfileSetting profile) async {
    final corePath = path.join(await PathUtils.profilesDir(), profile.id);
    await ProxyNodeLoader.ensureProfileHasProxyGroups(corePath);
    final patch = ProfilePatchManager.getProfilePatch(profile.patch);
    final setting = ClashSettingManager.getConfig();
    final appSetting = SettingManager.getConfig();
    final controlPort = ClashSettingManager.getControlPort();

    bool overwriteFinal =
        patch.id.isEmpty ||
        patch.id == kProfilePatchBuildinOverwrite ||
        patch.appendPatchBuildin == kProfilePatchBuildinOverwrite;
    List<String>? appendRules = Platform.isIOS && profile.appendApplePushRules
        ? ProfilePatchManager.appendRulesApplePush()
        : null;
    await ClashSettingManager.saveCorePatchFinal(
      profile.id,
      overwriteFinal,
      profile.overwriteRules
          ? (profile.overwriteProxyGroups
                ? profile.rulesForProxyGroups
                : profile.rules)
          : null,
      profile.overwriteProxyGroups ? profile.proxyGroups : null,
      appendRules,
    );

    var excludePorts = [controlPort];
    excludePorts.add(ClashSettingManager.getMixedPort());

    String name = AppUtils.getName();
    String vpnName = name;
    String configFilePath = await PathUtils.serviceConfigFilePath();
    String installReferrer = await InstallReferrerUtils.getString();

    VpnServiceConfig config = VpnServiceConfig();
    config.control_port = controlPort;
    config.mixed_port = ClashSettingManager.getMixedPort();
    config.mode = setting.Mode ?? "rule";
    config.tun_mode = setting.Tun?.Enable == true;
    config.tun_stack = setting.Tun?.Stack ?? "mixed";
    config.tun_mtu = (setting.Tun?.MTU ?? 1500).clamp(1280, 9000);
    config.keep_vpn_on_task_removed =
        SettingManager.getConfig().keepVpnOnTaskRemoved;
    config.notification_content = t.meta.notifVpnConnected;
    config.notification_disconnect = t.meta.notifDisconnect;
    config.base_dir = await PathUtils.profileDir();
    config.work_dir = await PathUtils.profileDir();
    config.cache_dir = await PathUtils.cacheDir();
    if (patch.type == ProfilePatchFileType.yaml) {
      config.core_path = corePath;
      config.core_path_patch = await ProfilePatchManager.getProfilePatchPath(
        profile.patch,
      );
    } else {
      config.core_path = await ProfilePatchManager.getProfilePatchScriptPath(
        corePath,
        profile.patch,
      );
    }

    config.core_path_patch_final = await PathUtils.serviceCorePatchFinalPath();
    config.log_path = await PathUtils.serviceLogFilePath();
    config.err_path = await PathUtils.serviceStdErrorFilePath();
    config.id = await Did.getDid();
    config.version = AppUtils.getBuildinVersion();
    config.name = name;
    config.secret = ClashSettingManager.getConfig().Secret!;
    config.install_refer = installReferrer;
    config.prepare =
        (overwriteFinal &&
            setting.Tun?.OverWrite == true &&
            setting.Tun?.Enable == true) ||
        !overwriteFinal;
    config.wake_lock = appSetting.wakeLock;
    config.auto_connect_at_boot = appSetting.autoConnectAtBoot;
    config.include_all_networks =
        setting.Extension?.Tun.includeAllNetworks ?? false;
    config.exclude_local_networks =
        setting.Extension?.Tun.excludeLocalNetworks ?? false;
    config.exclude_cellular_services =
        setting.Extension?.Tun.excludeCellularServices ?? false;
    config.exclude_apns = setting.Extension?.Tun.excludeApns ?? false;
    config.exclude_device_communication =
        setting.Extension?.Tun.excludeDeviceCommunication ?? false;
    config.enforce_routes = setting.Extension?.Tun.enforceRoutes ?? false;
    config.auto_route_use_sub_ranges_by_default =
        setting.Extension?.Tun.autoRouteUseSubRangesByDefault ?? false;
    final perApp = setting.Extension?.Tun.perApp;
    config.per_app_enable = perApp?.Enable ?? false;
    config.per_app_whitelist = perApp?.WhiteList ?? false;
    config.per_app_packages = perApp?.PackageIds ?? [];
    var bundleIdentifier = AppUtils.getBundleId(_systemExtension);
    var uiServerAddress = name;
    var uiLocalizedDescription = vpnName;
    if (Platform.isMacOS) {
      if (_systemExtension) {
        uiServerAddress = "$uiServerAddress (system)";
        uiLocalizedDescription = "$uiLocalizedDescription (system)";
      }
    }
    FlutterVpnService.prepareConfig(
      config: config,
      tunnelServicePath: PathUtils.serviceExePath(),
      configFilePath: configFilePath,
      systemExtension: _systemExtension,
      bundleIdentifier: bundleIdentifier,
      controlKind: AppUtils.getControlKind(),
      uiServerAddress: uiServerAddress,
      uiLocalizedDescription: uiLocalizedDescription,
      excludePorts: excludePorts,
    );
    File confFile = File(configFilePath);
    bool reinstall = false;
    if (Platform.isIOS || Platform.isMacOS) {
      bool exists = await confFile.exists();
      if (exists) {
        try {
          String content = await confFile.readAsString();
          if (content.isNotEmpty) {
            var configJson = jsonDecode(content);
            VpnServiceConfig configOld = VpnServiceConfig();
            configOld.fromJson(configJson);
            if (config.install_refer != configOld.install_refer) {
              reinstall = true;
            }
          }
        } catch (err) {
          Log.w("VPNService.prepareConfig exception ${err.toString()}");
        }
      }
    }

    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    String content = encoder.convert(config);
    try {
      await confFile.writeAsString(content, flush: true);
    } catch (err) {
      ErrorReporterUtils.tryReportNoSpace(err.toString());
    }

    if (Platform.isMacOS) {
      ProxyManager().setExcludeDevices({vpnName});
    }

    if (Platform.isAndroid) {
      try {
        await FlutterVpnService.syncAndroidNativeStartConfig();
      } catch (e) {
        Log.w("VPNService.syncAndroidNativeStartConfig err: $e");
      }
    }

    return reinstall;
  }

  static Future<void> prepareCurrentProfileConfig() async {
    if (!Platform.isAndroid) return;
    try {
      final profile = ProfileManager.getCurrent();
      if (profile == null) return;
      final prepareResult = await ProfileManager.prepare(profile);
      if (prepareResult == null) {
        await _prepareConfig(profile);
      }
    } catch (e) {
      Log.w("VPNService.prepareCurrentProfileConfig err: $e");
    }
  }

  static Future<ReturnResultError?> install() async {
    VpnServiceResultError? err = await FlutterVpnService.installService();
    if (err != null) {
      Log.w("VPNService.install err ${err.message.toString()}");
    }
    return convertErr(err);
  }

  static Future<ReturnResultError?> uninstall() async {
    VpnServiceResultError? err = await FlutterVpnService.uninstallService();
    if (err != null) {
      Log.w("VPNService.uninstall err ${err.message.toString()}");
    }
    return convertErr(err);
  }

  static Future<ReturnResultError?> restart(Duration timeout) async {
    if (_isOperating) {
      return null;
    }
    _isOperating = true;
    VpnActionHandler.updateUiStatus(isOperating: true);
    try {
      final profile = ProfileManager.getCurrent();
      if (profile == null) {
        return ReturnResultError("current profile is empty");
      }
      final prepareResult = await ProfileManager.prepare(profile);
      if (prepareResult != null) {
        return prepareResult;
      }
      var started = await getStarted();
      if (!started) {
        _isOperating = false;
        return await start(timeout);
      }
      try {
        bool reinstall = await _prepareConfig(profile);
        if (reinstall) {
          await uninstall();
        }
      } catch (err) {
        return ReturnResultError(err.toString());
      }
      var setting = SettingManager.getConfig();
      if (Platform.isWindows) {
        final controlPort = ClashSettingManager.getControlPort();
        final mixedPort = ClashSettingManager.getMixedPort();
        var ports = [controlPort, mixedPort];

        FlutterVpnService.firewallAddPorts(ports, PathUtils.serviceExeName());
      }
      if (Platform.isIOS || Platform.isMacOS) {
        await FlutterVpnService.setAlwaysOn(false);
      }
      final enable = await getSystemProxyEnable();
      VpnServiceWaitResult result = await FlutterVpnService.restart(timeout);
      if (result.type == VpnServiceWaitType.timeout) {
        await stop();
        final msg = result.err?.message.isNotEmpty == true
            ? result.err!.message
            : t.meta.connectTimeout;
        return ReturnResultError(msg);
      }
      if (result.type != VpnServiceWaitType.done) {
        Log.w(
          "VPNService.restart err ${result.type}:${result.err?.message ?? 'unknown'}",
        );

        await stop();
        return convertErr(result.err) ??
            ReturnResultError(t.meta.connectTimeout);
      }
      String errorPath = await PathUtils.serviceStdErrorFilePath();
      String? content = await FileUtils.readAndDelete(errorPath);
      if (content != null && content.isNotEmpty) {
        await stop();
        return ReturnResultError(content);
      }
      if (Platform.isIOS || Platform.isMacOS) {
        if (setting.alwayOn) {
          await FlutterVpnService.setAlwaysOn(setting.alwayOn);
        }
      }

      if (enable) {
        await setSystemProxy(true);
      }
      return null;
    } finally {
      _isOperating = false;
      final currentState = await getState();
      notifyStateChanged(currentState);
    }
  }

  static Future<ReturnResultError?> start(Duration timeout) async {
    if (_isOperating) {
      return null;
    }
    _isOperating = true;
    _cancelRequested = false;
    VpnActionHandler.updateUiStatus(
      state: FlutterVpnServiceState.connecting,
      isOperating: true,
    );
    try {
      final profile = ProfileManager.getCurrent();
      if (profile == null) {
        return ReturnResultError("current profile is empty");
      }
      final prepareResult = await ProfileManager.prepare(profile);
      if (prepareResult != null) {
        return prepareResult;
      }
      if (_cancelRequested) {
        await FlutterVpnService.stop();
        return null;
      }
      try {
        bool reinstall = await _prepareConfig(profile);
        if (reinstall) {
          await uninstall();
        }
      } catch (err) {
        return ReturnResultError(err.toString());
      }
      if (_cancelRequested) {
        await FlutterVpnService.stop();
        return null;
      }
      var setting = SettingManager.getConfig();
      if (Platform.isWindows) {
        final controlPort = ClashSettingManager.getControlPort();
        final mixedPort = ClashSettingManager.getMixedPort();
        var ports = [controlPort, mixedPort];

        unawaited(
          FlutterVpnService.firewallAddPorts(ports, PathUtils.serviceExeName()),
        );
      }
      VpnServiceWaitResult result = await FlutterVpnService.start(timeout);
      if (_cancelRequested) {
        await FlutterVpnService.stop();
        await setSystemProxy(false);
        return null;
      }
      if (result.type == VpnServiceWaitType.timeout) {
        await stop();
        final msg = result.err?.message.isNotEmpty == true
            ? result.err!.message
            : t.meta.connectTimeout;
        return ReturnResultError(msg);
      }

      if (result.err != null) {
        if (result.err!.code == 499) {
          return null; // user cancelled
        }
        Log.w("VPNService.start err ${result.err!.message.toString()}");
        await stop();
        return convertErr(result.err);
      }
      String errorPath = await PathUtils.serviceStdErrorFilePath();
      String? content = await FileUtils.readAndDelete(errorPath);
      if (content != null && content.isNotEmpty) {
        await stop();
        return ReturnResultError(content);
      }
      if (Platform.isIOS || Platform.isMacOS) {
        if (setting.alwayOn) {
          await FlutterVpnService.setAlwaysOn(setting.alwayOn);
        }
      }

      if (SettingManager.getConfig().autoSetSystemProxy) {
        if (!_cancelRequested) {
          await setSystemProxy(true);
        }
      }

      final savedMode = ClashSettingManager.getConfigsMode();
      try {
        await ClashHttpApi.setConfigsMode(savedMode.name);
      } catch (e) {
        Log.w("VPNService: setConfigsMode(${savedMode.name}) failed: $e");
      }

      CoreWatchdog.setUserConnected(true);
      return null;
    } finally {
      _isOperating = false;
      final currentState = await getState();
      notifyStateChanged(currentState);
    }
  }

  static Future<void> stop() async {
    _cancelRequested = true;
    CoreWatchdog.setUserConnected(false);
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        await FlutterVpnService.setAlwaysOn(false);
      }
      await setSystemProxy(false);
      await FlutterVpnService.stop();

      if (Platform.isWindows) {
        await uninstall();
      }
    } finally {
      if (!_isOperating) {
        _isOperating = false;
      }
      final currentState = await getState();
      notifyStateChanged(currentState);
    }
  }

  static Future<void> updateAndroidNotificationInfo({
    String? nodeName,
    String? mode,
    String? profileName,
  }) async {}

  static String getLocalizedModeName(ClashConfigsMode mode) {
    switch (mode) {
      case ClashConfigsMode.global:
        return t.main.tray.modeGlobal;
      case ClashConfigsMode.direct:
        return t.main.tray.modeDirect;
      case ClashConfigsMode.rule:
        return t.main.tray.modeRule;
    }
  }

  static bool getSupportSystemProxy() {
    return PlatformUtils.isPC();
  }

  static Future<void> setSystemProxy(bool enable) async {
    if (getSupportSystemProxy()) {
      try {
        final options = await getSystemProxyOptions();
        if (options.port == 0) {
          return;
        }
        if (enable) {
          await FlutterVpnService.setSystemProxy(await getSystemProxyOptions());
        } else {
          if (await getSystemProxyEnable()) {
            await FlutterVpnService.cleanSystemProxy();
          }
        }
      } catch (err) {
        Log.w("VPNService setSystemProxy exception:${err.toString()}");
      }
    }
  }

  static Future<bool> resetAndCleanSystemProxy() async {
    if (!getSupportSystemProxy()) {
      return false;
    }
    try {
      await FlutterVpnService.cleanSystemProxy();
      if (Platform.isWindows) {
        try {
          await Process.run('ipconfig', ['/flushdns']);
        } catch (_) {}
      }
      final cfg = SettingManager.getConfig();
      cfg.autoSetSystemProxy = false;
      await SettingManager.save();
      Log.i("VPNService: System proxy reset and cleaned successfully");
      return true;
    } catch (err) {
      Log.w("VPNService resetAndCleanSystemProxy exception: $err");
      return false;
    }
  }

  static Future<bool> getSystemProxyEnable() async {
    if (!getSupportSystemProxy()) {
      return false;
    }
    final hostOptionsLocal = getSystemProxyOptionsLocalhost();
    bool enable = await FlutterVpnService.getSystemProxyEnable(
      hostOptionsLocal,
    );
    if (!enable) {
      final hostOptionsLan = await getSystemProxyOptionsLan();
      if (hostOptionsLan != null) {
        enable |= await FlutterVpnService.getSystemProxyEnable(hostOptionsLan);
      }
    }

    return enable;
  }

  static bool isRunAsAdmin() {
    return _runAsAdmin;
  }

  static Future<FlutterVpnServiceState> getState() async {
    return await FlutterVpnService.currentState;
  }

  static Future<bool> getStarted() async {
    FlutterVpnServiceState newState = await FlutterVpnService.currentState;
    if (newState == FlutterVpnServiceState.connected) {
      return true;
    }

    return false;
  }

  static Future<List<int?>> getPortsByPrefer(bool preferForward) async {
    var started = await getStarted();
    if (started) {
      final mixedPort = ClashSettingManager.getMixedPort();
      if (preferForward) {
        return [mixedPort, null];
      }
      return [null, mixedPort];
    }
    return [null];
  }

  static Future<int?> getPort() async {
    final mixedPort = ClashSettingManager.getMixedPort();
    var started = await getStarted();
    return started ? mixedPort : null;
  }

  static Future<ReturnResultError?> reload(Duration timeout, {bool smooth = true}) async {
    if (smooth && await getStarted()) {
      try {
        final profile = ProfileManager.getCurrent();
        if (profile != null) {
          final prepareResult = await ProfileManager.prepare(profile);
          if (prepareResult == null) {
            await _prepareConfig(profile);
            final configPath = await PathUtils.serviceCorePatchFinalPath();
            final reloadErr = await ClashHttpApi.reloadConfigs(
              force: false,
              path: configPath,
            );
            if (reloadErr == null) {
              Log.i("VPNService: Smooth hot-reload succeeded without restarting core");
              return null;
            }
            Log.w("VPNService: Smooth hot-reload failed (${reloadErr.message}), falling back to restart");
          }
        }
      } catch (e) {
        Log.w("VPNService: Smooth hot-reload exception: $e, falling back to restart");
      }
    }
    return restart(timeout);
  }

  /// Applies updated Android per-app proxy configuration live when VPN is running.
  static Future<bool> updateAndroidPerApp() async {
    if (!Platform.isAndroid) return false;
    final perApp = ClashSettingManager.getConfig().Extension?.Tun.perApp;
    final enable = perApp?.Enable ?? false;
    final whitelist = perApp?.WhiteList ?? false;
    final packages = List<String>.from(perApp?.PackageIds ?? const []);
    return FlutterVpnService.updateAndroidPerApp(
      enable: enable,
      whitelist: whitelist,
      packages: packages,
    );
  }

  static String getLaunchAtStartupTaskName() {
    return "${AppUtils.getName()} Autorun";
  }

  static Future<ReturnResultError?> setLaunchAtStartup(bool enable) async {
    if (Platform.isWindows) {
      try {
        if (enable) {
          bool admin = isRunAsAdmin();
          await FlutterVpnService.autoStartCreate(
            getLaunchAtStartupTaskName(),
            Platform.resolvedExecutable,
            processArgs: AppArgs.launchStartup,
            runElevated: admin,
          );
        } else {
          await FlutterVpnService.autoStartDelete(getLaunchAtStartupTaskName());
          await launchAtStartup.disable();
        }
        return null;
      } catch (err) {
        return ReturnResultError(err.toString());
      }
    }
    if (Platform.isMacOS || Platform.isLinux) {
      return await DesktopAutoStartManager.setEnabled(
        enable,
        legacyAppName: _packageAppName,
      );
    }
    return null;
  }

  static Future<bool> getLaunchAtStartup() async {
    if (Platform.isWindows) {
      try {
        if (await FlutterVpnService.autoStartIsActive(
          getLaunchAtStartupTaskName(),
        )) {
          return true;
        }
        return await launchAtStartup.isEnabled();
      } catch (err) {
        return false;
      }
    }
    if (Platform.isMacOS || Platform.isLinux) {
      return await DesktopAutoStartManager.isEnabled(
        legacyAppName: _packageAppName,
      );
    }
    return false;
  }

  static ProxyOption getSystemProxyOptionsLocalhost() {
    return ProxyOption(
      localhost,
      ClashSettingManager.getMixedPort(),
      SettingManager.getConfig().systemProxyBypassDomain,
    );
  }

  static Future<ProxyOption?> getSystemProxyOptionsLan() async {
    if (!PlatformUtils.isPC()) {
      return null;
    }

    var host = localhost;
    List<NetInterfacesInfo> interfaces = await NetworkUtils.getInterfaces();
    if (interfaces.length == 1) {
      host = interfaces[0].address;
    } else {
      for (var face in interfaces) {
        if (Platform.isMacOS && face.name.startsWith("en")) {
          host = face.address;
          break;
        }
      }
    }

    return ProxyOption(
      host,
      ClashSettingManager.getMixedPort(),
      SettingManager.getConfig().systemProxyBypassDomain,
    );
  }

  static Future<ProxyOption> getSystemProxyOptions() async {
    final bypassDomain = SettingManager.getConfig().systemProxyBypassDomain;
    final mixedPort = ClashSettingManager.getMixedPort();
    if (Platform.isMacOS) {
      List<NetInterfacesInfo> interfaces = await NetworkUtils.getInterfaces(
        addressType: InternetAddressType.IPv4,
      );

      for (var face in interfaces) {
        if (face.name.startsWith("en")) {
          return ProxyOption(face.address, mixedPort, bypassDomain);
        }
      }
    }
    return ProxyOption(localhost, mixedPort, bypassDomain);
  }
}
