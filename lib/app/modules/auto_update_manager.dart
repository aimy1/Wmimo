// ignore_for_file: empty_catches

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:wmimo/app/local_services/vpn_service.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/runtime/return_result.dart';
import 'package:wmimo/app/utils/app_distribution.dart';
import 'package:wmimo/app/utils/app_lifecycle_state_notify.dart';
import 'package:wmimo/app/utils/app_utils.dart';
import 'package:wmimo/app/utils/auto_update_utils.dart';
import 'package:wmimo/app/utils/crypto_utils.dart';
import 'package:wmimo/app/utils/download_utils.dart';
import 'package:wmimo/app/utils/error_reporter_utils.dart';
import 'package:wmimo/app/utils/file_utils.dart';
import 'package:wmimo/app/utils/install_referrer_utils.dart';
import 'package:wmimo/app/utils/log.dart';
import 'package:wmimo/app/utils/path_utils.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/app/utils/version_compare_utils.dart';
import 'package:libclash_vpn_service/state.dart';
import 'package:path/path.dart' as path;

enum AutoUpdateCheckStatus {
  hasNewVersion,
  alreadyLatest,
  error,
}

class AutoUpdateCheckResult {
  final AutoUpdateCheckStatus status;
  final String? errorMessage;
  final AutoUpdateCheckVersion versionCheck;

  AutoUpdateCheckResult({
    required this.status,
    this.errorMessage,
    required this.versionCheck,
  });
}

class AutoUpdateCheckVersion {
  String latestCheck = "";
  bool newVersion = false;
  String version = "";
  String url = "";

  String sha256 = "";
  Map<String, dynamic> toJson() => {
    'latest_check': latestCheck,
    'new_version': newVersion,
    "version": version,
    "url": url,
    "sha256": sha256,
  };
  void fromJson(Map<String, dynamic>? map) {
    if (map == null) {
      return;
    }
    latestCheck = map["latest_check"]?.toString() ?? "";
    newVersion = map["new_version"] == true;
    version = map["version"]?.toString() ?? "";
    url = map["url"]?.toString() ?? "";
    sha256 = map["sha256"]?.toString() ?? "";
  }

  static AutoUpdateCheckVersion fromJsonStatic(Map<String, dynamic>? map) {
    AutoUpdateCheckVersion config = AutoUpdateCheckVersion();
    config.fromJson(map);
    return config;
  }

  String getExtension() {
    if (url.isNotEmpty) {
      final cleanUrl = url.split('?').first.toLowerCase();
      if (cleanUrl.endsWith(".pkg.tar.zst")) {
        return ".pkg.tar.zst";
      }
      if (cleanUrl.endsWith(".tar.gz")) {
        return ".tar.gz";
      }
      if (cleanUrl.endsWith(".appimage")) {
        return ".AppImage";
      }
      if (cleanUrl.endsWith(".deb")) {
        return ".deb";
      }
      if (cleanUrl.endsWith(".rpm")) {
        return ".rpm";
      }
      if (cleanUrl.endsWith(".apk")) {
        return ".apk";
      }
      if (cleanUrl.endsWith(".dmg")) {
        return ".dmg";
      }
      if (cleanUrl.endsWith(".exe")) {
        return ".exe";
      }
      if (cleanUrl.endsWith(".zip")) {
        return ".zip";
      }
      final ext = path.extension(cleanUrl);
      if (ext.isNotEmpty) {
        return ext;
      }
    }
    final channelName = InstallReferrerUtils.getBuildChannelName();
    if (Platform.isAndroid) {
      return ".apk";
    } else if (Platform.isWindows) {
      return ".exe";
    } else if (Platform.isMacOS) {
      return ".dmg";
    } else if (Platform.isLinux) {
      final linuxType =
          PlatformUtils.getLinuxPackageType(channelName: channelName);
      if (linuxType == "pacman") {
        return ".pkg.tar.zst";
      } else if (linuxType == "rpm") {
        return ".rpm";
      } else if (linuxType == "appimage") {
        return ".AppImage";
      }
      return ".deb";
    }
    return "";
  }

  Future<String> getDownloadPath() async {
    String ext = getExtension();
    if (ext.isEmpty) {
      return "";
    }
    final newPath = path.join(await PathUtils.cacheDir(), version);
    return "$newPath$ext";
  }

  void clear() {
    latestCheck = "";
    newVersion = false;
    version = "";
    url = "";
    sha256 = "";
  }
}

class AutoUpdateManager {
  static final List<void Function()> onEventCheck = [];
  static Timer? _timerChecker;
  static bool _checking = false;
  static bool _downloading = false;
  static Duration _duration = const Duration(hours: 3);
  static DateTime? _lastCheck;
  static final AutoUpdateCheckVersion _versionCheck = AutoUpdateCheckVersion();

