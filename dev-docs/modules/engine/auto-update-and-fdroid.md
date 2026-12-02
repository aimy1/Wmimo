# AutoUpdate、RemoteConfig 与 F-Droid 合规构建架构深度解析

## 1. 模块定位与职责边界

本组模块共同管理 Wmimo 的**版本更新检测与安装包分发**、**远程动态配置下发**以及 **F-Droid 官方主仓纯源码合规裁剪**：

- **`AutoUpdateManager` & `AutoupdateUtils`**：负责按通道（`stable` / `beta`）、平台、CPU ABI 与分发渠道检查新版本，支持主配置源与 GitHub Releases 双级回退，提供后台静默下载、SHA-256 校验、macOS 隔离属性清除与各平台安装拉起。
- **`RemoteConfigManager` & `RemoteConfig`**：轮询远程全局配置 JSON（`mconfig.json`），下发帮助文档、公告入口、区域推荐配置以及 `autoUpdate` 接口地址。
- **`AppDistribution` + `third_party/*_fdroid_stub/` + `tool/*.sh`**：形成编译期到源码树的全链路 F-Droid 隔离机制，彻底剔除自更新逻辑、APK 静默/自安装权限与含闭源预编译 `.so` 的第三方插件，并支持从上游源码交叉编译 Mihomo 内核。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 自动更新管理器 | [auto_update_manager.dart](../../../lib/app/modules/auto_update_manager.dart) | 更新周期控制、ABI/渠道匹配、后台下载、SHA-256 校验、macOS `xattr` 清理 |
| 更新源与 GitHub 回退 | [auto_update_utils.dart](../../../lib/app/utils/auto_update_utils.dart) | 解析 `mautoupdate.json`、GitHub Releases API 与 `/releases/latest` 302 回退 |
| 远程配置管理器 | [remote_config_manager.dart](../../../lib/app/modules/remote_config_manager.dart) | `remote_config.json` 本地缓存与定时刷新（1 小时/失败 10 分钟退避） |
| 远程配置模型 | [remote_config.dart](../../../lib/app/modules/remote_config.dart) | 默认 URL 常量、`isSelfHost` 安全域校验、按区域/渠道匹配入口 |
| 发行渠道编译期开关 | [app_distribution.dart](../../../lib/app/utils/app_distribution.dart) | 基于 `FDROID` / `FLAVOR` 编译环境变量提供 `AppDistribution.isFdroid` |
| 更新界面与安装器调用 | [version_update_screen.dart](../../../lib/screens/version_update_screen.dart) | 各平台安装调度（Windows/macOS `launchUrl`、Android `AppInstaller`、Linux `pkexec`/`sudo`） |
| F-Droid 桩依赖 | [app_installer.dart](../../../third_party/app_installer_fdroid_stub/lib/app_installer.dart) / [flutter_js.dart](../../../third_party/flutter_js_fdroid_stub/lib/flutter_js.dart) | 纯 Dart 桩实现，替换 `app_installer` 与含 QuickJS 二进制的 `flutter_js` |
| F-Droid 源码预处理脚本 | [prepare_fdroid_source.sh](../../../tool/prepare_fdroid_source.sh) | 注入 `dependency_overrides`、剥离预编译产物/keystore/`:libclash` 与可选 `--strip-asn` |
| Android Mihomo 编译脚本 | [build_mihomo_android.sh](../../../tool/build_mihomo_android.sh) | 使用 Go + NDK Clang 从 `MetaCubeX/mihomo` 源码编译 `libwmimoService.so` |
| Android 构建与清单 | [build.gradle.kts](../../../android/app/build.gradle.kts) / [fdroid AndroidManifest.xml](../../../android/app/src/fdroid/AndroidManifest.xml) | 定义 `standard`/`fdroid` Flavor、关闭 `dependenciesInfo`、移除 `REQUEST_INSTALL_PACKAGES` |
| F-Droid 配方与单元测试 | [com.wmimo.app.yml](../../../fdroid/com.wmimo.app.yml) / [fdroid_metadata_test.dart](../../../test/fdroid_metadata_test.dart) / [auto_update_test.dart](../../../test/auto_update_test.dart) | fdroiddata 构建配方、F-Droid 禁用行为与版本解析验证 |

