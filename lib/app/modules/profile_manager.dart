// ignore_for_file: empty_catches

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:board_service/crypto.dart';
import 'package:wmimo/app/local_services/vpn_service.dart';
import 'package:wmimo/app/modules/board_provider_manager.dart';
import 'package:wmimo/app/modules/chain_proxy_manager.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/runtime/return_result.dart';
import 'package:wmimo/app/utils/app_lifecycle_state_notify.dart';
import 'package:wmimo/app/utils/app_utils.dart';
import 'package:wmimo/app/utils/convert_utils.dart';
import 'package:wmimo/app/utils/date_time_utils.dart';
import 'package:wmimo/app/utils/did.dart';
import 'package:wmimo/app/utils/download_utils.dart';
import 'package:wmimo/app/utils/file_utils.dart';
import 'package:wmimo/app/utils/http_utils.dart';
import 'package:wmimo/app/utils/hwid_utils.dart';
import 'package:wmimo/app/utils/log.dart';
import 'package:wmimo/app/utils/path_utils.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/app/utils/profile_decrypt_utils.dart';
import 'package:intl/intl.dart';

import 'package:libclash_vpn_service/state.dart';
import 'package:path/path.dart' as path;
import 'package:tuple/tuple.dart';
import 'package:wmimo/app/utils/proxy_node_loader.dart';
import 'package:wmimo/app/utils/profile_merger.dart';
import 'package:wmimo/app/utils/subscription_converter.dart';

const int kRemarkMaxLength = 32;

class ProfileSettingProxyGroup {
  List<String> proxies = [];
  Map<String, dynamic> toJson() => {'proxies': proxies};
  void fromJson(Map<String, dynamic>? map) {
    if (map == null) {
      return;
    }
    proxies = List<String>.from(map['proxies'] ?? []);
  }

  ProfileSettingProxyGroup clone() {
    ProfileSettingProxyGroup ps = ProfileSettingProxyGroup();
    ps.proxies = proxies.toList();
    return ps;
  }
}

class ProfileProxyProviderPrivate {
  static Tuple3<String, String, dynamic> getProviderProxyUrlAndBody({
    required String app,
    required String version,
    required String did,
    required String boardProviderId,
    required String url,
    required String userAgent,
    required Map<String, String> xhwidHeaders,
  }) {
    return Tuple3(url, "", "");
  }
}

class ProfileSetting {
  ProfileSetting({
    this.id = "",
    this.remark = "",
    this.updateInterval,
    this.updateIntervalByProfile,
    this.updateIntervalPreferByProfile = false,
    this.update,
    this.updateFailed,
    this.url = "",
    this.xhwid = false,
    this.decryptPassword = "",
    this.userAgent = "",
    this.patch = "",
    this.boardProviderId = "",
  });
  String id = "";
  String remark = "";
  String patch = "";
  Duration? updateInterval;
  Duration? updateIntervalByProfile;
  bool updateIntervalPreferByProfile = false;
  DateTime? update;
  DateTime? updateFailed;
  String url;
  String userAgent;
  bool xhwid = false;
  String decryptPassword = "";
  num upload = 0;
  num download = 0;
  num total = 0;
  String expire = "";
  String boardProviderId = "";

  bool overwriteProxyGroups = false;
  bool overwriteRules = false;
  Map<String, ProfileSettingProxyGroup> proxyGroups = {};
  Map<String, String> rules = {};
  Map<String, String> rulesForProxyGroups = {};
  bool appendApplePushRules = false;
  List<String> mergedSourceIds = [];
  String mergedRuleSourceId = "";

  Map<String, dynamic> toJson() => {
    'id': id,
    'remark': remark,
    'patch': patch,
    'update_interval': updateInterval?.inSeconds,
    'update_interval_by_profile': updateIntervalByProfile?.inSeconds,
    'update_interval_prefer_by_profile': updateIntervalPreferByProfile,
    'update': update.toString(),
    'url': url,
    'user_agent': userAgent,
    'xhwid': xhwid,
    'decrypt_password': Crypto.encrypt(decryptPassword),
    'upload': upload,
    'download': download,
    'total': total,
    'expire': expire,
    'board_provider_id': boardProviderId,
    'overwrite_rules': overwriteRules,
    'overwrite_proxy_groups': overwriteProxyGroups,
    'proxy_groups': proxyGroups,
    'rules': rules,
    'rules_for_proxy_groups': rulesForProxyGroups,
    'append_apple_push_rules': appendApplePushRules,
    if (mergedSourceIds.isNotEmpty) 'merged_source_ids': mergedSourceIds,
    if (mergedRuleSourceId.isNotEmpty)
      'merged_rule_source_id': mergedRuleSourceId,
  };
  void fromJson(Map<String, dynamic>? map) {
    if (map == null) {
      return;
    }

    id = map['id'] ?? '';
    remark = map['remark'] ?? '';
    patch = map['patch'] ?? '';

    var updateIntervalTime = map['update_interval'];
    if (updateIntervalTime is int) {
      if (updateIntervalTime < 60) {
        updateIntervalTime = 24 * 60;
      }
      updateInterval = Duration(seconds: updateIntervalTime);
    }
    var updateIntervalByProfileTime = map['update_interval_by_profile'];
    if (updateIntervalByProfileTime is int) {
      if (updateIntervalByProfileTime < 3600) {
        updateIntervalByProfileTime = 3600;
      }
      updateIntervalByProfile = Duration(seconds: updateIntervalByProfileTime);
    }
    updateIntervalPreferByProfile =
        map['update_interval_prefer_by_profile'] ?? false;
    final updateTime = map['update'];
    if (updateTime is String) {
      update = DateTime.tryParse(updateTime);
    }
    url = map['url'] ?? '';
    userAgent = map['user_agent'] ?? '';
    xhwid = map['xhwid'] ?? false;
    decryptPassword = Crypto.decrypt(map['decrypt_password'] ?? '');
    upload = map['upload'] ?? 0;
    download = map['download'] ?? 0;
    total = map['total'] ?? 0;
    expire = map['expire'] ?? "";
    boardProviderId = map['board_provider_id'] ?? "";
    overwriteProxyGroups = map['overwrite_proxy_groups'] ?? false;
    overwriteRules = map['overwrite_rules'] ?? false;
    final pgs = map["proxy_groups"];
    if (pgs is Map) {
      pgs.forEach((key, value) {
        ProfileSettingProxyGroup pg = ProfileSettingProxyGroup();
        pg.fromJson(value);
        proxyGroups[key] = pg;
      });
    }
    rules = ConvertUtils.convertMap(map["rules"]) ?? {};
    rules.removeWhere((key, value) {
      return key.isEmpty || value.isEmpty;
    });
    rulesForProxyGroups =
        ConvertUtils.convertMap(map["rules_for_proxy_groups"]) ?? {};
    rulesForProxyGroups.removeWhere((key, value) {
      return key.isEmpty || value.isEmpty;
    });
    appendApplePushRules = map['append_apple_push_rules'] ?? false;
    mergedSourceIds =
        ConvertUtils.getListStringFromDynamic(
          map['merged_source_ids'],
          true,
          [],
        ) ??
        [];
    mergedRuleSourceId = map['merged_rule_source_id'] ?? '';
  }