  static bool isSupport() {
    if (AppDistribution.isFdroid) {
      return false;
    }
    return Platform.isWindows ||
        Platform.isAndroid ||
        Platform.isMacOS ||
        Platform.isLinux;
  }

  static List<String> updateChannels() {
    return ["beta", "stable"];
  }

  static Future<void> init() async {
    if (AppDistribution.isFdroid) {
      _versionCheck.clear();
      return;
    }
    await load();
    String version = AppUtils.getBuildinVersion();

    if (VersionCompareUtils.compareVersion(version, _versionCheck.version) >=
        0) {
      if (_versionCheck.version.isNotEmpty) {
        if (isSupport()) {
          String downloadPath = await _versionCheck.getDownloadPath();
          if (downloadPath.isNotEmpty) {
            Future.delayed(const Duration(seconds: 10), () async {
              await FileUtils.deletePath(downloadPath);
            });
          }
        }
      }

      _versionCheck.clear();

      save();
    }
    if (!VPNService.onEventStateChanged.contains(_onVpnStateChanged)) {
      VPNService.onEventStateChanged.add(_onVpnStateChanged);
    }
    AppLifecycleStateNofity.onStateResumed(null, () {
      Future.delayed(const Duration(seconds: 3), () async {
        _check();
      });
    });
    Future.delayed(const Duration(seconds: 3), () async {
      _check();
    });

    _timerChecker = Timer.periodic(
      PlatformUtils.isPC()
          ? const Duration(minutes: 30)
          : const Duration(hours: 4),
      (timer) {
        _check();
      },
    );
  }

  static void _onVpnStateChanged(
    FlutterVpnServiceState state,
    Map<String, String> params,
  ) {
    if (state == FlutterVpnServiceState.connected) {
      Future.delayed(const Duration(seconds: 3), () async {
        _check();
      });
    }
  }

  static Future<void> uninit() async {
    VPNService.onEventStateChanged.remove(_onVpnStateChanged);
    _timerChecker?.cancel();
    _timerChecker = null;
  }

  static void updateChannelChanged() {
    _versionCheck.clear();
    _check();
  }

  static bool isDownloading() {
    return _downloading;
  }

  static Completer<AutoUpdateCheckResult>? _activeCheckCompleter;

  static Future<AutoUpdateCheckResult> check({bool force = false}) async {
    if (AppDistribution.isFdroid) {
      _versionCheck.clear();
      return AutoUpdateCheckResult(
        status: AutoUpdateCheckStatus.alreadyLatest,
        versionCheck: _versionCheck,
      );
    }
    if (_checking && _activeCheckCompleter != null) {
      return _activeCheckCompleter!.future;
    }
    if (force) {
      _versionCheck.latestCheck = "";
    }
    return await _check(manual: force);
  }

  static AutoUpdateCheckVersion getVersionCheck() {
    return _versionCheck;
  }

  static Future<void> load() async {
    String filePath = await PathUtils.autoUpdateFilePath();
    var file = File(filePath);
    bool exists = await file.exists();
    if (!exists) {
      return;
    }
    try {
      String content = await file.readAsString();
      if (content.isNotEmpty) {
        var config = jsonDecode(content);
        _versionCheck.fromJson(config);
        if (Platform.isLinux && _versionCheck.url.isNotEmpty) {
          final expectedType = PlatformUtils.getLinuxPackageType();
          final urlLower = _versionCheck.url.toLowerCase();
          final isMismatched = (expectedType == "pacman" &&
                  !urlLower.contains(".pkg.tar.zst") &&
                  !urlLower.contains(".pacman")) ||
              (expectedType == "deb" && !urlLower.contains(".deb")) ||
              (expectedType == "rpm" && !urlLower.contains(".rpm"));
          if (isMismatched) {
            String oldPath = await _versionCheck.getDownloadPath();
            if (oldPath.isNotEmpty) {
              await FileUtils.deletePath(oldPath);
            }
            _versionCheck.clear();
            await save();
          }
        }
      }
    } catch (err) {}
  }

  static Future<void> save() async {
    String filePath = await PathUtils.autoUpdateFilePath();
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    String content = encoder.convert(_versionCheck.toJson());
    try {
      await File(filePath).writeAsString(content, flush: true);
      if (!await FileUtils.validJsonFile(filePath)) {
        await File(filePath).writeAsString(content, flush: true);
      }
    } catch (err) {
      ErrorReporterUtils.tryReportNoSpace(err.toString());
    }
  }

