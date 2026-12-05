import 'dart:async';
import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'state.dart';

enum VpnServiceWaitType {
  done,
  timeout,
  error,
}

class VpnServiceResultError {
  final int code;
  final String message;
  VpnServiceResultError(this.code, this.message);
}

class VpnServiceWaitResult {
  final VpnServiceWaitType type;
  final VpnServiceResultError? err;
  VpnServiceWaitResult({this.type = VpnServiceWaitType.done, this.err});
}

class VpnServiceConfig {
  int control_port = 9090;
  int mixed_port = 7890;
  String mode = "rule";
  String base_dir = "";
  String work_dir = "";
  String cache_dir = "";
  String core_path = "";
  String core_path_patch = "";
  String core_path_patch_final = "";
  String core_path_script = "";
  String log_level = "info";
  String log_path = "";
  String err_path = "";
  String id = "";
  String version = "";
  String name = "";
  String secret = "";
  String install_refer = "";
  bool prepare = false;
  String profile_path = "";
  String config_file_path = "";
  bool tun_mode = false;
  String tun_stack = "mixed";
  int tun_mtu = 1500;
  bool keep_vpn_on_task_removed = true;
  bool wake_lock = false;
  bool auto_connect_at_boot = false;
  bool include_all_networks = false;
  bool exclude_local_networks = false;
  bool exclude_cellular_services = false;
  bool exclude_apns = false;
  bool exclude_device_communication = false;
  bool enforce_routes = false;
  bool auto_route_use_sub_ranges_by_default = false;
  bool per_app_enable = false;
  bool per_app_whitelist = false;
  List<String> per_app_packages = [];
  String notification_content = "";
  String notification_disconnect = "";

  Map<String, dynamic> toJson() => {
        'control_port': control_port,
        'mixed_port': mixed_port,
        'mode': mode,
        'base_dir': base_dir,
        'work_dir': work_dir,
        'cache_dir': cache_dir,
        'core_path': core_path,
        'core_path_patch_final': core_path_patch_final,
        'secret': secret,
        'log_path': log_path,
        'err_path': err_path,
        'tun_mode': tun_mode,
        'tun_stack': tun_stack,
        'tun_mtu': tun_mtu,
        'keep_vpn_on_task_removed': keep_vpn_on_task_removed,
        'per_app_enable': per_app_enable,
        'per_app_whitelist': per_app_whitelist,
        'per_app_packages': per_app_packages,
      };
  void fromJson(Map<String, dynamic> json) {
    if (json['control_port'] != null) control_port = json['control_port'];
    if (json['mixed_port'] != null) mixed_port = json['mixed_port'];
    if (json['mode'] != null) mode = json['mode'];
    if (json['base_dir'] != null) base_dir = json['base_dir'];
    if (json['work_dir'] != null) work_dir = json['work_dir'];
    if (json['cache_dir'] != null) cache_dir = json['cache_dir'];
    if (json['core_path'] != null) core_path = json['core_path'];
    if (json['core_path_patch_final'] != null) core_path_patch_final = json['core_path_patch_final'];
    if (json['secret'] != null) secret = json['secret'];
    if (json['log_path'] != null) log_path = json['log_path'];
    if (json['err_path'] != null) err_path = json['err_path'];
    if (json['tun_mode'] != null) tun_mode = json['tun_mode'];
    if (json['tun_stack'] != null) tun_stack = json['tun_stack'];
    if (json['tun_mtu'] != null) tun_mtu = json['tun_mtu'];
    if (json['keep_vpn_on_task_removed'] != null) {
      keep_vpn_on_task_removed = json['keep_vpn_on_task_removed'];
    }
    if (json['per_app_enable'] != null) per_app_enable = json['per_app_enable'];
    if (json['per_app_whitelist'] != null) per_app_whitelist = json['per_app_whitelist'];
    if (json['per_app_packages'] != null) {
      per_app_packages = (json['per_app_packages'] as List).map((e) => e.toString()).toList();
    }
  }
}

// WinINet FFI Bindings for instant Windows proxy refresh
typedef _InternetSetOptionC = ffi.Int32 Function(
  ffi.Pointer<ffi.Void> hInternet,
  ffi.Uint32 dwOption,
  ffi.Pointer<ffi.Void> lpBuffer,
  ffi.Uint32 dwBufferLength,
);
typedef _InternetSetOptionDart = int Function(
  ffi.Pointer<ffi.Void> hInternet,
  int dwOption,
  ffi.Pointer<ffi.Void> lpBuffer,
  int dwBufferLength,
);

void _refreshWinINetSettings() {
  if (Platform.isWindows) {
    try {
      final wininet = ffi.DynamicLibrary.open('wininet.dll');
      final _InternetSetOptionDart internetSetOption = wininet
          .lookup<ffi.NativeFunction<_InternetSetOptionC>>('InternetSetOptionW')
          .asFunction();
      // INTERNET_OPTION_SETTINGS_CHANGED = 39
      // INTERNET_OPTION_REFRESH = 37
      internetSetOption(ffi.nullptr, 39, ffi.nullptr, 0);
      internetSetOption(ffi.nullptr, 37, ffi.nullptr, 0);
    } catch (_) {}
  }
}

class FlutterVpnService {
  static FlutterVpnServiceState _state = FlutterVpnServiceState.disconnected;
  static final List<void Function(FlutterVpnServiceState, Map<String, String>)> _listeners = [];
  static Process? _coreProcess;
  static VpnServiceConfig? _savedConfig;
  static String? _savedTunnelServicePath;
  static String? _savedConfigFilePath;

  @visibleForTesting
  static bool debugForceNativeStatusQuery = false;

  @visibleForTesting
  static void debugResetStateForTest([
    FlutterVpnServiceState initial = FlutterVpnServiceState.disconnected,
  ]) {
    _state = initial;
    _isOperating = false;
    _trafficMonitoring = false;
    debugForceNativeStatusQuery = false;
  }

  static Future<FlutterVpnServiceState> get currentState async {
    if ((Platform.isAndroid || Platform.isIOS || debugForceNativeStatusQuery) &&
        !_isOperating) {
      try {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        final statusStr = await platform.invokeMethod<String>('getVpnStatus');
        if (statusStr != null && statusStr.isNotEmpty) {
          FlutterVpnServiceState? nativeState;
          switch (statusStr) {
            case 'connected':
              nativeState = FlutterVpnServiceState.connected;
              break;
            case 'connecting':
              nativeState = FlutterVpnServiceState.connecting;
              break;
            case 'disconnecting':
              nativeState = FlutterVpnServiceState.disconnecting;
              break;
            case 'disconnected':
              nativeState = FlutterVpnServiceState.disconnected;
              break;
          }
          if (nativeState != null && nativeState != _state) {
            if (nativeState == FlutterVpnServiceState.connected &&
                !_trafficMonitoring &&
                _savedConfig != null) {
              _startTrafficMonitor(
                _savedConfig!.control_port,
                _savedConfig!.secret,
              );
            } else if (nativeState == FlutterVpnServiceState.disconnected &&
                _trafficMonitoring) {
              _stopTrafficMonitor();
            }
            _notifyState(nativeState);
          }
        }
      } catch (_) {}
    }
    return _state;
  }

  static Future<String> getSystemVersion() async => "1.0.0";
  static Future<String> getABIs() async => "[arm64-v8a, armeabi-v7a, x86_64]";