  bool isMerged() {
    return mergedSourceIds.isNotEmpty;
  }

  String getType() {
    if (isMerged()) {
      return "Merged";
    }
    if (url.isNotEmpty) {
      return "URL";
    }
    return "Local";
  }

  bool isRemote() {
    return url.isNotEmpty && !isMerged();
  }

  String getShowName() {
    if (remark.trim().isNotEmpty) {
      return remark.trim();
    }
    if (url.isNotEmpty) {
      final smart = ProfileManager.extractSmartRemark(url);
      if (smart.isNotEmpty && !smart.startsWith("Sub-")) {
        return smart;
      }
    }
    return id.replaceAll('.yaml', '').replaceAll('.json', '').replaceAll('.conf', '');
  }

  void updateSubscriptionTraffic(HttpHeaders? header) {
    if (header == null) {
      return;
    }
    //subscription-userinfo: upload=9579993656; download=92563554739; total=2684354560000; expire=1695781320
    List<String>? subscription = header["subscription-userinfo"];
    if (subscription == null || subscription.isEmpty) {
      return;
    }
    List<String> items = subscription[0].split(';');
    if (items.isEmpty) {
      return;
    }

    for (var item in items) {
      List<String> subitems = item.split('=');
      if (subitems.length != 2) {
        continue;
      }
      String key = subitems[0].trim();
      num? value = num.tryParse(subitems[1].trim());
      if (value == null) {
        continue;
      }

      switch (key) {
        case "upload":
          upload = value;
          break;
        case "download":
          download = value;
          break;
        case "total":
          total = value;
          break;
        case "expire":
          if (value > 0) {
            expire =
                DateTimeUtils.millisecondSecondsToDate((value * 1000).toInt()) ??
                "";
          } else {
            expire = "";
          }
          break;
      }
    }
  }

  Tuple2<bool, String> getExpireTime(String languageTag) {
    bool expiring = false;
    String expireTime = expire;
    if (expireTime.startsWith('1970-')) {
      return const Tuple2(false, "");
    }
    if (expireTime.isNotEmpty) {
      DateTime? date = DateTime.tryParse(expireTime);
      if (date != null) {
        try {
          var dif = date.difference(DateTime.now());
          if (dif.inDays <= 14) {
            expiring = true;
          }
          if (languageTag.isNotEmpty) {
            expireTime = DateFormat.yMd(languageTag).format(date);
          }
        } catch (e) {}
      }
    }

    return Tuple2(expiring, expireTime);
  }

  ProfileSetting clone() {
    ProfileSetting ps = ProfileSetting();
    ps.id = id;
    ps.remark = remark;
    ps.patch = patch;
    ps.updateInterval = updateInterval;
    ps.updateIntervalByProfile = updateIntervalByProfile;
    ps.updateIntervalPreferByProfile = updateIntervalPreferByProfile;
    ps.update = update;
    ps.updateFailed = updateFailed;
    ps.url = url;
    ps.userAgent = userAgent;
    ps.xhwid = xhwid;
    ps.decryptPassword = decryptPassword;
    ps.upload = upload;
    ps.download = download;
    ps.total = total;
    ps.expire = expire;
    ps.boardProviderId = boardProviderId;
    ps.overwriteProxyGroups = overwriteProxyGroups;
    ps.overwriteRules = overwriteRules;
    proxyGroups.forEach((key, value) {
      ps.proxyGroups[key] = value.clone();
    });
    rules.forEach((key, value) {
      ps.rules[key] = value;
    });
    rulesForProxyGroups.forEach((key, value) {
      ps.rulesForProxyGroups[key] = value;
    });
    ps.appendApplePushRules = appendApplePushRules;
    ps.mergedSourceIds = mergedSourceIds.toList();
    ps.mergedRuleSourceId = mergedRuleSourceId;
    return ps;
  }
}

class ProfileConfig {
  String _currentId = "";
  List<ProfileSetting> profiles = [];

  Map<String, dynamic> toJson() => {
    'current_id': _currentId,
    'profiles': profiles,
  };

  void fromJson(Map<String, dynamic>? map) {
    if (map == null) {
      return;
    }
    _currentId = map['current_id'] ?? '';
    final p = map['profiles'];
    profiles.clear();
    if (p is List) {
      for (var value in p) {
        ProfileSetting ps = ProfileSetting();
        try {
          ps.fromJson(value);
          profiles.add(ps);
        } catch (err) {
          Log.w("ProfileConfig.fromJson exception ${err.toString()} ");
        }
      }
    }
  }
}

class ProfileManager {
  static const String yamlExtension = "yaml";
  static const String urlComment = "#url:";
  static final ProfileConfig _config = ProfileConfig();

  static final List<void Function(String)> onEventCurrentChanged = [];
  static final List<void Function(String)> onEventAdd = [];
  static final List<void Function(String)> onEventRemove = [];
  static final List<void Function(String, bool)> onEventUpdate = [];
  static final Set<String> updating = {};
  static Timer? _timerChecker;
  static bool _saving = false;
  static Future<void>? _loadingFuture;
  static bool _tickerUpdating = false;