  static Future<String?> checkReplace() async {
    if (!isSupport()) {
      return null;
    }
    if (_versionCheck.version.isEmpty) {
      return null;
    }
    String version = AppUtils.getBuildinVersion();
    String downloadPath = await _versionCheck.getDownloadPath();
    if (downloadPath.isEmpty) {
      return null;
    }
    if (VersionCompareUtils.compareVersion(version, _versionCheck.version) <
        0) {
      var file = File(downloadPath);
      bool exist = await file.exists();
      if (exist) {
        await _sanitizeMacOSInstaller(downloadPath);
        return downloadPath;
      }
    }

    return null;
  }

  static Future<bool> download({bool force = false}) async {
    if (!force && !SettingManager.getConfig().autoDownloadUpdatePkg) {
      return false;
    }
    if (!isSupport()) {
      return false;
    }
    if (PathUtils.portableMode()) {
      return false;
    }
    if (_versionCheck.version.isEmpty || _versionCheck.url.isEmpty) {
      return false;
    }
    if (_downloading) {
      return false;
    }
    List<int?> ports = await VPNService.getPortsByPrefer(true);
    String version = AppUtils.getBuildinVersion();
    if (VersionCompareUtils.compareVersion(version, _versionCheck.version) <
        0) {
      String downloadPath = await _versionCheck.getDownloadPath();
      if (downloadPath.isEmpty) {
        return false;
      }
      if (await File(downloadPath).exists()) {
        return true;
      }
      String dir = await PathUtils.cacheDir();
      final ext = _versionCheck.getExtension();
      if (ext.isEmpty) {
        return false;
      }
      var files = FileUtils.recursionFile(dir, extensionFilter: {ext});
      for (var file in files) {
        final filename = path.basename(file).toLowerCase();
        if (filename.contains("wmimo") ||
            filename.startsWith("1.") ||
            filename.startsWith("2.")) {
          await FileUtils.deletePath(file);
        }
      }
      Uri? uri = Uri.tryParse(_versionCheck.url);
      if (uri == null || (!uri.isScheme("https") && !uri.isScheme("file"))) {
        return false;
      }
      _downloading = true;
      try {
        late ReturnResult<HttpHeaders> result;
        for (var port in ports) {
          result = await DownloadUtils.downloadWithPort(
            uri,
            downloadPath,
            null,
            false,
            port,
          );
          if (result.error == null) {
            break;
          }
        }

        if (result.error != null) {
          if (result.error!.message.contains("404")) {
            _versionCheck.newVersion = false;
            _versionCheck.version = "";
            _versionCheck.url = "";
            _versionCheck.sha256 = "";

            save();
          }
          return false;
        }
        if (_versionCheck.sha256.isNotEmpty) {
          final hash = await CryptoUtils.getFileSha256(downloadPath);
          if (hash == null ||
              _versionCheck.sha256.trim().toLowerCase() !=
                  hash.trim().toLowerCase()) {
            await FileUtils.deletePath(downloadPath);
            return false;
          }
          await _sanitizeMacOSInstaller(downloadPath);
        }
        Future.delayed(const Duration(milliseconds: 300), () async {
          for (var callback in onEventCheck) {
            callback();
          }
        });
        return true;
      } finally {
        _downloading = false;
      }
    }
    return false;
  }

  static Future<void> _sanitizeMacOSInstaller(String downloadPath) async {
    if (!Platform.isMacOS || downloadPath.isEmpty) {
      return;
    }
    final file = File(downloadPath);
    if (!await file.exists()) {
      return;
    }
    try {
      final clearResult = await Process.run("xattr", ["-c", downloadPath]);
      if (clearResult.exitCode == 0) {
        return;
      }
      Log.w(
        "AutoUpdateManager._sanitizeMacOSInstaller xattr -c failed, path=$downloadPath, exitCode=${clearResult.exitCode}, stderr=${clearResult.stderr.toString().trim()}",
      );

      final delQuarantine = await Process.run("xattr", [
        "-d",
        "com.apple.quarantine",
        downloadPath,
      ]);
      final delProvenance = await Process.run("xattr", [
        "-d",
        "com.apple.provenance",
        downloadPath,
      ]);
      if (delQuarantine.exitCode != 0 && delProvenance.exitCode != 0) {
        Log.w(
          "AutoUpdateManager._sanitizeMacOSInstaller fallback failed, path=$downloadPath, quarantineExit=${delQuarantine.exitCode}, provenanceExit=${delProvenance.exitCode}",
        );
      }
    } catch (err) {
      Log.w(
        "AutoUpdateManager._sanitizeMacOSInstaller exception ${err.toString()}",
      );
    }
  }