  static Future<bool> isRunAsAdmin() async {
    if (Platform.isWindows) {
      try {
        final res = await Process.run('net', ['session']);
        return res.exitCode == 0;
      } catch (_) {
        return false;
      }
    } else if (Platform.isLinux || Platform.isMacOS) {
      try {
        final res = await Process.run('id', ['-u']);
        return res.stdout.toString().trim() == '0';
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  static Future<void> firewallAddApp(String path, String name) async {
    if (Platform.isWindows && path.isNotEmpty && File(path).existsSync()) {
      try {
        await Process.run('netsh', [
          'advfirewall',
          'firewall',
          'add',
          'rule',
          'name=$name',
          'dir=in',
          'action=allow',
          'program=$path',
          'enable=yes',
        ]);
      } catch (_) {}
    }
  }

  static Future<void> firewallAddPorts(List<int> ports, String name) async {
    if (Platform.isWindows && ports.isNotEmpty) {
      try {
        final validPorts = ports.where((p) => p > 0).join(',');
        if (validPorts.isNotEmpty) {
          await Process.run('netsh', [
            'advfirewall',
            'firewall',
            'add',
            'rule',
            'name=$name',
            'dir=in',
            'action=allow',
            'protocol=TCP',
            'localport=$validPorts',
            'enable=yes',
          ]);
        }
      } catch (_) {}
    }
  }

  static Future<bool> isServiceAuthorized(String path) async {
    if (Platform.isMacOS) {
      try {
        final result = await Process.run('stat', ['-f', '%u %p', path]);
        if (result.exitCode == 0) {
          final parts = result.stdout.toString().trim().split(RegExp(r'\s+'));
          if (parts.isNotEmpty) {
            final uid = parts[0];
            final mode = parts.length > 1 ? parts[1] : '';
            if (uid == '0' && (mode.contains('4755') || mode.contains('4750') || mode.startsWith('104') || mode.startsWith('4'))) {
              return true;
            }
          }
        }
      } catch (_) {}
      try {
        final lsRes = await Process.run('ls', ['-l', path]);
        if (lsRes.exitCode == 0) {
          final out = lsRes.stdout.toString();
          if (out.contains('root') && (out.startsWith('-rws') || out.startsWith('-r-s') || out.contains('rws') || out.contains('r-s'))) {
            return true;
          }
        }
      } catch (_) {}
      return false;
    } else if (Platform.isLinux) {
      try {
        final capRes = await Process.run('getcap', [path]);
        if (capRes.exitCode == 0 && capRes.stdout.toString().contains('cap_net_admin')) {
          return true;
        }
      } catch (_) {}
      try {
        final statRes = await Process.run('stat', ['-c', '%u %a', path]);
        if (statRes.exitCode == 0) {
          final parts = statRes.stdout.toString().trim().split(RegExp(r'\s+'));
          if (parts.length >= 2 && parts[0] == '0' && (parts[1].startsWith('4') || parts[1] == '4755')) {
            return true;
          }
        }
      } catch (_) {}
      return false;
    }
    return true;
  }

  /// Runs [executable] with [args] via `sudo -S`, piping [password] over stdin
  /// instead of invoking a shell (`sh -c`), preventing command injection and
  /// avoiding password exposure in process arguments.
  static Future<int> _runWithSudo(
    String password,
    String executable,
    List<String> args,
  ) async {
    final process = await Process.start('sudo', ['-S', '-k', executable, ...args]);
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    try {
      process.stdin.writeln(password);
      await process.stdin.flush();
      await process.stdin.close();
    } catch (_) {}
    return process.exitCode;
  }

  static Future<VpnServiceResultError?> authorizeService(String path, String password) async {
    if (Platform.isMacOS) {
      if (password.isNotEmpty) {
        try {
          if (await _runWithSudo(password, 'chown', ['root:admin', path]) == 0 &&
              await _runWithSudo(password, 'chmod', ['4755', path]) == 0) {
            return null;
          }
        } catch (_) {}
      }
      try {
        const script =
            'do shell script "chown root:admin " & quoted form of (system attribute "WMIMO_SERVICE_PATH") & " && chmod 4755 " & quoted form of (system attribute "WMIMO_SERVICE_PATH") with administrator privileges';
        final res = await Process.run(
          'osascript',
          ['-e', script],
          environment: {'WMIMO_SERVICE_PATH': path},
        );
        if (res.exitCode == 0) return null;
        return VpnServiceResultError(res.exitCode, res.stderr.toString().trim().isNotEmpty ? res.stderr.toString().trim() : "macOS 提权授权被取消或失败");
      } catch (e) {
        return VpnServiceResultError(500, "提权执行异常: $e");
      }
    } else if (Platform.isLinux) {
      // 1. Try pkexec first (invokes native graphical PolicyKit authentication dialog)
      try {
        final res = await Process.run('pkexec', ['setcap', 'cap_net_admin,cap_net_bind_service=+ep', path]);
        if (res.exitCode == 0) return null;
      } catch (_) {}

      // 2. If password provided, try sudo via stdin without shell interpolation
      if (password.isNotEmpty) {
        try {
          if (await _runWithSudo(password, 'setcap', ['cap_net_admin,cap_net_bind_service=+ep', path]) == 0) {
            return null;
          }
          if (await _runWithSudo(password, 'chown', ['root:root', path]) == 0 &&
              await _runWithSudo(password, 'chmod', ['+sx', path]) == 0) {
            return null;
          }
        } catch (_) {}
      }
      return VpnServiceResultError(1, "Linux 提权失败，请检查密码或执行 sudo setcap cap_net_admin,cap_net_bind_service=+ep $path");
    }
    return null;
  }

  static Future<VpnServiceResultError?> installService() async => null;
  static Future<VpnServiceResultError?> uninstallService() async => null;
  static Future<void> hideDockIcon(bool hide) async {
    if (Platform.isMacOS) {
      try {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        await platform.invokeMethod('hideDockIcon', {'hide': hide});
      } catch (_) {}
    }
  }
  static Future<Directory?> getAppGroupDirectory(String identifier) async {
    if (Platform.isIOS || Platform.isMacOS) {
      try {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        final String? path = await platform.invokeMethod<String>('getAppGroupDirectory', {'groupId': identifier});
        if (path != null && path.isNotEmpty) {
          final dir = Directory(path);
          if (!dir.existsSync()) {
            dir.createSync(recursive: true);
          }
          return dir;
        }
      } catch (_) {}
    }
    return null;
  }

  static void prepareConfig({
    dynamic config,
    dynamic tunnelServicePath,
    dynamic configFilePath,
    dynamic systemExtension,
    dynamic bundleIdentifier,
    dynamic controlKind,
    dynamic uiServerAddress,
    dynamic uiLocalizedDescription,
    dynamic notifyTitle,
    dynamic notifyStop,
    dynamic notifyDescription,
    dynamic providerBundleIdentifier,
    dynamic excludePorts,
  }) {
    if (config is VpnServiceConfig) {
      _savedConfig = config;
    }
    if (tunnelServicePath is String) {
      _savedTunnelServicePath = tunnelServicePath;
    }
    if (configFilePath is String) {
      _savedConfigFilePath = configFilePath;
    }
    if (_state == FlutterVpnServiceState.connected &&
        !_trafficMonitoring &&
        _savedConfig != null) {
      _startTrafficMonitor(_savedConfig!.control_port, _savedConfig!.secret);
    }
  }

  static Future<String> _resolveWorkDir([String? fallbackExePath]) async {
    if (_savedConfig?.base_dir.isNotEmpty == true &&
        Directory(_savedConfig!.base_dir).existsSync()) {
      return _savedConfig!.base_dir;
    }
    if (_savedConfig?.work_dir.isNotEmpty == true &&
        Directory(_savedConfig!.work_dir).existsSync()) {
      return _savedConfig!.work_dir;
    }
    try {
      final appSupport = await getApplicationSupportDirectory();
      return appSupport.path;
    } catch (_) {
      if (fallbackExePath != null && fallbackExePath.isNotEmpty) {
        return File(fallbackExePath).parent.path;
      }
      return '';
    }
  }

  static Future<void> syncAndroidNativeStartConfig({
    String? configFile,
    String? workDir,
  }) async {
    if (!Platform.isAndroid || _savedConfig == null) return;
    try {
      final resolvedConfig = (configFile != null && configFile.isNotEmpty)
          ? configFile
          : await _resolveConfigFile();
      if (resolvedConfig.isEmpty || !File(resolvedConfig).existsSync()) {
        return;
      }
      final resolvedWorkDir = (workDir != null && workDir.isNotEmpty)
          ? workDir
          : await _resolveWorkDir();
      const widgetChannel = MethodChannel('com.wmimo.app/widget');
      await widgetChannel.invokeMethod('saveNativeStartConfig', {
        'configPath': resolvedConfig,
        'workDir': resolvedWorkDir,
        'logPath': _savedConfig!.log_path,
        'mixedPort': _savedConfig!.mixed_port,
        'controlPort': _savedConfig!.control_port,
        'controlSecret': _savedConfig!.secret,
        'mode': _savedConfig!.mode,
        'perAppEnable': _savedConfig!.per_app_enable,
        'perAppWhitelist': _savedConfig!.per_app_whitelist,
        'perAppPackages': _savedConfig!.per_app_packages,
        'mtu': _savedConfig!.tun_mtu,
        'keepVpnOnTaskRemoved': _savedConfig!.keep_vpn_on_task_removed,
        'notificationContent': _savedConfig!.notification_content,
        'notificationDisconnect': _savedConfig!.notification_disconnect,
      });
    } catch (_) {}
  }

  static Future<String> _resolveCorePath() async {
    if (Platform.isIOS) {
      return "ios-embedded-core";
    }

    if (_savedTunnelServicePath != null &&
        _savedTunnelServicePath!.isNotEmpty &&
        File(_savedTunnelServicePath!).existsSync()) {
      return _savedTunnelServicePath!;
    }

    // Android: nativeLibraryDir is the ONLY location allowed for ELF execution on Android 10+
    if (Platform.isAndroid) {
      try {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        final String? nativeLibPath = await platform.invokeMethod<String>('getNativeLibraryPath', {'libName': 'libwmimoService.so'});
        if (nativeLibPath != null && nativeLibPath.isNotEmpty && File(nativeLibPath).existsSync()) {
          return nativeLibPath;
        }
      } catch (_) {}

      try {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        final String? nativeDir = await platform.invokeMethod<String>('getNativeLibraryDir');
        if (nativeDir != null && nativeDir.isNotEmpty) {
          final androidLibCandidates = [
            '$nativeDir/libwmimoService.so',
            '$nativeDir/libmihomo.so',
            '$nativeDir/libclash.so',
          ];
          for (final c in androidLibCandidates) {
            if (File(c).existsSync()) {
              return c;
            }
          }
          final dir = Directory(nativeDir);
          if (dir.existsSync()) {
            for (final f in dir.listSync()) {
              if (f is File && f.path.endsWith('.so') && (f.path.contains('wmimo') || f.path.contains('clash') || f.path.contains('mihomo'))) {
                return f.path;
              }
            }
          }
        }
      } catch (_) {}

      final fallbackAndroidPaths = [
        "/data/data/com.wmimo.app/lib/libwmimoService.so",
        "/data/user/0/com.wmimo.app/lib/libwmimoService.so",
      ];
      for (final p in fallbackAndroidPaths) {
        if (File(p).existsSync()) {
          return p;
        }
      }
    }

    final currentDir = Directory.current.path;
    final exeName = Platform.isWindows ? "wmimoService.exe" : "wmimoService";
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final candidates = [
      '$exeDir/$exeName',
      '$exeDir/data/$exeName',
      '$exeDir/lib/$exeName',
      '$currentDir/$exeName',
      '$currentDir/bind/windows/core/$exeName',
      '$currentDir/bind/linux/core/$exeName',
      '$currentDir/bind/macos/core/$exeName',
      '$currentDir/build/windows/x64/runner/Release/$exeName',
      '$currentDir/mihomo.exe',
      '$currentDir/clash.exe',
      '$currentDir/mihomo',
      '$currentDir/clash',
    ];

    if (Platform.environment['APPDIR'] != null) {
      candidates.insert(0, '${Platform.environment['APPDIR']}/usr/bin/$exeName');
    }

    // Check app support and documents directories (for desktop)
    try {
      final appSupport = await getApplicationSupportDirectory();
      candidates.insert(0, '${appSupport.path}/core/$exeName');
      candidates.insert(1, '${appSupport.path}/$exeName');
      final appDoc = await getApplicationDocumentsDirectory();
      candidates.insert(2, '${appDoc.path}/core/$exeName');
    } catch (_) {}

    for (var path in candidates) {
      if (File(path).existsSync()) {
        if (!Platform.isWindows) {
          try {
            await Process.run('chmod', ['755', path]);
          } catch (_) {}
        }
        return path;
      }
    }

    // Attempt to extract from Flutter assets
    try {
      final extracted = await _extractCoreFromAssets();
      if (extracted != null && File(extracted).existsSync()) {
        return extracted;
      }
    } catch (_) {}

    // Fallback: auto-download from MetaCubeX releases
    try {
      final downloaded = await _autoDownloadCore();
      if (downloaded != null && File(downloaded).existsSync()) {
        return downloaded;
      }
    } catch (_) {}

    return _savedTunnelServicePath ?? exeName;
  }

  static Future<String?> _extractCoreFromAssets() async {
    try {
      final exeName = Platform.isWindows ? "wmimoService.exe" : "wmimoService";
      final appSupport = await getApplicationSupportDirectory();
      final targetFile = File("${appSupport.path}/core/$exeName");
      if (!targetFile.parent.existsSync()) {
        targetFile.parent.createSync(recursive: true);
      }

      List<String> assetCandidates = [];
      if (Platform.isAndroid) {
        assetCandidates = [
          "assets/core/android/arm64-v8a/wmimoService",
          "assets/core/android/armeabi-v7a/wmimoService",
          "assets/core/android/x86_64/wmimoService",
        ];
      } else if (Platform.isLinux) {
        assetCandidates = ["assets/core/linux/wmimoService"];
      } else if (Platform.isMacOS) {
        assetCandidates = [
          "assets/core/macos/wmimoService",
          "assets/core/macos/wmimoService_arm64",
          "assets/core/macos/wmimoService_amd64",
        ];
      } else if (Platform.isWindows) {
        assetCandidates = ["assets/core/windows/wmimoService.exe"];
      }

      for (final asset in assetCandidates) {
        try {
          final data = await rootBundle.load(asset);
          if (data.lengthInBytes > 0) {
            final buffer = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
            await targetFile.writeAsBytes(buffer, flush: true);
            if (!Platform.isWindows) {
              try {
                await Process.run('chmod', ['755', targetFile.path]);
              } catch (_) {}
            }
            return targetFile.path;
          }
        } catch (_) {}
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> _autoDownloadCore() async {
    try {
      final exeName = Platform.isWindows ? "wmimoService.exe" : "wmimoService";
      final appSupport = await getApplicationSupportDirectory();
      final targetFile = File("${appSupport.path}/core/$exeName");
      if (!targetFile.parent.existsSync()) {
        targetFile.parent.createSync(recursive: true);
      }

      const String kVersion = 'v1.19.34';
      const String kBaseUrl = 'https://github.com/MetaCubeX/mihomo/releases/download/$kVersion';

      String? url;
      if (Platform.isAndroid) {
        url = '$kBaseUrl/mihomo-android-arm64-v8-$kVersion.gz';
      } else if (Platform.isWindows) {
        url = '$kBaseUrl/mihomo-windows-amd64-$kVersion.zip';
      } else if (Platform.isLinux) {
        url = '$kBaseUrl/mihomo-linux-amd64-$kVersion.gz';
      } else if (Platform.isMacOS) {
        url = '$kBaseUrl/mihomo-darwin-arm64-$kVersion.gz';
      }

      if (url == null) return null;

      final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
      final req = await client.getUrl(Uri.parse(url));
      req.followRedirects = true;
      final resp = await req.close();
      if (resp.statusCode == 200) {
        final bytes = await resp.fold<List<int>>([], (prev, elem) => prev..addAll(elem));
        List<int>? decompressed;
        if (url.endsWith('.gz')) {
          decompressed = gzip.decode(bytes);
        }
        if (decompressed != null && decompressed.isNotEmpty) {
          await targetFile.writeAsBytes(decompressed, flush: true);
          if (!Platform.isWindows) {
            try {
              await Process.run('chmod', ['755', targetFile.path]);
            } catch (_) {}
          }
          return targetFile.path;
        }
      }
    } catch (_) {}
    return null;
  }

  static void _ensureWintunAvailable(String workDir, String coreExePath) {
    if (!Platform.isWindows) return;
    try {
      final currentDir = Directory.current.path;
      final candidateSources = [
        "$currentDir/bind/windows/core/wintun.dll",
        "$currentDir/wintun.dll",
        "${File(coreExePath).parent.path}/wintun.dll",
      ];

      File? sourceFile;
      for (final src in candidateSources) {
        if (File(src).existsSync()) {
          sourceFile = File(src);
          break;
        }
      }

      if (sourceFile != null && sourceFile.existsSync()) {
        final destDirs = [
          workDir,
          File(coreExePath).parent.path,
        ];
        for (final d in destDirs) {
          if (Directory(d).existsSync()) {
            final dest = File("$d/wintun.dll");
            if (!dest.existsSync()) {
              sourceFile.copySync(dest.path);
            }
          }
        }
      }
    } catch (_) {}
  }

  static Future<String> _resolveConfigFile() async {
    String profileFile = "";
    if (_savedConfig?.core_path != null &&
        _savedConfig!.core_path.isNotEmpty &&
        File(_savedConfig!.core_path).existsSync()) {
      profileFile = _savedConfig!.core_path;
    } else if (_savedConfigFilePath != null &&
        _savedConfigFilePath!.isNotEmpty &&
        File(_savedConfigFilePath!).existsSync()) {
      profileFile = _savedConfigFilePath!;
    } else if (_savedConfig?.core_path_patch_final != null &&
        _savedConfig!.core_path_patch_final.isNotEmpty &&
        File(_savedConfig!.core_path_patch_final).existsSync()) {
      profileFile = _savedConfig!.core_path_patch_final;
    }

    String profileContent = "";
    if (profileFile.isNotEmpty && File(profileFile).existsSync()) {
      try {
        profileContent = await File(profileFile).readAsString();
      } catch (_) {}
    }

    if (profileContent.isEmpty) {
      return profileFile;
    }

    Map<String, dynamic>? patchJson;
    if (_savedConfig?.core_path_patch_final != null &&
        _savedConfig!.core_path_patch_final.isNotEmpty &&
        File(_savedConfig!.core_path_patch_final).existsSync()) {
      try {
        final patchStr =
            await File(_savedConfig!.core_path_patch_final).readAsString();
        if (patchStr.trim().isNotEmpty) {
          patchJson = jsonDecode(patchStr) as Map<String, dynamic>;
        }
      } catch (_) {}
    }

    final port = _savedConfig?.control_port ?? 9090;
    final mixedPort = _savedConfig?.mixed_port ?? (patchJson?['mixed-port'] ?? 7890);
    final secret = _savedConfig?.secret ?? "";
    final mode = (_savedConfig?.mode.isNotEmpty == true)
        ? _savedConfig!.mode
        : (patchJson?['mode'] ?? "rule");
    final tunMode = _savedConfig?.tun_mode ?? false;

    final logLevel = patchJson?['log-level'] ?? 'info';
    final ipv6 = patchJson?['ipv6'] ?? false;
    final allowLan = patchJson?['allow-lan'] ?? false;
    final tcpConcurrent = patchJson?['tcp-concurrent'] ?? true;
    final unifiedDelay = patchJson?['unified-delay'] ?? true;
    final findProcessMode = patchJson?['find-process-mode'] ?? 'always';
    final fingerprint =
        patchJson?['global-client-fingerprint']?.toString() ?? '';

    // Header parameters matching Clash Verge standards
    var header = '''
mixed-port: $mixedPort
allow-lan: $allowLan
mode: $mode
log-level: $logLevel
external-controller: 127.0.0.1:$port
secret: "$secret"
ipv6: $ipv6
unified-delay: $unifiedDelay
tcp-concurrent: $tcpConcurrent
find-process-mode: $findProcessMode
''';

    String normalizeGeoUrl(String? raw, String fallback) {
      final t = raw?.trim() ?? '';
      if (t.isEmpty ||
          t.endsWith('/geo/geoip') ||
          t.endsWith('/geo/geosite') ||
          t.endsWith('/geo/asn') ||
          t.endsWith('/meta/asn')) {
        return fallback;
      }
      return t;
    }

    final geox = (patchJson != null && patchJson['geox-url'] is Map)
        ? (patchJson['geox-url'] as Map)
        : const {};
    final geoip = normalizeGeoUrl(
      geox['geoip']?.toString(),
      'https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geoip.dat',
    );
    final geosite = normalizeGeoUrl(
      geox['geosite']?.toString(),
      'https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geosite.dat',
    );
    final mmdb = normalizeGeoUrl(
      geox['mmdb']?.toString(),
      'https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/country.mmdb',
    );
    final asn = normalizeGeoUrl(
      geox['asn']?.toString(),
      'https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/GeoLite2-ASN.mmdb',
    );
    header += 'geox-url:\n';
    header += '  geoip: "$geoip"\n';
    header += '  geosite: "$geosite"\n';
    header += '  mmdb: "$mmdb"\n';
    header += '  asn: "$asn"\n';

    if (patchJson != null && patchJson['sniffer'] is Map) {
      final sniffer = patchJson['sniffer'] as Map;
      if (sniffer['enable'] == true) {
        header += 'sniffer:\n';
        header += '  enable: true\n';
        if (sniffer['sniffing'] is List) {
          header += '  sniffing:\n';
          for (var s in sniffer['sniffing']) {
            header += '    - "$s"\n';
          }
        }
        if (sniffer['override-destination'] != null) {
          header += '  override-destination: ${sniffer['override-destination']}\n';
        }
      }
    }

    if (patchJson != null && patchJson['ntp'] is Map) {
      final ntp = patchJson['ntp'] as Map;
      if (ntp['enable'] == true) {
        header += 'ntp:\n';
        header += '  enable: true\n';
        if (ntp['server'] != null) header += '  server: "${ntp['server']}"\n';
        if (ntp['server-port'] != null) header += '  server-port: ${ntp['server-port']}\n';
      }
    }

    if (patchJson != null && patchJson['tls'] is Map) {
      final tls = patchJson['tls'] as Map;
      if (tls['certificate'] != null &&
          tls['certificate'].toString().isNotEmpty) {
        header += 'tls:\n';
        header += '  certificate: "${tls['certificate']}"\n';
        if (tls['private-key'] != null &&
            tls['private-key'].toString().isNotEmpty) {
          header += '  private-key: "${tls['private-key']}"\n';
        }
      }
    }

    final tunStack = (_savedConfig?.tun_stack.isNotEmpty == true)
        ? _savedConfig!.tun_stack
        : 'mixed';
    final tunMtu = (_savedConfig?.tun_mtu ?? 1500).clamp(1280, 9000);

    if (tunMode && !Platform.isAndroid) {
      header += '''
tun:
  enable: true
  stack: $tunStack
  mtu: $tunMtu
  dns-hijack:
    - "any:53"
    - "tcp://any:53"
  auto-route: true
  auto-detect-interface: true
  strict-route: false
''';
    }

    // Only filter top-level keys and blocks that are actively overridden by Wmimo
    final overriddenTopLevelKeys = <String>[
      'mixed-port',
      'allow-lan',
      'mode',
      'log-level',
      'external-controller',
      'secret',
      'ipv6',
      'unified-delay',
      'tcp-concurrent',
      'find-process-mode',
      'global-client-fingerprint',
      'port',
      'socks-port',
      'redir-port',
      'tproxy-port',
      'interface-name',
      'routing-mark',
    ];

    overriddenTopLevelKeys.add('geox-url');
    if (patchJson != null && patchJson['sniffer'] is Map && (patchJson['sniffer'] as Map)['enable'] == true) {
      overriddenTopLevelKeys.add('sniffer');
    }
    if (patchJson != null && patchJson['ntp'] is Map && (patchJson['ntp'] as Map)['enable'] == true) {
      overriddenTopLevelKeys.add('ntp');
    }
    if (patchJson != null && patchJson['tls'] is Map) {
      overriddenTopLevelKeys.add('tls');
    }
    if (tunMode && !Platform.isAndroid) {
      overriddenTopLevelKeys.add('tun');
    }

    bool inOverriddenBlock = false;
    final List<String> resultLines = [];
    final normalizedProfile = profileContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rawLines = normalizedProfile.split('\n');

    for (int i = 0; i < rawLines.length; i++) {
      final rawLine = rawLines[i];
      final trimmed = rawLine.trim();

      // Check if this line is an un-indented root-level line
      if (rawLine.isNotEmpty && !rawLine.startsWith(' ') && !rawLine.startsWith('\t')) {
        inOverriddenBlock = false;
        for (final key in overriddenTopLevelKeys) {
          if (trimmed.startsWith('$key:') ||
              trimmed.startsWith('$key :') ||
              trimmed.startsWith('"$key":') ||
              trimmed.startsWith("'$key':") ||
              trimmed.startsWith('"$key" :') ||
              trimmed.startsWith("'$key' :") ||
              trimmed == '$key' ||
              trimmed == '"$key"' ||
              trimmed == "'$key'") {
            inOverriddenBlock = true;
            break;
          }
        }
      }

      // If we are inside an overridden block (root key and all its indented children), skip!
      if (inOverriddenBlock) {
        continue;
      }

      // Sanitize privileged port 53 binding on Android / Linux non-root if not in tun
      String processedLine = rawLine;
      if (!tunMode) {
        if (trimmed.startsWith('listen:') && trimmed.contains(':53')) {
          processedLine = rawLine.replaceAll(':53', ':1053');
        } else if (trimmed.startsWith('bind-address:') && trimmed.contains(':53')) {
          processedLine = rawLine.replaceAll(':53', ':1053');
        }
      }

      resultLines.add(processedLine);
    }

    var filteredLines = resultLines.join('\n');

    // Ensure fallback DNS with Fake-IP if not defined or if TUN is active
    if (!filteredLines.contains('dns:') && !filteredLines.contains('nameserver:')) {
      filteredLines += '''\n
dns:
  enable: true
  listen: 127.0.0.1:1053
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  nameserver:
    - 223.5.5.5
    - 119.29.29.29
    - 8.8.8.8
    - 1.1.1.1
  fallback:
    - 1.0.0.1
    - 8.8.4.4
''';
    }

    // Ensure fallback proxy-groups if not defined in subscription
    if (!filteredLines.contains('proxy-groups:') && !filteredLines.contains('"proxy-groups":')) {
      final List<String> proxyNames = [];
      final lines = filteredLines.split('\n');
      final nameRegex = RegExp(r'^\s*-\s*(?:name:\s*["'']?([^"''\n]+)["'']?|{[^}]*name:\s*["'']?([^,"''}\n]+))');
      for (var l in lines) {
        final match = nameRegex.firstMatch(l);
        if (match != null) {
          final n = (match.group(1) ?? match.group(2) ?? "").trim();
          final upperN = n.toUpperCase();
          if (n.isNotEmpty &&
              upperN != "DIRECT" &&
              upperN != "REJECT" &&
              upperN != "REJECT-DROP" &&
              upperN != "PASS" &&
              upperN != "PASS-RULE" &&
              upperN != "COMPATIBLE" &&
              upperN != "GLOBAL" &&
              upperN != "PROXY") {
            if (!proxyNames.contains(n)) {
              proxyNames.add(n);
            }
          }
        }
      }

      if (proxyNames.isNotEmpty) {
        final hkNodes = proxyNames.where((n) {
          final u = n.toUpperCase();
          return n.contains("香港") || u.contains("HK") || u.contains("HONG KONG");
        }).toList();
        final jpNodes = proxyNames.where((n) {
          final u = n.toUpperCase();
          return n.contains("日本") || u.contains("JP") || u.contains("JAPAN") || n.contains("东京") || n.contains("大阪");
        }).toList();
        final sgNodes = proxyNames.where((n) {
          final u = n.toUpperCase();
          return n.contains("新加坡") || u.contains("SG") || u.contains("SINGAPORE") || n.contains("狮城");
        }).toList();
        final twNodes = proxyNames.where((n) {
          final u = n.toUpperCase();
          return n.contains("台湾") || u.contains("TW") || u.contains("TAIWAN") || n.contains("台北");
        }).toList();
        final usNodes = proxyNames.where((n) {
          final u = n.toUpperCase();
          return n.contains("美国") || u.contains("US") || u.contains("USA") || n.contains("美") || u.contains("UNITED STATES");
        }).toList();
        final krNodes = proxyNames.where((n) {
          final u = n.toUpperCase();
          return n.contains("韩国") || u.contains("KR") || u.contains("KOREA") || n.contains("首尔");
        }).toList();

        final buf = StringBuffer('\nproxy-groups:\n');
        buf.writeln('  - name: 节点选择');
        buf.writeln('    type: select');
        buf.writeln('    proxies:');
        buf.writeln('      - 自动选择');
        buf.writeln('      - 负载均衡');
        buf.writeln('      - 故障转移');
        for (var p in proxyNames) {
          buf.writeln('      - "$p"');
        }
        buf.writeln('      - DIRECT');

        buf.writeln('  - name: 自动选择');
        buf.writeln('    type: url-test');
        buf.writeln('    url: http://www.gstatic.com/generate_204');
        buf.writeln('    interval: 300');
        buf.writeln('    proxies:');
        for (var p in proxyNames) {
          buf.writeln('      - "$p"');
        }

        buf.writeln('  - name: 负载均衡');
        buf.writeln('    type: load-balance');
        buf.writeln('    strategy: round-robin');
        buf.writeln('    url: http://www.gstatic.com/generate_204');
        buf.writeln('    interval: 300');
        buf.writeln('    proxies:');
        for (var p in proxyNames) {
          buf.writeln('      - "$p"');
        }

        buf.writeln('  - name: 故障转移');
        buf.writeln('    type: fallback');
        buf.writeln('    url: http://www.gstatic.com/generate_204');
        buf.writeln('    interval: 300');
        buf.writeln('    proxies:');
        for (var p in proxyNames) {
          buf.writeln('      - "$p"');
        }

        if (hkNodes.isNotEmpty) {
          buf.writeln('  - name: 🇭🇰 香港节点');
          buf.writeln('    type: select');
          buf.writeln('    proxies:');
          for (var p in hkNodes) {
            buf.writeln('      - "$p"');
          }
        }
        if (jpNodes.isNotEmpty) {
          buf.writeln('  - name: 🇯🇵 日本节点');
          buf.writeln('    type: select');
          buf.writeln('    proxies:');
          for (var p in jpNodes) {
            buf.writeln('      - "$p"');
          }
        }
        if (sgNodes.isNotEmpty) {
          buf.writeln('  - name: 🇸🇬 新加坡节点');
          buf.writeln('    type: select');
          buf.writeln('    proxies:');
          for (var p in sgNodes) {
            buf.writeln('      - "$p"');
          }
        }
        if (twNodes.isNotEmpty) {
          buf.writeln('  - name: 🇹🇼 台湾节点');
          buf.writeln('    type: select');
          buf.writeln('    proxies:');
          for (var p in twNodes) {
            buf.writeln('      - "$p"');
          }
        }
        if (usNodes.isNotEmpty) {
          buf.writeln('  - name: 🇺🇸 美国节点');
          buf.writeln('    type: select');
          buf.writeln('    proxies:');
          for (var p in usNodes) {
            buf.writeln('      - "$p"');
          }
        }
        if (krNodes.isNotEmpty) {
          buf.writeln('  - name: 🇰🇷 韩国节点');
          buf.writeln('    type: select');
          buf.writeln('    proxies:');
          for (var p in krNodes) {
            buf.writeln('      - "$p"');
          }
        }

        buf.writeln('  - name: GLOBAL');
        buf.writeln('    type: select');
        buf.writeln('    proxies:');
        buf.writeln('      - 节点选择');
        buf.writeln('      - 自动选择');
        buf.writeln('      - 负载均衡');
        buf.writeln('      - 故障转移');
        for (var p in proxyNames) {
          buf.writeln('      - "$p"');
        }
        buf.writeln('      - DIRECT');

        filteredLines += buf.toString();

        if (!filteredLines.contains('rules:') && !filteredLines.contains('"rules":')) {
          filteredLines += '''\n
rules:
  - MATCH,节点选择
''';
        }
      }
    }

    // Apply client-fingerprint to proxies if configured (Modern Mihomo sets it per proxy node)
    if (fingerprint.isNotEmpty &&
        fingerprint != 'none' &&
        fingerprint != 'no-overwrite') {
      final fpRegex = RegExp(r'client-fingerprint:\s*[^,}\s]+');
      final lines = filteredLines.split('\n');
      final newLines = <String>[];
      bool inProxies = false;
      for (var line in lines) {
        final tr = line.trim();
        if (tr.startsWith('proxies:')) {
          inProxies = true;
          newLines.add(line);
          continue;
        } else if (inProxies && tr.isNotEmpty && !line.startsWith(' ') && !line.startsWith('\t')) {
          inProxies = false;
        }

        if (inProxies) {
          if (fpRegex.hasMatch(line)) {
            newLines.add(line.replaceAll(fpRegex, 'client-fingerprint: $fingerprint'));
            continue;
          } else if (line.contains('type:') && (line.contains('tls') || line.contains('sni:') || line.contains(': 443'))) {
            if (line.trim().endsWith('}')) {
              final lastBrace = line.lastIndexOf('}');
              newLines.add('${line.substring(0, lastBrace)}, client-fingerprint: $fingerprint}');
              continue;
            }
          }
        }
        newLines.add(line);
      }
      filteredLines = newLines.join('\n');
    }

    // Merge custom rules from patchJson (Diversion templates & custom overwrites)
    if (patchJson != null &&
        patchJson['rules'] is List &&
        (patchJson['rules'] as List).isNotEmpty) {
      final customRules =
          (patchJson['rules'] as List).map((r) => r.toString()).toList();
      final rulesRegex = RegExp(r'^rules:\s*$', multiLine: true);
      if (rulesRegex.hasMatch(filteredLines)) {
        final rulesBuf = StringBuffer('rules:\n');
        for (var r in customRules) {
          rulesBuf.writeln('  - $r');
        }
        filteredLines =
            filteredLines.replaceFirst(rulesRegex, rulesBuf.toString().trimRight());
      } else {
        final rulesBuf = StringBuffer('\nrules:\n');
        for (var r in customRules) {
          rulesBuf.writeln('  - $r');
        }
        filteredLines += rulesBuf.toString();
      }
    }

    // Merge custom rule-providers from patchJson
    if (patchJson != null &&
        patchJson['rule-providers'] is Map &&
        (patchJson['rule-providers'] as Map).isNotEmpty) {
      final providers = patchJson['rule-providers'] as Map;
      final provRegex = RegExp(r'^rule-providers:\s*$', multiLine: true);
      final provBuf = StringBuffer();
      if (!provRegex.hasMatch(filteredLines)) {
        provBuf.writeln('\nrule-providers:');
      }
      providers.forEach((key, val) {
        if (val is Map) {
          provBuf.writeln('  $key:');
          val.forEach((k, v) {
            if (v is List) {
              provBuf.writeln('    $k:');
              for (var item in v) {
                provBuf.writeln('      - "$item"');
              }
            } else if (v is bool || v is num) {
              provBuf.writeln('    $k: $v');
            } else {
              provBuf.writeln('    $k: "$v"');
            }
          });
        }
      });
      if (provRegex.hasMatch(filteredLines)) {
        filteredLines = filteredLines.replaceFirst(
          provRegex,
          'rule-providers:\n${provBuf.toString().trimRight()}',
        );
      } else {
        filteredLines += provBuf.toString();
      }
    }

    final baseDir = _savedConfig?.base_dir.isNotEmpty == true
        ? _savedConfig!.base_dir
        : Directory.current.path;
    try {
      if (!Directory(baseDir).existsSync()) {
        Directory(baseDir).createSync(recursive: true);
      }
    } catch (_) {}
    final runtimePath = "$baseDir/runtime_active_config.yaml";
    try {
      final combined = '${header.trimRight()}\n\n${filteredLines.trimLeft()}';
      await File(runtimePath).writeAsString(combined, flush: true);
      return runtimePath;
    } catch (_) {
      return profileFile;
    }
  }

  // Real-time Traffic Monitoring
  static int _lastUp = 0;
  static int _lastDown = 0;
  static bool _trafficMonitoring = false;
  static StreamSubscription? _trafficSub;
  static HttpClient? _trafficClient;

  static void _startTrafficMonitor(int port, String secret) {
    _trafficMonitoring = true;
    _listenTraffic(port, secret);
  }

  static void _listenTraffic(int port, String secret) {
    if (!_trafficMonitoring) return;
    _trafficSub?.cancel();
    _trafficClient?.close(force: true);
    _trafficClient = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    _trafficClient!.getUrl(Uri.parse("http://127.0.0.1:$port/traffic")).then((req) {
      if (secret.isNotEmpty) {
        req.headers.set('Authorization', 'Bearer $secret');
      }
      return req.close();
    }).then((resp) {
      _trafficSub = resp
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
        try {
          if (line.trim().isNotEmpty) {
            final json = jsonDecode(line.trim());
            _lastUp = json['up'] ?? 0;
            _lastDown = json['down'] ?? 0;
          }
        } catch (_) {}
      }, onDone: () {
        if (_trafficMonitoring) {
          Future.delayed(const Duration(seconds: 1), () => _listenTraffic(port, secret));
        }
      }, onError: (_) {
        if (_trafficMonitoring) {
          Future.delayed(const Duration(seconds: 1), () => _listenTraffic(port, secret));
        }
      });
    }).catchError((_) {
      if (_trafficMonitoring) {
        Future.delayed(const Duration(seconds: 1), () => _listenTraffic(port, secret));
      }
    });
  }

  static void _stopTrafficMonitor() {
    _trafficMonitoring = false;
    _trafficSub?.cancel();
    _trafficSub = null;
    _trafficClient?.close(force: true);
    _trafficClient = null;
    _lastUp = 0;
    _lastDown = 0;
  }

  static bool _isOperating = false;
  static bool _cancelRequested = false;
  static String activeNodeName = "";
  static String activeMode = "";
  static String activeProfileName = "";

  static Future<void> updateNotification({
    String? nodeName,
    String? mode,
    String? profileName,
  }) async {
    if (nodeName != null && nodeName.isNotEmpty) activeNodeName = nodeName;
    if (mode != null && mode.isNotEmpty) activeMode = mode;
    if (profileName != null && profileName.isNotEmpty) activeProfileName = profileName;
  }

  static void _notifyState(FlutterVpnServiceState newState) {
    _state = newState;
    for (var l in _listeners) {
      try {
        l(_state, {});
      } catch (_) {}
    }
  }

  static Future<void> _stopInternal() async {
    _stopTrafficMonitor();
    activeNodeName = "";
    activeMode = "";
    activeProfileName = "";
    final wasConnectedWithoutDartProc =
        Platform.isAndroid &&
        _coreProcess == null &&
        _state == FlutterVpnServiceState.connected;
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        const platform = MethodChannel('com.wmimo.app/native_helper');
        await platform.invokeMethod('stopVpnService');
      } catch (_) {}
    }
    if (wasConnectedWithoutDartProc) {
      await Future.delayed(const Duration(milliseconds: 150));
    }
    if (Platform.isAndroid) {
      try {
        const widgetChannel = MethodChannel('com.wmimo.app/widget');
        await widgetChannel.invokeMethod('registerCorePid', {'pid': 0});
      } catch (_) {}
    }
    if (_coreProcess != null) {
      try {
        _coreProcess?.kill(ProcessSignal.sigterm);
      } catch (_) {
        _coreProcess?.kill();
      }
      _coreProcess = null;
    }
    if (Platform.isWindows) {
      try {
        await Process.run('taskkill', ['/F', '/IM', 'wmimoService.exe']);
      } catch (_) {}
    }
    await cleanSystemProxy();
  }

  static Future<VpnServiceWaitResult> start(Duration timeout) async {
    if (_isOperating) {
      if (_state == FlutterVpnServiceState.connected) {
        return VpnServiceWaitResult(type: VpnServiceWaitType.done);
      }
      return VpnServiceWaitResult(
        type: VpnServiceWaitType.error,
        err: VpnServiceResultError(409, "操作进行中，请稍候"),
      );
    }
    _isOperating = true;
    _cancelRequested = false;
    _notifyState(FlutterVpnServiceState.connecting);

    try {
      final coreExe = await _resolveCorePath();
      final configFile = await _resolveConfigFile();

      if (!Platform.isIOS && !File(coreExe).existsSync()) {
        _notifyState(FlutterVpnServiceState.disconnected);
        return VpnServiceWaitResult(
          type: VpnServiceWaitType.error,
          err: VpnServiceResultError(404, "Mihomo 内核执行文件未找到: $coreExe"),
        );
      }

      if (configFile.isEmpty || !File(configFile).existsSync()) {
        _notifyState(FlutterVpnServiceState.disconnected);
        return VpnServiceWaitResult(
          type: VpnServiceWaitType.error,
          err: VpnServiceResultError(404, "配置文件未找到: $configFile"),
        );
      }

      await _stopInternal();

      if (Platform.isIOS) {
        try {
          final mixedPort = _savedConfig?.mixed_port ?? 7890;
          final controlPort = _savedConfig?.control_port ?? 9090;
          final secret = _savedConfig?.secret ?? "";

          // Sync config file to App Group shared container if accessible
          try {
            final groupDir = await getAppGroupDirectory("group.com.wmimo.app");
            if (groupDir != null) {
              final targetConfig = File("${groupDir.path}/config.json");
              await File(configFile).copy(targetConfig.path);
            }
          } catch (_) {}

          const platform = MethodChannel('com.wmimo.app/native_helper');
          final dynamic success = await platform.invokeMethod('startVpnService', {
            'mixedPort': mixedPort,
            'configPath': configFile,
          });

          if (success == true) {
            _startTrafficMonitor(controlPort, secret);
            _notifyState(FlutterVpnServiceState.connected);
            return VpnServiceWaitResult(type: VpnServiceWaitType.done);
          } else {
            _notifyState(FlutterVpnServiceState.disconnected);
            return VpnServiceWaitResult(
              type: VpnServiceWaitType.error,
              err: VpnServiceResultError(500, "iOS NetworkExtension VPN 启动失败"),
            );
          }
        } catch (e) {
          _notifyState(FlutterVpnServiceState.disconnected);
          return VpnServiceWaitResult(
            type: VpnServiceWaitType.error,
            err: VpnServiceResultError(500, "iOS NetworkExtension VPN 启动异常: $e"),
          );
        }
      }

      final workDir = await _resolveWorkDir(coreExe);
      if (Platform.isAndroid) {
        unawaited(
          syncAndroidNativeStartConfig(configFile: configFile, workDir: workDir),
        );
      }

      _ensureWintunAvailable(workDir, coreExe);

      final args = ['-d', workDir, '-f', configFile];
      final spawnedProcess = await Process.start(coreExe, args, mode: ProcessStartMode.normal);
      _coreProcess = spawnedProcess;
      if (Platform.isAndroid) {
        try {
          const widgetChannel = MethodChannel('com.wmimo.app/widget');
          unawaited(
            widgetChannel
                .invokeMethod('registerCorePid', {'pid': spawnedProcess.pid})
                .catchError((_) => null),
          );
        } catch (_) {}
      }

      final outBuffer = StringBuffer();
      final errBuffer = StringBuffer();
      final logFile = (_savedConfig?.log_path.isNotEmpty == true)
          ? File(_savedConfig!.log_path)
          : null;

      spawnedProcess.stdout.transform(utf8.decoder).listen((data) {
        if (outBuffer.length < 16384) {
          outBuffer.write(data);
        }
        if (logFile != null) {
          unawaited(
            logFile
                .writeAsString(data, mode: FileMode.append)
                .catchError((_) => logFile),
          );
        }
      });
      spawnedProcess.stderr.transform(utf8.decoder).listen((data) {
        if (errBuffer.length < 16384) {
          errBuffer.write(data);
        }
        if (logFile != null) {
          unawaited(
            logFile
                .writeAsString(data, mode: FileMode.append)
                .catchError((_) => logFile),
          );
        }
      });
      spawnedProcess.exitCode.then((code) {
        if (identical(_coreProcess, spawnedProcess)) {
          _coreProcess = null;
          _stopTrafficMonitor();
          _notifyState(FlutterVpnServiceState.disconnected);
        }
      });

      final port = _savedConfig?.control_port ?? 9090;
      final secret = _savedConfig?.secret ?? "";
      bool ready = false;
      final stopwatch = Stopwatch()..start();

      while (stopwatch.elapsed < timeout) {
        if (_coreProcess == null || _cancelRequested) {
          break;
        }
        try {
          final client = HttpClient()
            ..connectionTimeout = const Duration(milliseconds: 200);
          final req = await client
              .getUrl(Uri.parse("http://127.0.0.1:$port/version"));
          if (secret.isNotEmpty) {
            req.headers.set('Authorization', 'Bearer $secret');
          }
          final resp = await req.close();
          if (resp.statusCode == 200) {
            ready = true;
            client.close();
            break;
          }
          client.close();
        } catch (_) {}
        await Future.delayed(const Duration(milliseconds: 100));
      }

      if (_cancelRequested) {
        await _stopInternal();
        _notifyState(FlutterVpnServiceState.disconnected);
        return VpnServiceWaitResult(
          type: VpnServiceWaitType.error,
          err: VpnServiceResultError(499, "操作已取消"),
        );
      }

      if (!ready) {
        final errorDetail = errBuffer.toString().trim().isNotEmpty
            ? errBuffer.toString().trim()
            : outBuffer.toString().trim();
        await _stopInternal();
        _notifyState(FlutterVpnServiceState.disconnected);
        return VpnServiceWaitResult(
          type: VpnServiceWaitType.error,
          err: VpnServiceResultError(
            500,
            errorDetail.isNotEmpty
                ? "核心启动失败: $errorDetail"
                : "等待核心启动超时 (端口 $port 无响应)",
          ),
        );
      }

      // Verify TUN mode initialization on Windows
      if (Platform.isWindows && (_savedConfig?.tun_mode ?? false)) {
        final logs = "${errBuffer.toString()}\n${outBuffer.toString()}";
        if (logs.contains("configure tun interface: Access is denied") ||
            logs.contains("Start TUN listening error")) {
          await _stopInternal();
          _notifyState(FlutterVpnServiceState.disconnected);
          return VpnServiceWaitResult(
            type: VpnServiceWaitType.error,
            err: VpnServiceResultError(
              403,
              "tunCreateAdapterFailedAdmin",
            ),
          );
        }
      }

      // Start Real-time Traffic Listener
      _startTrafficMonitor(port, secret);

      if (Platform.isAndroid) {
        try {
          const platform = MethodChannel('com.wmimo.app/native_helper');
          await platform.invokeMethod(
            'startVpnService',
            _buildAndroidVpnServiceArgs(),
          );
        } catch (_) {}
      }

      _notifyState(FlutterVpnServiceState.connected);
      return VpnServiceWaitResult(type: VpnServiceWaitType.done);
    } catch (e) {
      await _stopInternal();
      _notifyState(FlutterVpnServiceState.disconnected);
      return VpnServiceWaitResult(
        type: VpnServiceWaitType.error,
        err: VpnServiceResultError(500, "启动核心异常: $e"),
      );
    } finally {
      _isOperating = false;
    }
  }

  static Future<VpnServiceWaitResult> restart(Duration timeout) async {
    await stop();
    return await start(timeout);
  }

  static Future<void> stop() async {
    _cancelRequested = true;
    if (_isOperating) {
      await _stopInternal();
      _notifyState(FlutterVpnServiceState.disconnected);
      return;
    }
    _isOperating = true;
    _notifyState(FlutterVpnServiceState.disconnecting);
    try {
      await _stopInternal();
      _notifyState(FlutterVpnServiceState.disconnected);
    } finally {
      _isOperating = false;
    }
  }

  static Map<String, dynamic> _buildAndroidVpnServiceArgs({
    bool? perAppEnable,
    bool? perAppWhitelist,
    List<String>? perAppPackages,
  }) {
    final mtu = (_savedConfig?.tun_mtu ?? 1500).clamp(1280, 9000);
    return {
      'mixedPort': _savedConfig?.mixed_port ?? 7890,
      'mtu': mtu,
      'keepVpnOnTaskRemoved': _savedConfig?.keep_vpn_on_task_removed ?? true,
      'notificationContent': _savedConfig?.notification_content,
      'notificationDisconnect': _savedConfig?.notification_disconnect,
      'perAppEnable': perAppEnable ?? (_savedConfig?.per_app_enable ?? false),
      'perAppWhitelist':
          perAppWhitelist ?? (_savedConfig?.per_app_whitelist ?? false),
      'perAppPackages':
          perAppPackages ?? (_savedConfig?.per_app_packages ?? []),
    };
  }

  /// Updates Android VPN keep-alive preference on task removal.
  static Future<bool> updateVpnKeepAlive(bool keepAlive) async {
    if (_savedConfig != null) {
      _savedConfig!.keep_vpn_on_task_removed = keepAlive;
    }
    if (!Platform.isAndroid) return false;
    unawaited(syncAndroidNativeStartConfig());
    try {
      const platform = MethodChannel('com.wmimo.app/native_helper');
      final ok = await platform.invokeMethod<bool>('updateVpnKeepAlive', {
        'keepVpnOnTaskRemoved': keepAlive,
      });
      return ok ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Updates Android VPN per-app routing live without restarting the Mihomo core process.
  static Future<bool> updateAndroidPerApp({
    required bool enable,
    required bool whitelist,
    required List<String> packages,
  }) async {
    final cleaned = packages.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
    if (_savedConfig != null) {
      _savedConfig!.per_app_enable = enable;
      _savedConfig!.per_app_whitelist = whitelist;
      _savedConfig!.per_app_packages = cleaned;
    }
    if (Platform.isAndroid) {
      unawaited(syncAndroidNativeStartConfig());
    }
    final stateNow = await currentState;
    if (!Platform.isAndroid || stateNow != FlutterVpnServiceState.connected) {
      return false;
    }
    try {
      const platform = MethodChannel('com.wmimo.app/native_helper');
      await platform.invokeMethod(
        'startVpnService',
        _buildAndroidVpnServiceArgs(
          perAppEnable: enable,
          perAppWhitelist: whitelist,
          perAppPackages: cleaned,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setAlwaysOn(bool enable) async {}
  static Future<String?> setExcludeFromRecents(bool enable) async {
    if (!Platform.isAndroid) return null;
    try {
      const platform = MethodChannel('com.wmimo.app/native_helper');
      return await platform.invokeMethod<String>('setExcludeFromRecents', {
        'enable': enable,
      });
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> setSystemProxy(dynamic options) async {
    String host = "127.0.0.1";
    int port = 7890;
    final List<String> extraBypass = [];

    try {
      if (options != null) {
        if (options is Map) {
          host = options['host']?.toString() ?? host;
          final p = options['port'];
          if (p is int) {
            port = p;
          } else if (p != null) {
            port = int.tryParse(p.toString()) ?? port;
          }
          final rawBypass = options['bypassDomains'] ?? options['bypassDomain'];
          if (rawBypass is Iterable) {
            for (var item in rawBypass) {
              if (item != null) {
                final s = item.toString().trim();
                if (s.isNotEmpty) extraBypass.add(s);
              }
            }
          } else if (rawBypass is String && rawBypass.trim().isNotEmpty) {
            for (var item in rawBypass.split(RegExp(r'[;,]'))) {
              final s = item.trim();
              if (s.isNotEmpty) extraBypass.add(s);
            }
          }
        } else {
          try {
            host = options.host?.toString() ?? host;
          } catch (_) {}
          try {
            final p = options.port;
            if (p is int) {
              port = p;
            } else if (p != null) {
              port = int.tryParse(p.toString()) ?? port;
            }
          } catch (_) {}

          dynamic rawBypass;
          try {
            rawBypass = options.bypassDomains;
          } catch (_) {}
          if (rawBypass == null) {
            try {
              rawBypass = options.bypassDomain;
            } catch (_) {}
          }

          if (rawBypass is Iterable) {
            for (var item in rawBypass) {
              if (item != null) {
                final s = item.toString().trim();
                if (s.isNotEmpty) extraBypass.add(s);
              }
            }
          } else if (rawBypass is String && rawBypass.trim().isNotEmpty) {
            for (var item in rawBypass.split(RegExp(r'[;,]'))) {
              final s = item.trim();
              if (s.isNotEmpty) extraBypass.add(s);
            }
          }
        }
      }
    } catch (_) {}

    if (Platform.isWindows) {
      final defaultWindowsBypass = [
        "<local>",
        "localhost",
        "127.*",
        "10.*",
        "172.16.*",
        "172.17.*",
        "172.18.*",
        "172.19.*",
        "172.20.*",
        "172.21.*",
        "172.22.*",
        "172.23.*",
        "172.24.*",
        "172.25.*",
        "172.26.*",
        "172.27.*",
        "172.28.*",
        "172.29.*",
        "172.30.*",
        "172.31.*",
        "192.168.*",
      ];
      final allWindowsBypass = <String>{};
      allWindowsBypass.addAll(defaultWindowsBypass);
      for (var item in extraBypass) {
        if (item.isNotEmpty) {
          allWindowsBypass.add(item);
        }
      }
      final bypass = allWindowsBypass.join(";");

      try {
        await Process.run('reg', [
          'add',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
          '/v',
          'ProxyEnable',
          '/t',
          'REG_DWORD',
          '/d',
          '1',
          '/f'
        ]);
        await Process.run('reg', [
          'add',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
          '/v',
          'ProxyServer',
          '/t',
          'REG_SZ',
          '/d',
          '$host:$port',
          '/f'
        ]);
        await Process.run('reg', [
          'add',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
          '/v',
          'ProxyOverride',
          '/t',
          'REG_SZ',
          '/d',
          bypass,
          '/f'
        ]);
        _refreshWinINetSettings();
      } catch (_) {}
    } else if (Platform.isMacOS) {
      try {
        final services = await _getMacNetworkServices();
        final defaultMacBypass = [
          "localhost",
          "127.0.0.1",
          "192.168.0.0/16",
          "10.0.0.0/8",
          "172.16.0.0/12",
          "*.local",
        ];
        final allMacBypass = <String>{...defaultMacBypass, ...extraBypass}.toList();
        for (final service in services) {
          await Process.run('networksetup', ['-setwebproxy', service, host, '$port']);
          await Process.run('networksetup', ['-setsecurewebproxy', service, host, '$port']);
          await Process.run('networksetup', ['-setsocksfirewallproxy', service, host, '$port']);
          await Process.run('networksetup', ['-setproxybypassdomains', service, ...allMacBypass]);
          await Process.run('networksetup', ['-setwebproxystate', service, 'on']);
          await Process.run('networksetup', ['-setsecurewebproxystate', service, 'on']);
          await Process.run('networksetup', ['-setsocksfirewallproxystate', service, 'on']);
        }
      } catch (_) {}
    } else if (Platform.isLinux) {
      final defaultLinuxBypass = [
        'localhost',
        '127.0.0.0/8',
        '::1',
        '10.0.0.0/8',
        '192.168.0.0/16',
        '172.16.0.0/12',
      ];
      final allLinuxBypass = <String>{...defaultLinuxBypass, ...extraBypass}.toList();
      final linuxBypassGSettings = "[${allLinuxBypass.map((e) => "'${e.replaceAll("'", r"\'")}'").join(', ')}]";
      try {
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy', 'mode', 'manual']);
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy.http', 'host', host]);
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy.http', 'port', '$port']);
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy.https', 'host', host]);
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy.https', 'port', '$port']);
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy.socks', 'host', host]);
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy.socks', 'port', '$port']);
        await Process.run('gsettings', [
          'set',
          'org.gnome.system.proxy',
          'ignore-hosts',
          linuxBypassGSettings,
        ]);
      } catch (_) {}

      // KDE Plasma support
      try {
        final kwrite = (await Process.run('which', ['kwriteconfig6'])).exitCode == 0 ? 'kwriteconfig6' : 'kwriteconfig5';
        await Process.run(kwrite, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'ProxyType', '1']);
        await Process.run(kwrite, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'httpProxy', 'http://$host:$port']);
        await Process.run(kwrite, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'httpsProxy', 'http://$host:$port']);
        await Process.run(kwrite, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'socksProxy', 'socks5://$host:$port']);
        await Process.run(kwrite, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'NoProxyFor', allLinuxBypass.join(',')]);
        final qdbus = (await Process.run('which', ['qdbus6'])).exitCode == 0 ? 'qdbus6' : 'qdbus';
        await Process.run(qdbus, ['org.kde.kded6', '/kded', 'org.kde.kded6.reparseConfiguration', 'kioslaverc']);
        await Process.run(qdbus, ['org.kde.kded5', '/kded', 'org.kde.kded5.reparseConfiguration', 'kioslaverc']);
      } catch (_) {}

      // Inject into systemd user session environment so child terminals & sessions recognize proxy
      try {
        final bypassStr = allLinuxBypass.join(',');
        await Process.run('systemctl', [
          '--user',
          'import-environment',
          'http_proxy', 'https_proxy', 'all_proxy', 'no_proxy',
          'HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'NO_PROXY'
        ], environment: {
          'http_proxy': 'http://$host:$port',
          'https_proxy': 'http://$host:$port',
          'all_proxy': 'socks5://$host:$port',
          'no_proxy': bypassStr,
          'HTTP_PROXY': 'http://$host:$port',
          'HTTPS_PROXY': 'http://$host:$port',
          'ALL_PROXY': 'socks5://$host:$port',
          'NO_PROXY': bypassStr,
        });
      } catch (_) {}
    }
  }

  static Future<void> cleanSystemProxy() async {
    if (Platform.isWindows) {
      try {
        await Process.run('reg', [
          'add',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
          '/v',
          'ProxyEnable',
          '/t',
          'REG_DWORD',
          '/d',
          '0',
          '/f'
        ]);
        _refreshWinINetSettings();
      } catch (_) {}
    } else if (Platform.isMacOS) {
      try {
        final services = await _getMacNetworkServices();
        for (final service in services) {
          await Process.run('networksetup', ['-setwebproxystate', service, 'off']);
          await Process.run('networksetup', ['-setsecurewebproxystate', service, 'off']);
          await Process.run('networksetup', ['-setsocksfirewallproxystate', service, 'off']);
        }
      } catch (_) {}
    } else if (Platform.isLinux) {
      try {
        await Process.run('gsettings', ['set', 'org.gnome.system.proxy', 'mode', 'none']);
      } catch (_) {}
      try {
        final kwrite = (await Process.run('which', ['kwriteconfig6'])).exitCode == 0 ? 'kwriteconfig6' : 'kwriteconfig5';
        await Process.run(kwrite, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'ProxyType', '0']);
        final qdbus = (await Process.run('which', ['qdbus6'])).exitCode == 0 ? 'qdbus6' : 'qdbus';
        await Process.run(qdbus, ['org.kde.kded6', '/kded', 'org.kde.kded6.reparseConfiguration', 'kioslaverc']);
        await Process.run(qdbus, ['org.kde.kded5', '/kded', 'org.kde.kded5.reparseConfiguration', 'kioslaverc']);
      } catch (_) {}
      try {
        await Process.run('systemctl', [
          '--user',
          'unset-environment',
          'http_proxy', 'https_proxy', 'all_proxy', 'no_proxy',
          'HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'NO_PROXY'
        ]);
      } catch (_) {}
    }
  }

  static Future<bool> getSystemProxyEnable(dynamic options) async {
    if (Platform.isWindows) {
      try {
        final result = await Process.run('reg', [
          'query',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
          '/v',
          'ProxyEnable'
        ]);
        if (result.stdout != null && result.stdout.toString().contains('0x1')) {
          return true;
        }
      } catch (_) {}
    } else if (Platform.isMacOS) {
      try {
        final services = await _getMacNetworkServices();
        for (final service in services) {
          final res = await Process.run('networksetup', ['-getwebproxy', service]);
          if (res.stdout != null && res.stdout.toString().contains('Enabled: Yes')) {
            return true;
          }
        }
      } catch (_) {}
    } else if (Platform.isLinux) {
      try {
        final res = await Process.run('gsettings', ['get', 'org.gnome.system.proxy', 'mode']);
        if (res.stdout != null && res.stdout.toString().contains('manual')) {
          return true;
        }
      } catch (_) {}
      try {
        final kread = (await Process.run('which', ['kreadconfig6'])).exitCode == 0 ? 'kreadconfig6' : 'kreadconfig5';
        final res = await Process.run(kread, ['--file', 'kioslaverc', '--group', 'Proxy Settings', '--key', 'ProxyType']);
        if (res.stdout != null && res.stdout.toString().trim() == '1') {
          return true;
        }
      } catch (_) {}
      try {
        final envRes = await Process.run('systemctl', ['--user', 'show-environment']);
        if (envRes.stdout != null &&
            (envRes.stdout.toString().contains('http_proxy=') ||
                envRes.stdout.toString().contains('HTTP_PROXY='))) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  static Future<List<String>> _getMacNetworkServices() async {
    List<String> services = [];
    try {
      final res = await Process.run('networksetup', ['-listallnetworkservices']);
      if (res.exitCode == 0 && res.stdout != null) {
        final lines = res.stdout.toString().split('\n');
        for (var line in lines) {
          line = line.trim();
          if (line.isNotEmpty && !line.startsWith('*') && !line.contains('An asterisk')) {
            services.add(line);
          }
        }
      }
    } catch (_) {}
    if (services.isEmpty) {
      services = ['Wi-Fi', 'Ethernet'];
    }
    return services;
  }

  static Future<String> clashiApiConnections(bool full) async {
    final port = _savedConfig?.control_port ?? 9090;
    final secret = _savedConfig?.secret ?? "";
    try {
      final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 600);
      final req = await client.getUrl(Uri.parse("http://127.0.0.1:$port/connections"));
      if (secret.isNotEmpty) {
        req.headers.set('Authorization', 'Bearer $secret');
      }
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      client.close();
      return body;
    } catch (_) {
      return "{}";
    }
  }

  static Future<String> clashiApiTraffic() async {
    return jsonEncode({"up": _lastUp, "down": _lastDown});
  }

  static Future<void> autoStartCreate(
    dynamic name,
    dynamic exec, {
    dynamic processArgs,
    dynamic runElevated,
  }) async {
    final taskName = name.toString();
    final execPath = exec.toString();
    if (Platform.isWindows) {
      try {
        final cmd = processArgs != null && processArgs.toString().isNotEmpty
            ? '"$execPath" $processArgs'
            : '"$execPath"';
        await Process.run('reg', [
          'add',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
          '/v',
          taskName,
          '/t',
          'REG_SZ',
          '/d',
          cmd,
          '/f',
        ]);
      } catch (_) {}
    }
  }

  static Future<void> autoStartDelete(String name) async {
    if (Platform.isWindows) {
      try {
        await Process.run('reg', [
          'delete',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
          '/v',
          name,
          '/f',
        ]);
      } catch (_) {}
    }
  }

  static Future<bool> autoStartIsActive(String name) async {
    if (Platform.isWindows) {
      try {
        final res = await Process.run('reg', [
          'query',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
          '/v',
          name,
        ]);
        return res.exitCode == 0 && res.stdout.toString().contains(name);
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  static void onStateChanged(
      void Function(FlutterVpnServiceState, Map<String, String>) callback) {
    _listeners.add(callback);
  }
}