  static void _onVpnStateChanged(
    FlutterVpnServiceState state,
    Map<String, String> params,
  ) {
    if (state == FlutterVpnServiceState.connected) {
      Future.delayed(const Duration(seconds: 3), () async {
        updateByTicker();
      });
    }
  }

  static Future<void> init() async {
    await load();
    if (!VPNService.onEventStateChanged.contains(_onVpnStateChanged)) {
      VPNService.onEventStateChanged.add(_onVpnStateChanged);
    }
    AppLifecycleStateNofity.onStateResumed(null, () {
      Future.delayed(const Duration(seconds: 3), () async {
        updateByTicker();
      });
    });
    Future.delayed(const Duration(seconds: 30), () async {
      updateByTicker();
    });
    if (PlatformUtils.isPC()) {
      _timerChecker = Timer.periodic(const Duration(minutes: 30), (timer) {
        updateByTicker();
      });
    }
  }

  static Future<void> uninit() async {
    VPNService.onEventStateChanged.remove(_onVpnStateChanged);
    _timerChecker?.cancel();
    _timerChecker = null;
  }

  static Future<void> reload() async {
    final dir = await PathUtils.profilesDir();
    List<String> ids = [];
    List<String> idsToDelete = [];
    for (var profile in _config.profiles) {
      ids.add(profile.id);
    }
    _config._currentId = "";
    _config.profiles = [];
    await load();
    for (var id in ids) {
      int index = _config.profiles.indexWhere((value) {
        return value.id == id;
      });
      if (index < 0) {
        idsToDelete.add(id);
      }
    }
    for (var id in idsToDelete) {
      final filePath = path.join(dir, id);
      await FileUtils.deletePath(filePath);
    }
    for (var event in onEventCurrentChanged) {
      event(_config._currentId);
    }
  }

  static Future<void> save() async {
    if (_saving) {
      return;
    }
    _saving = true;
    String filePath = await PathUtils.profilesConfigFilePath();
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    String content = encoder.convert(_config);
    try {
      await File(filePath).writeAsString(content, flush: true);
    } catch (err) {
      Log.w("ProfileManager.save exception  $filePath ${err.toString()}");
    }
    _saving = false;
  }

  static Future<void> load() async {
    if (_loadingFuture != null) {
      return await _loadingFuture!;
    }
    final future = _loadInternal();
    _loadingFuture = future;
    try {
      await future;
    } finally {
      _loadingFuture = null;
    }
  }

  static Future<void> _loadInternal() async {
    String filePath = await PathUtils.profilesConfigFilePath();
    var file = File(filePath);
    bool exists = await file.exists();
    final tempConfig = ProfileConfig();
    if (exists) {
      try {
        String content = await file.readAsString();
        if (content.isNotEmpty) {
          var config = jsonDecode(content);
          tempConfig.fromJson(config);
        }
      } catch (err) {
        Log.w("ProfileManager.load exception ${err.toString()} ");
      }
    } else {
      await save();
    }

    Map<String, String?> existProfiles = {};
    String dir = await PathUtils.profilesDir();
    var files = FileUtils.recursionFile(
      dir,
      extensionFilter: {".yaml", ".yml"},
    );
    for (var file in files) {
      String? line = await FileUtils.readLastLineStartWith(file, urlComment);
      existProfiles[path.basename(file)] = line
          ?.substring(urlComment.length)
          .trim();
    }
    for (int i = 0; i < tempConfig.profiles.length; ++i) {
      if (!existProfiles.containsKey(tempConfig.profiles[i].id) &&
          !tempConfig.profiles[i].isRemote()) {
        tempConfig.profiles.removeAt(i);
        --i;
      }
    }
    existProfiles.forEach((key, existValue) {
      int index = tempConfig.profiles.indexWhere((value) {
        return value.id == key;
      });
      if (index < 0) {
        tempConfig.profiles.add(ProfileSetting(id: key, url: existValue ?? ""));
      }
    });

    if (tempConfig._currentId.isNotEmpty) {
      int index = tempConfig.profiles.indexWhere((value) {
        return value.id == tempConfig._currentId;
      });

      if (index < 0) {
        tempConfig._currentId = "";
      }
    }
    if (tempConfig._currentId.isEmpty && tempConfig.profiles.isNotEmpty) {
      tempConfig._currentId = tempConfig.profiles.first.id;
    }

    _config._currentId = tempConfig._currentId;
    _config.profiles = tempConfig.profiles;
  }

  static ProfileSetting? getCurrent() {
    if (_config._currentId.isNotEmpty) {
      int index = _config.profiles.indexWhere((value) {
        return value.id == _config._currentId;
      });
      if (index >= 0) {
        return _config.profiles[index];
      }
    }
    if (_config.profiles.isNotEmpty) {
      _config._currentId = _config.profiles.first.id;
      return _config.profiles.first;
    }
    return null;
  }

  static Future<ReturnResultError?> prepare(ProfileSetting profile) async {
    String dir = await PathUtils.profilesDir();
    final filePath = path.join(dir, profile.id);
    try {
      if (profile.isMerged()) {
        for (final srcId in profile.mergedSourceIds) {
          final src = getProfile(srcId);
          if (src != null && !src.isMerged() && src.isRemote()) {
            final srcFile = File(path.join(dir, src.id));
            if (!await srcFile.exists()) {
              await update(src.id);
            }
          }
        }
        bool needsRebuild = !await File(filePath).exists();
        if (!needsRebuild) {
          final mergedStat = await File(filePath).stat();
          for (final srcId in profile.mergedSourceIds) {
            final srcFile = File(path.join(dir, srcId));
            if (await srcFile.exists()) {
              final srcStat = await srcFile.stat();
              if (srcStat.modified.isAfter(mergedStat.modified)) {
                needsRebuild = true;
                break;
              }
            }
          }
        }
        if (needsRebuild) {
          final mergeErr = await _rebuildMergedProfileFile(profile);
          if (mergeErr != null) {
            return mergeErr;
          }
          await save();
        }
        await ChainProxyManager.applyToProfile(filePath);
        return await validFileContentFormat(filePath);
      }
      if (!await File(filePath).exists()) {
        if (profile.isRemote()) {
          return await update(profile.id);
        }
        return ReturnResultError("file not exist: $filePath");
      }
      await ProxyNodeLoader.ensureProfileHasProxyGroups(filePath);
      await ChainProxyManager.applyToProfile(filePath);
      return await validFileContentFormat(filePath);
    } catch (err) {
      return ReturnResultError(err.toString());
    }
  }