---

## 3. 自动更新与 F-Droid 渠道分支流转

在运行时，更新系统首先受 `AppDistribution.isFdroid` 编译期开关保护；在标准渠道下，具备主配置源 -> GitHub API -> GitHub Redirect 的三级降级探测与完整的包校验流水线：

```mermaid
flowchart TD
    A["启动 / VPN 连接 / 切回前台 / 定时器"] --> B{"AppDistribution.isFdroid?"}
    B -->|"true (F-Droid 渠道)"| C["直接清空 _versionCheck 并短路返回 (RemoteConfigManager 同样短路)"]
    B -->|"false (标准渠道)"| D["AutoUpdateManager._check()"]

    D --> E["AutoupdateUtils.getAutoupdate()"]
    E --> F["1. 请求 RemoteConfig.autoUpdate"]
    F -->|"失败或为空"| G["2. 回退 GitHub Releases API (repos/aimy1/Wmimo/releases/latest)"]
    G -->|"失败或限流"| H["3. HEAD 请求 releases/latest 从 Location Tag 拼装标准包名"]

    F -->|"成功"| I["按 platform + updateChannel + abis + channels 过滤匹配"]
    G -->|"成功"| I
    H -->|"成功"| I

    I --> J{"VersionCompareUtils < 新版本?"}
    J -->|"是"| K["写入 auto_update.json & 触发 download()"]
    K --> L["按 VPNService.getPortsByPrefer(true) 下载到 cache/"]
    L --> M{"配置了 sha256?"}
    M -->|"校验失败"| N["删除损坏安装包并返回 false"]
    M -->|"校验通过"| O["macOS 执行 xattr -c 清理 quarantine 属性"]
    O --> P["通知 VersionUpdateScreen 就绪安装"]
```

---

## 4. 关键实现与合规细节解析

### 4.1 `AutoUpdateManager` 核心状态机

[auto_update_manager.dart](../../../lib/app/modules/auto_update_manager.dart) 维护了几个关键防护设计：
1. **并发请求合并**：`_check()` 使用静态 `Completer<AutoUpdateCheckResult>? _activeCheckCompleter` 合并并发触发（启动 3s、VPN 连上 3s、App 切回前台、PC 30 分钟 / 移动 4 小时定时器），避免重复打爆更新服务器。
2. **动态退避周期**：正常检测间隔 `_duration` 为 **3 小时**；若网络拉取报错则降频为 **10 分钟** 后重试。
3. **启动自清理**：`init()` 时比对当前 `AppUtils.getBuildinVersion()` 与缓存的 `_versionCheck.version`，若当前运行版本已大于等于缓存版本，延迟 10 秒清理遗留安装包并清空 `auto_update.json`。
4. **Linux 包格式迁移校验**：`load()` 时专门检查已缓存的 `_versionCheck.url` 后缀与 `PlatformUtils.getLinuxPackageType()`（`pacman`/`deb`/`rpm`/`appimage`）是否一致，防止跨发行版迁移配置后触发错误包格式安装；同时在 `_check()` 中若特定发行版渠道未命中，允许回退到 `channels.contains("appimage")` 项。
5. **便携模式与安全 Scheme 限制**：`download()` 在 `PathUtils.portableMode()` 下禁用自动覆盖下载；仅允许 `https` 与 `file` Scheme 的下载地址；收到 HTTP `404` 时主动重置版本缓存防止死循环重试。
6. **macOS Gatekeeper 属性清理**：`_sanitizeMacOSInstaller` 在校验完下载包后执行 `xattr -c`（失败则降级分别删除 `com.apple.quarantine` 与 `com.apple.provenance`），避免用户点击打开 `.dmg` 时被系统误拦截。

### 4.2 `AutoupdateUtils` 的 GitHub Releases 三级回退