  static Future<AutoUpdateCheckResult> _check({bool manual = false}) async {
    if (AppDistribution.isFdroid) {
      _versionCheck.clear();
      return AutoUpdateCheckResult(
        status: AutoUpdateCheckStatus.alreadyLatest,
        versionCheck: _versionCheck,
      );
    }
    if (_checking && _activeCheckCompleter != null) {
      return _activeCheckCompleter!.future;
    }

    final completer = Completer<AutoUpdateCheckResult>();
    _activeCheckCompleter = completer;
    _checking = true;

    try {
      var last = DateTime.tryParse(_versionCheck.latestCheck);
      DateTime now = DateTime.now();
      if (last != null && !manual) {
        Duration dur = now.difference(last);
        if (dur.inSeconds < _duration.inSeconds) {
          await download();
          final res = AutoUpdateCheckResult(
            status: _versionCheck.newVersion
                ? AutoUpdateCheckStatus.hasNewVersion
                : AutoUpdateCheckStatus.alreadyLatest,
            versionCheck: _versionCheck,
          );
          if (!completer.isCompleted) completer.complete(res);
          return res;
        }
      }
      var autoUpdateChannel = SettingManager.getConfig().autoUpdateChannel;
      if (!updateChannels().contains(autoUpdateChannel)) {
        autoUpdateChannel = "stable";
      }
      _versionCheck.latestCheck = now.toString();
      bool body =
          _lastCheck == null ||
          DateTime.now().difference(_lastCheck!).inHours > 12;
      ReturnResult<List<AutoupdateItem>> items =
          await AutoupdateUtils.getAutoupdate(body);
      _lastCheck = DateTime.now();
      if (items.error != null) {
        _duration = const Duration(minutes: 10);
        save();
        final res = AutoUpdateCheckResult(
          status: AutoUpdateCheckStatus.error,
          errorMessage: items.error!.message,
          versionCheck: _versionCheck,
        );
        if (!completer.isCompleted) completer.complete(res);
        return res;
      }
      _duration = const Duration(hours: 3);
      if (items.data != null && items.data!.isNotEmpty) {
        final abis = VPNService.getABIs();

        String channel = await InstallReferrerUtils.getString();
        String version = AppUtils.getBuildinVersion();

        _versionCheck.newVersion = false;
        _versionCheck.version = "";
        _versionCheck.url = "";
        _versionCheck.sha256 = "";

        AutoupdateItem? matchedItem;
        for (var item in items.data!) {
          if (item.platform != Platform.operatingSystem) {
            continue;
          }
          if (!item.updateChannel.contains(autoUpdateChannel)) {
            continue;
          }
          if (item.version.isEmpty || item.url.isEmpty) {
            continue;
          }
          if (abis.isNotEmpty && item.abis.isNotEmpty) {
            bool hasAbi = false;
            for (var abi in abis) {
              abi = abi.trim();
              if (abi.isEmpty ||
                  item.abis.contains("*") ||
                  item.abis.contains(abi)) {
                hasAbi = true;
                break;
              }
            }
            if (!hasAbi) {
              continue;
            }
          }

          if (item.channels.contains("*") || item.channels.contains(channel)) {
            matchedItem = item;
            break;
          }
        }

        if (matchedItem == null && Platform.isLinux) {
          for (var item in items.data!) {
            if (item.platform != "linux" ||
                !item.updateChannel.contains(autoUpdateChannel)) {
              continue;
            }
            if (item.channels.contains("appimage")) {
              matchedItem = item;
              break;
            }
          }
        }

        if (matchedItem != null) {
          if (VersionCompareUtils.compareVersion(version, matchedItem.version) <
              0) {
            _versionCheck.newVersion = true;
            _versionCheck.version = matchedItem.version;
            _versionCheck.url = matchedItem.url;
            _versionCheck.sha256 = matchedItem.sha256;
          }
        }

        Future.delayed(const Duration(milliseconds: 300), () async {
          for (var callback in onEventCheck) {
            callback();
          }
        });
        save();
        await download();
      }

      final res = AutoUpdateCheckResult(
        status: _versionCheck.newVersion
            ? AutoUpdateCheckStatus.hasNewVersion
            : AutoUpdateCheckStatus.alreadyLatest,
        versionCheck: _versionCheck,
      );
      if (!completer.isCompleted) completer.complete(res);
      return res;
    } catch (err) {
      Log.w("AutoUpdateManager._check exception ${err.toString()}");
      final res = AutoUpdateCheckResult(
        status: AutoUpdateCheckStatus.error,
        errorMessage: err.toString(),
        versionCheck: _versionCheck,
      );
      if (!completer.isCompleted) completer.complete(res);
      return res;
    } finally {
      _checking = false;
      if (identical(_activeCheckCompleter, completer)) {
        _activeCheckCompleter = null;
      }
    }
  }
}