  static void setCurrent(String id, {bool force = false}) {
    if (!force && _config._currentId == id) {
      return;
    }
    int index = _config.profiles.indexWhere((value) {
      return value.id == id;
    });
    if (index < 0) {
      return;
    }
    _config._currentId = id;
    for (var event in onEventCurrentChanged) {
      event(id);
    }
    save();
  }

  static void removePatch(String patch) {
    for (var profile in _config.profiles) {
      if (profile.patch == patch) {
        profile.patch = "";
      }
    }
  }

  static List<ProfileSetting> getProfiles() {
    return _config.profiles;
  }

  static String extractSmartRemark(String input) {
    var raw = input.trim();
    if (raw.isEmpty) {
      return "";
    }

    // 1. Clash / Scheme URLs (clash://install-config?url=...&name=...)
    if (raw.startsWith("clash://") ||
        raw.startsWith("clashmeta://") ||
        raw.startsWith("wmimo://") ||
        raw.startsWith("sing-box://")) {
      try {
        final qIndex = raw.indexOf('?');
        if (qIndex != -1) {
          final queryStr = raw.substring(qIndex + 1);
          final params = Uri.splitQueryString(queryStr);
          final nameParam = params["name"] ?? params["title"] ?? params["remark"];
          if (nameParam != null && nameParam.trim().isNotEmpty) {
            String decodedName;
            try {
              decodedName = Uri.decodeComponent(nameParam.trim());
            } catch (_) {
              decodedName = nameParam.trim();
            }
            if (decodedName.trim().isNotEmpty) {
              final res = decodedName.trim();
              return res.length > kRemarkMaxLength
                  ? res.substring(0, kRemarkMaxLength)
                  : res;
            }
          }
          var innerUrl = params["url"];
          if (innerUrl != null && innerUrl.isNotEmpty) {
            try {
              raw = Uri.decodeComponent(innerUrl.trim());
            } catch (_) {
              raw = innerUrl.trim();
            }
          }
        }
      } catch (_) {}
    }

    // 2. HTTP / HTTPS URLs
    if (raw.startsWith("http://") || raw.startsWith("https://")) {
      try {
        // P1: Check URL Fragment (#...)
        final hashIndex = raw.indexOf('#');
        if (hashIndex != -1) {
          final frag = raw.substring(hashIndex + 1).trim();
          if (frag.isNotEmpty) {
            String decodedFrag;
            try {
              decodedFrag = Uri.decodeComponent(frag);
            } catch (_) {
              decodedFrag = frag;
            }
            if (decodedFrag.trim().isNotEmpty) {
              final res = decodedFrag.trim();
              return res.length > kRemarkMaxLength
                  ? res.substring(0, kRemarkMaxLength)
                  : res;
            }
          }
        }

        // P2: Check Query Parameters (name, title, remark, tag, profile)
        final uri = Uri.tryParse(raw);
        if (uri != null) {
          for (var key in ["name", "title", "remark", "tag", "profile", "config"]) {
            final val = uri.queryParameters[key];
            if (val != null && val.trim().isNotEmpty) {
              String decodedVal;
              try {
                decodedVal = Uri.decodeComponent(val.trim());
              } catch (_) {
                decodedVal = val.trim();
              }
              if (decodedVal.isNotEmpty) {
                return decodedVal.length > kRemarkMaxLength
                    ? decodedVal.substring(0, kRemarkMaxLength)
                    : decodedVal;
              }
            }
          }

          // P3: Extract Host / Domain
          if (uri.host.isNotEmpty) {
            var host = uri.host;
            final parts = host.split('.');
            if (parts.length >= 3) {
              final first = parts[0].toLowerCase();
              if (["sub", "subscribe", "api", "client", "app", "node", "link", "vip"].contains(first)) {
                host = parts.sublist(1).join('.');
              }
            }
            if (host.isNotEmpty) {
              return host.length > kRemarkMaxLength
                  ? host.substring(0, kRemarkMaxLength)
                  : host;
            }
          }
        }
      } catch (_) {}
    }

    // 3. Single / Multi Node URIs (vmess://, vless://, ss://, trojan://, etc.)
    final lines = raw.split('\n');
    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final node = SubscriptionConverter.parseNodeUri(trimmed);
      if (node != null && node['name'] != null && node['name'].toString().trim().isNotEmpty) {
        var nodeName = node['name'].toString().trim();
        return nodeName.length > kRemarkMaxLength
            ? nodeName.substring(0, kRemarkMaxLength)
            : nodeName;
      }
    }