[auto_update_utils.dart](../../../lib/app/utils/auto_update_utils.dart#L111-L379) 确保即使主域名不可达也能从 GitHub 正常获取更新：
- `_parseGithubReleaseJson` 解析 GitHub Release JSON 的 `assets` 数组，提取 GitHub 原生 `digest: "sha256:..."` 字段填充 `sha256`，并根据文件名规则映射各平台与 ABI（Windows `.exe`、Android `arm64-v8a`/`armeabi-v7a`/`x86_64` `.apk`、macOS `universal`/分架构 `.dmg`、Linux `.pkg.tar.zst`/`.deb`/`.rpm`/`.AppImage`）。
- `_buildStandardReleaseItems(tag)` 作为终极兜底（当 GitHub API 受限流返回 403 时，仅凭 `HEAD /releases/latest` 的 `Location` 跳转 URL 提取 Tag），按固定资产命名规范构造各平台全量下载列表。

### 4.3 `RemoteConfigManager` 与自域名安全校验

- [remote_config_manager.dart](../../../lib/app/modules/remote_config_manager.dart)：默认检查周期为 **1 小时**（失败退避 **10 分钟**），仅在首次启动（`Did.getFirstTime()`）时延迟 `10ms` 立即拉取以尽快补齐外部链接配置；持久化于 `remote_config.json`。
- [remote_config.dart](../../../lib/app/modules/remote_config.dart#L184-L204)：`RemoteConfig.fromJson` 对远程下发的 `donate_url` 强制执行 `isSelfHost(donate, host)` 检查（要求其必须与 `wmimo.buzz` 同域或为其子域），否则直接置空，防止远程 JSON 被篡改后劫持捐赠链接。

### 4.4 F-Droid 纯源码合规架构（Dart + Gradle + Shell）

Wmimo 的 F-Droid 合规改造横跨四个层面，确保满足 **100% 源码可复现构建** 与 **无闭源二进制 / 无自更新** 审查标准：

1. **Dart 编译期隔离（`AppDistribution`）**：
   - [app_distribution.dart](../../../lib/app/utils/app_distribution.dart) 通过 `bool.fromEnvironment('FDROID')` 与 `String.fromEnvironment('FLAVOR')` 判定 `AppDistribution.isFdroid`（并开放 `@visibleForTesting setDebugOverrideForTest` 供单元测试验证）。
   - 当 `isFdroid == true` 时，`AutoUpdateManager.isSupport()` 返回 `false`、`init()` 与 `check()` 立即短路返回 `alreadyLatest`、`RemoteConfigManager.init()` 仅加载本地缓存不启动任何后台网络轮询、`VersionUpdateScreen` 不触发 `AppInstaller.installApk`。
2. **纯 Dart FOSS 桩替换（`third_party/*_fdroid_stub` & `prepare_fdroid_source.sh`）**：
   - [tool/prepare_fdroid_source.sh](../../../tool/prepare_fdroid_source.sh) 利用 Python 无损改写 `pubspec.yaml` 的 `dependency_overrides:` 段：
     - 将 `flutter_js` 重定向到 [flutter_js_fdroid_stub](../../../third_party/flutter_js_fdroid_stub/lib/flutter_js.dart)（消除 JitPack 预编译 QuickJS `.so` 二进制）；
     - 将 `app_installer` 重定向到 [app_installer_fdroid_stub](../../../third_party/app_installer_fdroid_stub/lib/app_installer.dart)（消除依赖 `REQUEST_INSTALL_PACKAGES` 的原生插件代码）。
   - 同时删除 `android/app/wmimo.release.keystore`、`android/key.properties`、`bind/apple`、`bind/windows`、`android/libclash` 及所有历史 `jniLibs/**/*.so`，从 `android/settings.gradle.kts` 中移除 `:libclash`，并支持 `--strip-asn` 参数剔除 `assets/datas/ASN.mmdb`。
3. **Android Gradle Flavor 与清单裁剪**：
   - [android/app/build.gradle.kts](../../../android/app/build.gradle.kts#L29-L64) 定义 `standard` 与 `fdroid` 两个 `productFlavors`；开启 `dependenciesInfo { includeInApk = false; includeInBundle = false }` 禁用 Google Play 签名依赖元数据块；当检测到 `fdroid` 构建时跳过 release keystore 签名配置（产出 `-unsigned.apk` 由 F-Droid 构建机重签）。
   - [android/app/src/fdroid/AndroidManifest.xml](../../../android/app/src/fdroid/AndroidManifest.xml) 通过 `tools:node="remove"` 显式移除 `REQUEST_INSTALL_PACKAGES`（含 `<uses-permission-sdk-23>`）。
4. **Mihomo 内核从源码交叉编译（`build_mihomo_android.sh`）**：
   - [tool/build_mihomo_android.sh](../../../tool/build_mihomo_android.sh) 接收上游 `MetaCubeX/mihomo` 源码目录、目标 ABI（`arm64-v8a` / `armeabi-v7a` / `x86_64` / `all`）与 NDK 路径（默认 API Level 26）；
   - 设置 `CGO_ENABLED=1 GOOS=android` 及对应的 NDK LLVM Clang，执行可复现编译参数：
     `-trimpath -buildvcs=false -tags with_gvisor -ldflags "-X github.com/metacubex/mihomo/constant.Version=${MIHOMO_VERSION} -X github.com/metacubex/mihomo/constant.BuildTime=1970-01-01T00:00:00Z -s -w -buildid="`
   - 将产物精确输出至 `android/app/src/main/jniLibs/<abi>/libwmimoService.so`（权限 `0755`）。

---

## 5. 跨平台注意点、常见坑点与调试验证

### 跨平台与构建坑点
1. **Linux 安装提权与 dpkg 缺失检查**：在 [version_update_screen.dart](../../../lib/screens/version_update_screen.dart#L257-L353) 中，Linux 端会区分 `.AppImage`（`chmod +x` 并 detached 启动）与系统包（`pacman -U` / `rpm -Uvh` / `dpkg -i`）；对于包管理器安装，优先尝试图形化 `pkexec`，不存在时再弹窗输入密码走 `sudo -S`。若在非 Debian 系误下载 `.deb` 且缺失 `/usr/bin/dpkg`，会删除安装包并清空版本缓存提示用户。
2. **F-Droid 构建必须同时传递编译宏与 Flavor**：在生产 F-Droid APK 时，仅传 `--flavor fdroid` 只会裁剪 Android 清单与签名，还**必须**带上 `--dart-define=FDROID=true --dart-define=FLAVOR=fdroid`（参见 [fdroid/com.wmimo.app.yml](../../../fdroid/com.wmimo.app.yml#L36)），才能在 Dart 运行时彻底关停 `AutoUpdateManager` 与 `RemoteConfigManager`。
3. **脚本幂等性**：`tool/prepare_fdroid_source.sh` 会修改 `pubspec.yaml`、`android/settings.gradle.kts` 并删除仓库内的预编译目录，仅建议在独立的 CI / F-Droid 构建工作区执行；在本地开发机执行后需注意使用 `git checkout` / `git status` 恢复工作区。
4. **Go 1.26 / ARM64 参数**：`build_mihomo_android.sh` 为 `arm64-v8a` 设置 `GOARM64=v8.0`，为 `armeabi-v7a` 设置 `GOARM=7`，并通过固定 `BuildTime=1970-01-01T00:00:00Z` 与 `-trimpath -buildid=` 保证二进制可复现性（Reproducible Build）。

### 调试与验证命令
```bash
# 运行自动更新多平台/GitHub回退测试
flutter test test/auto_update_test.dart

# 运行 F-Droid 渠道隔离与元数据合规测试
flutter test test/fdroid_metadata_test.dart

# 校验 F-Droid 脚本语法
bash -n tool/prepare_fdroid_source.sh tool/build_mihomo_android.sh

# 在独立工作区模拟 F-Droid 完整构建命令（需先准备 Go/NDK/mihomo 源码）
# bash tool/prepare_fdroid_source.sh
# bash tool/build_mihomo_android.sh --mihomo-src /path/to/mihomo --abi arm64-v8a
# flutter build apk --release --flavor fdroid --dart-define=FDROID=true --dart-define=FLAVOR=fdroid --split-per-abi
```