    // 4. Default Date Fallback
    final now = DateTime.now();
    return "Sub-${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
  }

  static Future<ReturnResultError?> addLocal(
    String filePath, {
    String remark = "",
  }) async {
    final id = "${filePath.hashCode}.yaml";
    final savePath = path.join(await PathUtils.profilesDir(), id);
    final file = File(filePath);
    if (!await file.exists()) {
      return ReturnResultError("file not exist: $filePath");
    }

    if (remark.trim().isEmpty) {
      remark = path.basenameWithoutExtension(filePath);
      if (remark.trim().isEmpty) {
        final now = DateTime.now();
        remark =
            "Local-${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
      }
    }
    if (remark.length > kRemarkMaxLength) {
      remark = remark.substring(0, kRemarkMaxLength);
    }

    try {
      await file.copy(savePath);
      int index = _config.profiles.indexWhere((value) {
        return value.id == id;
      });
      if (index < 0) {
        _config.profiles.add(
          ProfileSetting(id: id, remark: remark, update: DateTime.now()),
        );
      } else {
        _config.profiles[index] = ProfileSetting(
          id: id,
          remark: remark,
          update: DateTime.now(),
        );
      }

      await ProxyNodeLoader.ensureProfileHasProxyGroups(savePath);
      await save();

      for (var event in onEventAdd) {
        event(id);
      }

      setCurrent(id, force: true);
      return null;
    } catch (err) {
      return ReturnResultError("addLocalProfile exception: ${err.toString()}");
    }
  }

  static Future<ReturnResultError?> validFileContentFormat(
    String filepath,
  ) async {
    var file = File(filepath);
    if (!await file.exists()) {
      return ReturnResultError("$file not exists:\n\n$filepath");
    }
    String content = await file.readAsString();
    content = content.trimLeft();
    if (content.startsWith("<!DOCTYPE html>") || content.startsWith("<html")) {
      return ReturnResultError("Invalid format: html");
    }
    if (SubscriptionConverter.isClashYaml(content)) {
      return null;
    }
    final converted = SubscriptionConverter.convertToClashYaml(content);
    if (SubscriptionConverter.isClashYaml(converted)) {
      await file.writeAsString(converted, flush: true);
      return null;
    }
    return ReturnResultError(
      "Invalid Clash Yaml file: proxies and proxy-providers not found",
    );
  }

  static Future<ReturnResult<String>> addContent(
    String rawContent, {
    String remark = "",
    String patch = "",
  }) async {
    final converted = SubscriptionConverter.convertToClashYaml(rawContent);
    if (!SubscriptionConverter.isClashYaml(converted)) {
      return ReturnResult(
        error: ReturnResultError("Invalid node links or YAML content"),
      );
    }

    final id = "${rawContent.hashCode.abs()}.yaml";
    final savePath = path.join(await PathUtils.profilesDir(), id);
    if (remark.trim().isEmpty) {
      remark = extractSmartRemark(rawContent);
    }
    if (remark.trim().isEmpty) {
      final now = DateTime.now();
      remark =
          "Imported-${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
    }
    if (remark.length > kRemarkMaxLength) {
      remark = remark.substring(0, kRemarkMaxLength);
    }

    try {
      await File(savePath).writeAsString(converted, flush: true);
      await ProxyNodeLoader.ensureProfileHasProxyGroups(savePath);

      int index = _config.profiles.indexWhere((value) => value.id == id);
      final profile = ProfileSetting(
        id: id,
        remark: remark,
        update: DateTime.now(),
        patch: patch,
      );
      if (index < 0) {
        _config.profiles.add(profile);
      } else {
        _config.profiles[index] = profile;
      }
      await save();

      for (var event in onEventAdd) {
        event(id);
      }
      setCurrent(id, force: true);
      return ReturnResult(data: id);
    } catch (err) {
      return ReturnResult(error: ReturnResultError(err.toString()));
    }
  }

  static Future<ReturnResult<String>> addRemote(
    String url, {
    String remark = "",
    String patch = "",
    String userAgent = "",
    bool xhwid = false,
    String decryptPassword = "",
    Duration? updateInterval,
    bool updateIntervalPreferByProfile = false,
    String boardProviderId = "",
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return ReturnResult(error: ReturnResultError("invalid url"));
    }
    final id = "${url.hashCode}.yaml";
    final savePath = path.join(await PathUtils.profilesDir(), id);
    if (userAgent.isEmpty) {
      userAgent = SettingManager.getConfig().userAgent();
    }

    List<int?> ports = await VPNService.getPortsByPrefer(true);
    late ReturnResult<HttpHeaders> result;
    for (var port in ports) {
      result = await DownloadUtils.downloadWithPort(
        uri,
        savePath,
        userAgent,
        xhwid,
        port,
        timeout: const Duration(seconds: 30),
      );
      if (result.error == null) {
        break;
      }
    }
    if (boardProviderId.startsWith(
      BoardProviderManager.unknownProviderIdPrefix,
    )) {
      updateInterval ??= const Duration(hours: 24);
    }
    if (result.error != null) {
      bool success = false;
      if (!HttpUtils.isStatusError(result.error!) &&
          boardProviderId.isNotEmpty) {
        final provider = BoardProviderManager.getProviderById(boardProviderId);
        if (boardProviderId == BoardProviderManager.unknownProviderId ||
            (provider != null && provider.unbanSubscription)) {
          final result2 = await downloadByProviderProxy(
            boardProviderId,
            url,
            userAgent,
            xhwid,
          );
          if (result2.error == null && result2.data!.item1 == 200) {
            try {
              var file = File(savePath);
              await file.writeAsString(result2.data!.item2, flush: true);
              success = true;
            } catch (err) {
              Log.w(
                "addRemote downloadByProviderProxy exception ${err.toString()} ",
              );
            }
          }
        }
      }
      if (!success) {
        return ReturnResult(error: result.error);
      }
    }
    Duration? updateIntervalByProfile;
    if (result.data != null) {
      final err = await decryptProfile(result.data, savePath, decryptPassword);
      if (err != null) {
        await FileUtils.deletePath(savePath);
        return ReturnResult(error: err);
      }
      final profileUpdateInterval = result.data!.value(
        "profile-update-interval",
      );
      if (profileUpdateInterval != null) {
        var hours = int.tryParse(profileUpdateInterval);
        if (hours != null) {
          if (hours < 1) {
            hours = 1;
          }
          updateIntervalByProfile = Duration(hours: hours);
        }
      }
      if (remark.trim().isEmpty) {
        // P1: Check URL smart remark (fragment / query)
        final smart = extractSmartRemark(url);
        if (smart.isNotEmpty && !smart.startsWith("Sub-")) {
          remark = smart;
        }
      }
      if (remark.trim().isEmpty) {
        final profileTitle = result.data!.value("profile-title");
        if (profileTitle != null && profileTitle.isNotEmpty) {
          if (profileTitle.startsWith("base64:")) {
            final base64Str = profileTitle.substring("base64:".length);
            try {
              String de = base64.normalize(base64Str);
              remark = utf8.decode(base64.decode(de));
            } catch (e) {
              Log.w("Failed to decode base64 profile-title: $e");
            }
          } else {
            try {
              remark = Uri.decodeComponent(profileTitle);
            } catch (e) {
              remark = profileTitle;
            }
          }
        }
      }
    }
    if (remark.trim().isEmpty) {
      final result = await HttpUtils.httpGetTitle(url, userAgent);
      if (result.data != null && result.data!.isNotEmpty) {
        remark = result.data!;
      }
    }
    if (remark.trim().isEmpty) {
      remark = extractSmartRemark(url);
    }
    if (remark.length > kRemarkMaxLength) {
      remark = remark.substring(0, kRemarkMaxLength);
    }

    await FileUtils.append(savePath, "\n$urlComment$url\n");
    await ProxyNodeLoader.ensureProfileHasProxyGroups(savePath);
    final validErr = await validFileContentFormat(savePath);
    if (validErr != null) {
      await FileUtils.deletePath(savePath);
      return ReturnResult(error: validErr);
    }

    int index = _config.profiles.indexWhere((value) {
      return value.id == id;
    });
    final profile = ProfileSetting(
      id: id,
      remark: remark,
      updateInterval: updateInterval,
      updateIntervalByProfile: updateIntervalByProfile,
      updateIntervalPreferByProfile: updateIntervalPreferByProfile,
      update: DateTime.now(),
      url: url,
      userAgent: userAgent,
      xhwid: xhwid,
      decryptPassword: decryptPassword,
      patch: patch,
      boardProviderId: boardProviderId == BoardProviderManager.unknownProviderId
          ? ""
          : boardProviderId,
    );

    profile.updateSubscriptionTraffic(result.data);
    if (index < 0) {
      bool insertToFirst = false;
      if (boardProviderId.isNotEmpty) {
        final provider = BoardProviderManager.getProviderById(boardProviderId);
        if (provider != null && provider.highlightPin) {
          insertToFirst = true;
        }
      }
      if (insertToFirst) {
        _config.profiles.insert(0, profile);
      } else {
        _config.profiles.add(profile);
      }
    } else {
      _config.profiles[index] = profile;
    }

    await save();

    for (var event in onEventAdd) {
      event(id);
    }

    setCurrent(id, force: true);
    return ReturnResult(data: id);
  }

  static Future<void> updateAll() async {
    for (var profile in _config.profiles) {
      update(profile.id);
    }
  }

  static Future<ReturnResultError?> update(String id) async {
    if (updating.contains(id)) {
      return null;
    }
    int index = _config.profiles.indexWhere((value) {
      return value.id == id;
    });
    if (index < 0) {
      return null;
    }
    ProfileSetting profile = _config.profiles[index];
    if (profile.isMerged()) {
      return await _updateMergedProfileSources(profile);
    }
    if (!profile.isRemote()) {
      return null;
    }
    final uri = Uri.tryParse(profile.url);
    if (uri == null) {
      return null;
    }
    updating.add(id);
    Future.delayed(const Duration(milliseconds: 10), () async {
      for (var event in onEventUpdate) {
        event(id, false);
      }
    });

    String userAgent = profile.userAgent;
    if (userAgent.isEmpty) {
      userAgent = SettingManager.getConfig().userAgent();
    }
    final savePath = path.join(await PathUtils.profilesDir(), id);
    final savePathTmp = "$savePath.tmp";
    List<int?> ports = await VPNService.getPortsByPrefer(true);
    late ReturnResult<HttpHeaders> result;
    for (var port in ports) {
      result = await DownloadUtils.downloadWithPort(
        uri,
        savePathTmp,
        userAgent,
        profile.xhwid,
        port,
        timeout: const Duration(seconds: 30),
      );
      if (result.error == null) {
        break;
      }
    }
    if (result.error != null) {
      bool success = false;
      if (!HttpUtils.isStatusError(result.error!) &&
          profile.boardProviderId.isNotEmpty) {
        final provider = BoardProviderManager.getProviderById(
          profile.boardProviderId,
        );
        if (provider != null && provider.unbanSubscription) {
          final result2 = await downloadByProviderProxy(
            profile.boardProviderId,
            profile.url,
            userAgent,
            profile.xhwid,
          );
          if (result2.error == null && result2.data!.item1 == 200) {
            try {
              var file = File(savePath);
              await file.writeAsString(result2.data!.item2, flush: true);
              success = true;
            } catch (err) {
              Log.w(
                "update downloadByProviderProxy exception ${err.toString()} ",
              );
            }
          }
        }
      }
      if (!success) {
        updating.remove(id);
        Future.delayed(const Duration(milliseconds: 10), () async {
          for (var event in onEventUpdate) {
            event(id, true);
          }
        });
        profile.updateFailed = DateTime.now();
        return result.error;
      }
    }
    profile.update = DateTime.now();
    profile.updateFailed = null;
    if (result.error == null) {
      final profileUpdateInterval = result.data!.value(
        "profile-update-interval",
      );
      if (profileUpdateInterval != null) {
        var hours = int.tryParse(profileUpdateInterval);
        if (hours != null) {
          if (hours < 1) {
            hours = 1;
          }
          profile.updateIntervalByProfile = Duration(hours: hours);
        }
      }
      final err1 = await decryptProfile(
        result.data,
        savePathTmp,
        profile.decryptPassword,
      );
      if (err1 != null) {
        updating.remove(id);
        await FileUtils.deletePath(savePath);
        Future.delayed(const Duration(milliseconds: 10), () async {
          for (var event in onEventUpdate) {
            event(id, true);
          }
        });
        return err1;
      }
      final err = await validFileContentFormat(savePathTmp);
      if (err != null) {
        updating.remove(id);
        await FileUtils.deletePath(savePathTmp);
        Future.delayed(const Duration(milliseconds: 10), () async {
          for (var event in onEventUpdate) {
            event(id, true);
          }
        });
        return err;
      }

      String renameError = "";
      for (var i = 0; i < 3; ++i) {
        try {
          var file = File(savePathTmp);
          await file.rename(savePath);
          renameError = "";
          break;
        } catch (err) {
          renameError = err.toString();
          await Future.delayed(const Duration(seconds: 1));
        }
      }
      if (renameError.isNotEmpty) {
        updating.remove(id);
        await FileUtils.deletePath(savePathTmp);
        Future.delayed(const Duration(milliseconds: 10), () async {
          for (var event in onEventUpdate) {
            event(id, true);
          }
        });
        return ReturnResultError(
          "Rename file from [$savePathTmp] to [$savePath] failed: $renameError",
        );
      }

      await FileUtils.append(savePath, "\n$urlComment${profile.url}\n");
      await ProxyNodeLoader.ensureProfileHasProxyGroups(savePath);
      await ChainProxyManager.applyToProfile(savePath);
      ProxyNodeLoader.clearCache(id);
      profile.updateSubscriptionTraffic(result.data);
    }
    await save();
    updating.remove(id);
    Future.delayed(const Duration(milliseconds: 10), () async {
      for (var event in onEventUpdate) {
        event(id, true);
      }
    });
    return result.error;
  }

  static Future<ReturnResult<Tuple2<int, String>>> downloadByProviderProxy(
    String boardProviderId,
    String url,
    String userAgent,
    bool xhwid,
  ) async {
    var headers = {
      HttpHeaders.contentTypeHeader: "application/json; charset=UTF-8",
    };
    if (boardProviderId.startsWith(BoardProviderManager.unknownProviderId)) {
      boardProviderId = BoardProviderManager.unknownProviderId;
    }
    final urlAndbody = ProfileProxyProviderPrivate.getProviderProxyUrlAndBody(
      app: AppUtils.getName(),
      version: AppUtils.getBuildinVersion(),
      did: await Did.getDid(),
      boardProviderId: boardProviderId,
      url: url,
      userAgent: userAgent.isEmpty ? await HttpUtils.getUserAgent() : userAgent,
      xhwidHeaders: xhwid ? await HwidUtils.getHwidHeaders() : {},
    );

    var result = await HttpUtils.httpPostRequest(
      urlAndbody.item1,
      null,
      headers,
      urlAndbody.item3,
      const Duration(seconds: 30),
      null,
      null,
      null,
    );
    if (result.error != null && urlAndbody.item2.isNotEmpty) {
      result = await HttpUtils.httpPostRequest(
        urlAndbody.item2,
        null,
        headers,
        urlAndbody.item3,
        const Duration(seconds: 30),
        null,
        null,
        null,
      );
    }
    return result;
  }

  static Future<void> updateByTicker() async {
    if (_tickerUpdating) {
      return;
    }
    _tickerUpdating = true;
    try {
      DateTime now = DateTime.now();
      final snapshot = List<ProfileSetting>.from(_config.profiles);
      for (var profile in snapshot) {
        if (!profile.isRemote()) {
          continue;
        }
        Duration? updateInterval = profile.updateInterval;
        if (profile.updateIntervalPreferByProfile) {
          updateInterval =
              profile.updateIntervalByProfile ?? profile.updateInterval;
        } else {
          updateInterval = profile.updateInterval;
        }
        if (updateInterval == null) {
          continue;
        }
        if (profile.update == null ||
            now.difference(profile.update!).inSeconds >=
                updateInterval.inSeconds) {
          if (profile.updateFailed == null ||
              now.difference(profile.updateFailed!).inSeconds >=
                  updateInterval.inSeconds) {
            await update(profile.id);
          }
        }
      }
    } finally {
      _tickerUpdating = false;
    }
  }

  static Future<void> remove(String id) async {
    _config.profiles.removeWhere((p) => p.id == id);
    for (final p in _config.profiles) {
      if (p.mergedSourceIds.contains(id)) {
        p.mergedSourceIds.remove(id);
        if (p.mergedRuleSourceId == id) {
          p.mergedRuleSourceId = "";
        }
      }
    }
    for (var event in onEventRemove) {
      event(id);
    }
    if (_config._currentId == id) {
      _config._currentId = _config.profiles.isEmpty
          ? ""
          : _config.profiles.first.id;

      for (var event in onEventCurrentChanged) {
        event(_config._currentId);
      }
    }

    final filePath = path.join(await PathUtils.profilesDir(), id);
    await FileUtils.deletePath(filePath);
    ProxyNodeLoader.clearCache(id);
    await save();
  }

  static Future<void> removeAllProfile() async {
    var dir = await PathUtils.profilesDir();
    for (var profile in _config.profiles) {
      final filePath = path.join(dir, profile.id);
      await FileUtils.deletePath(filePath);
    }
    ProxyNodeLoader.clearCache();
    _config.profiles.clear();
    _config._currentId = "";
    for (var event in onEventCurrentChanged) {
      event(_config._currentId);
    }
    await save();
  }

  static ProfileSetting? getProfile(String id) {
    for (var profile in _config.profiles) {
      if (id == profile.id) {
        return profile;
      }
    }
    return null;
  }

  static Future<String> getProfilePath(String id) async {
    final filePath = path.join(await PathUtils.profilesDir(), id);
    return filePath;
  }

  static void reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    if (oldIndex >= _config.profiles.length ||
        newIndex >= _config.profiles.length) {
      return;
    }
    var item = _config.profiles.removeAt(oldIndex);
    _config.profiles.insert(newIndex, item);
  }

  static void updateProfile(String id, ProfileSetting profile) {
    for (int i = 0; i < _config.profiles.length; ++i) {
      if (_config.profiles[i].id == id) {
        _config.profiles[i] = profile;
        break;
      }
    }
  }

  static Future<ReturnResultError?> decryptProfile(
    HttpHeaders? headers,
    String filePath,
    String password,
  ) async {
    if (headers == null) {
      return null;
    }
    final subscriptionEncryption = headers['subscription-encryption'];
    if (subscriptionEncryption == null ||
        subscriptionEncryption.isEmpty ||
        subscriptionEncryption.first.trim() != "true") {
      return null;
    }
    if (password.isEmpty) {
      return ReturnResultError("profile is encrypted but no password provided");
    }
    final file = File(filePath);
    if (!await file.exists()) {
      return null;
    }
    final content = await file.readAsString();
    final decodedContent = ProfileDecryptUtils.decryptProfileContent(
      password,
      content,
    );
    if (decodedContent == null) {
      return ReturnResultError("decrypt profile failed");
    }

    await file.writeAsString(decodedContent);
    return null;
  }

  static Future<ReturnResult<String>> duplicateProfile(String sourceId) async {
    final index = _config.profiles.indexWhere((p) => p.id == sourceId);
    if (index < 0) {
      return ReturnResult(error: ReturnResultError('Profile not found'));
    }
    final source = _config.profiles[index];
    final profilesDir = await PathUtils.profilesDir();
    final sourcePath = path.join(profilesDir, source.id);
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return ReturnResult(error: ReturnResultError('Source file not found'));
    }

    final newId = '.yaml';
    final targetPath = path.join(profilesDir, newId);
    await sourceFile.copy(targetPath);

    final cloned = source.clone();
    cloned.id = newId;
    cloned.remark = ' (Copy)';
    cloned.update = DateTime.now();

    _config.profiles.add(cloned);
    await save();

    for (var event in onEventAdd) {
      event(newId);
    }
    return ReturnResult(data: newId);
  }

  static Future<ReturnResultError?> _rebuildMergedProfileFile(
    ProfileSetting profile,
  ) async {
    final profilesDir = await PathUtils.profilesDir();
    final inputs = <MergeSourceInput>[];
    for (final srcId in profile.mergedSourceIds) {
      final src = getProfile(srcId);
      if (src == null || src.isMerged()) {
        continue;
      }
      final srcFile = File(path.join(profilesDir, src.id));
      if (!await srcFile.exists()) {
        continue;
      }
      final rawContent = await srcFile.readAsString();
      if (rawContent.trim().isEmpty) {
        continue;
      }
      inputs.add(
        MergeSourceInput(
          id: src.id,
          name: src.getShowName(),
          yamlContent: rawContent,
        ),
      );
    }
    if (inputs.length < 2) {
      return ReturnResultError("Need at least 2 valid source profiles to merge");
    }
    try {
      final merged = ProfileMerger.merge(
        sources: inputs,
        ruleSourceId: profile.mergedRuleSourceId,
      );
      final savePath = path.join(profilesDir, profile.id);
      await File(savePath).writeAsString(merged.yamlContent, flush: true);
      await ChainProxyManager.applyToProfile(savePath);
      ProxyNodeLoader.clearCache(profile.id);
      profile.update = DateTime.now();
      profile.updateFailed = null;
      return null;
    } catch (err) {
      return ReturnResultError("Merge failed: ${err.toString()}");
    }
  }

  static Future<ReturnResultError?> _updateMergedProfileSources(
    ProfileSetting profile,
  ) async {
    final id = profile.id;
    if (updating.contains(id)) {
      return null;
    }
    updating.add(id);
    Future.delayed(const Duration(milliseconds: 10), () async {
      for (var event in onEventUpdate) {
        event(id, false);
      }
    });

    ReturnResultError? childError;
    try {
      for (final srcId in profile.mergedSourceIds) {
        if (srcId == id) continue;
        final src = getProfile(srcId);
        if (src == null || src.isMerged() || !src.isRemote()) continue;
        if (updating.contains(srcId)) {
          for (var i = 0; i < 60 && updating.contains(srcId); i++) {
            await Future.delayed(const Duration(milliseconds: 500));
          }
          continue;
        }
        final err = await update(srcId);
        if (err != null) {
          childError = err;
        }
      }
      final rebuildErr = await _rebuildMergedProfileFile(profile);
      if (rebuildErr != null) {
        profile.updateFailed = DateTime.now();
        return rebuildErr;
      }
      await save();
      return childError;
    } finally {
      updating.remove(id);
      Future.delayed(const Duration(milliseconds: 10), () async {
        for (var event in onEventUpdate) {
          event(id, true);
        }
      });
    }
  }

  static Future<ReturnResult<String>> addMergedProfile({
    required String remark,
    required List<String> sourceIds,
    String ruleSourceId = "",
  }) async {
    final cleanIds = sourceIds.toSet().toList();
    if (cleanIds.length < 2) {
      return ReturnResult(
        error: ReturnResultError("Need at least 2 source profiles"),
      );
    }

    String cleanRemark = remark.trim();
    if (cleanRemark.isEmpty) {
      final names = cleanIds
          .map((id) => getProfile(id)?.getShowName() ?? "")
          .where((n) => n.isNotEmpty)
          .take(3)
          .toList();
      cleanRemark = names.isNotEmpty ? names.join(" + ") : "Merged";
    }
    if (cleanRemark.length > kRemarkMaxLength) {
      cleanRemark = cleanRemark.substring(0, kRemarkMaxLength);
    }

    final id = "merged_${DateTime.now().millisecondsSinceEpoch}.yaml";
    final profilesDir = await PathUtils.profilesDir();
    for (final srcId in cleanIds) {
      final src = getProfile(srcId);
      if (src != null && !src.isMerged() && src.isRemote()) {
        final srcFile = File(path.join(profilesDir, src.id));
        if (!await srcFile.exists()) {
          await update(src.id);
        }
      }
    }

    final profile = ProfileSetting(
      id: id,
      remark: cleanRemark,
      update: DateTime.now(),
    )
      ..mergedSourceIds = cleanIds
      ..mergedRuleSourceId =
          cleanIds.contains(ruleSourceId) ? ruleSourceId : "";

    final err = await _rebuildMergedProfileFile(profile);
    if (err != null) {
      return ReturnResult(error: err);
    }

    _config.profiles.add(profile);
    await save();
    for (var event in onEventAdd) {
      event(id);
    }
    setCurrent(id, force: true);
    return ReturnResult(data: id);
  }

  static Future<ReturnResultError?> updateMergedProfile({
    required String id,
    required String remark,
    required List<String> sourceIds,
    String ruleSourceId = "",
  }) async {
    final profile = getProfile(id);
    if (profile == null) {
      return ReturnResultError("Profile not found");
    }
    final cleanIds = sourceIds.where((sid) => sid != id).toSet().toList();
    if (cleanIds.length < 2) {
      return ReturnResultError("Need at least 2 source profiles");
    }

    String cleanRemark = remark.trim();
    if (cleanRemark.isEmpty) {
      final names = cleanIds
          .map((sid) => getProfile(sid)?.getShowName() ?? "")
          .where((n) => n.isNotEmpty)
          .take(3)
          .toList();
      cleanRemark = names.isNotEmpty ? names.join(" + ") : "Merged";
    }
    if (cleanRemark.length > kRemarkMaxLength) {
      cleanRemark = cleanRemark.substring(0, kRemarkMaxLength);
    }

    profile.remark = cleanRemark;
    profile.mergedSourceIds = cleanIds;
    profile.mergedRuleSourceId =
        cleanIds.contains(ruleSourceId) ? ruleSourceId : "";

    final err = await _rebuildMergedProfileFile(profile);
    if (err != null) {
      return err;
    }
    await save();
    for (var event in onEventUpdate) {
      event(id, true);
    }
    return null;
  }
}