# 第 8 步：自动化测试、性能基准、GitHub Actions 全平台发布与 F-Droid 开源打包

## 1. 模块定位与架构边界

本教程覆盖 Wmimo 从代码提交到多平台分发及开源应用商店上架的 **质量门禁、性能基线与自动化构建发布体系**：

- **质量门禁与自动化测试（`test/` & `ci.yml`）**：每次 `push` / `pull_request` 到 `main` 分支，都会执行 `dart run slang`、`flutter analyze` 与全量 `flutter test`（涵盖功能单测、Widget 交互测试、i18n 完整性审计、订阅解析性能基准及 F-Droid 合规静态检查）。
- **性能基准验证（`benchmark_profile_scale_test.dart`）**：针对 Clash YAML 订阅解析（50 / 500 / 2,000 / 5,000 节点规模）与 `SubscriptionConverter.isClashYaml` 快速路径建立可复现吞吐基准（实测 5,000 节点解析约 ~163 ms、~30,670 nodes/s，详见 [dev-docs/BENCHMARKS.md](../BENCHMARKS.md)）。
- **GitHub Actions 全平台发布流水线（`.github/workflows/release.yml`）**：打 `v*` Tag 或手动 `workflow_dispatch` 触发 8 个 Job 编排：先过 `quality-gate`，再并行构建 Windows（x64 + ARM64 安装包与便携 ZIP）、Linux x64、Linux ARM64（Deb/RPM/AppImage/Arch/Tarball）、Android（`standard` 风味分 ABI + Universal APK）、macOS（Universal DMG + ZIP）、iOS（无签名 IPA 供 TrollStore/侧载），最终由 `publish-release` 汇总生成 `SHA256SUMS.txt` 与 Release Notes 并发布 GitHub Release。
- **F-Droid 100% 纯源码可复现打包**：通过独立的 `fdroid` 产品风味、`--dart-define=FDROID=true` 编译开关、纯 Dart FOSS 桩依赖替换（`prepare_fdroid_source.sh`）以及 Go + Android NDK 从上游 `MetaCubeX/mihomo` 源码交叉编译 `libwmimoService.so`（`build_mihomo_android.sh`），满足 F-Droid 官方主仓零预编译二进制与无自更新合规要求。

---

## 2. 核心源码文件映射表

| 模块职责 | 源码路径 | 说明 |
| :--- | :--- | :--- |
| CI 持续集成工作流 | [.github/workflows/ci.yml](../../.github/workflows/ci.yml) | `main` 分支静态分析与测试门禁 |
| 全平台自动构建与发布流 | [.github/workflows/release.yml](../../.github/workflows/release.yml) | 8-Job 全平台编排与 Release 发布 |
| F-Droid 官方主仓构建配方 | [fdroid/com.wmimo.app.yml](../../fdroid/com.wmimo.app.yml) | `fdroidserver` 元数据、`srclibs` 与构建步骤 |
| F-Droid 源码清理与桩注入脚本 | [tool/prepare_fdroid_source.sh](../../tool/prepare_fdroid_source.sh) | 替换 `flutter_js`/`app_installer` 并清理二进制 |
| Mihomo Android NDK 源码编译脚本 | [tool/build_mihomo_android.sh](../../tool/build_mihomo_android.sh) | 交叉编译 `libwmimoService.so`（`-tags with_gvisor`） |
| 发行渠道构建开关 | [lib/app/utils/app_distribution.dart](../../lib/app/utils/app_distribution.dart) | `AppDistribution.isFdroid` 运行时隔离 |
| 性能基准与 i18n 审计测试 | [test/benchmark_profile_scale_test.dart](../../test/benchmark_profile_scale_test.dart)、[test/i18n_integrity_test.dart](../../test/i18n_integrity_test.dart) | 5,000 节点压测与多语言 key 校验 |
| F-Droid 合规与 Fastlane 检查测试 | [test/fdroid_metadata_test.dart](../../test/fdroid_metadata_test.dart) | 校验 Gradle、Manifest、桩模块与元数据图片尺寸 |
| i18n 控制台审计与 Release 辅助脚本 | [tool/verify_i18n.dart](../../tool/verify_i18n.dart)、[tool/generate_release_notes.py](../../tool/generate_release_notes.py) | 表格化输出语言完整度 / 生成发布日志 |
| 多平台打包与核心下载脚本 | [tool/download_all_cores.dart](../../tool/download_all_cores.dart)、[tool/package_linux.sh](../../tool/package_linux.sh)、[tool/package_macos.sh](../../tool/package_macos.sh)、[tool/package_ios.sh](../../tool/package_ios.sh) | 各端 Mihomo 核心拉取与安装包封装 |

---

## 3. 全平台发布与 F-Droid 双轨构建流程图

```mermaid
flowchart TD
    Trigger["Git Tag (v*) / workflow_dispatch"] --> Gate["quality-gate (slang + analyze + flutter test)"]
    Gate --> Win["build-windows (x64 & arm64 InnoSetup + Zip)"]
    Gate --> LinX64["build-linux (Deb/RPM/AppImage/Arch/Tarball)"]
    Gate --> LinArm["build-linux-arm64 (ubuntu-24.04-arm)"]
    Gate --> And["build-android (--flavor standard, Split ABI & Universal APK)"]
    Gate --> Mac["build-macos (Universal DMG & Zip)"]
    Gate --> iOS["build-ios (--no-codesign IPA)"]
    Win & LinX64 & LinArm & And & Mac & iOS --> Pub["publish-release (sha256sum + generate_release_notes.py)"]

    subgraph FDroidTrack["F-Droid 开源可复现构建轨道"]
        Src["Wmimo Tag 源码 + srclibs (flutter / go / mihomo)"] --> Prep["tool/prepare_fdroid_source.sh (注入 FOSS Stub + 删 keystore/二进制)"]
        Prep --> BuildCore["tool/build_mihomo_android.sh (Go + NDK Clang -> libwmimoService.so)"]
        BuildCore --> BuildApk["flutter build apk --flavor fdroid --dart-define=FDROID=true --split-per-abi"]
    end
```

---

## 4. 从零搭建步骤

### 第 1 步：建立本地自动化测试与性能基准体系

1. **订阅解析性能基准（[test/benchmark_profile_scale_test.dart](../../test/benchmark_profile_scale_test.dart)）**：
   - 使用 `generateMockClashYaml(N)` 生成包含 `vmess`/`ss`/`vless`/`trojan` 与多地区标签的合成配置，预热后分别测量 `50`、`500`、`2,000`、`5,000` 节点的 `ProxyNodeLoader.parseProfileContent` 耗时，以及 1,000 节点下 `SubscriptionConverter.isClashYaml` 的头部快速检测耗时。
   - 完整实测基线数据记录在 [dev-docs/BENCHMARKS.md](../BENCHMARKS.md)（50 节点 ~18.8 ms、500 节点 ~59.1 ms、2,000 节点 ~77.4 ms、5,000 节点 ~163.0 ms / ~30,670 nodes/s）。

2. **多语言完整性与 F-Droid 合规自动校验**：
   - [test/i18n_integrity_test.dart](../../test/i18n_integrity_test.dart) 以 `zh-CN` 为 key 基线、以 `en` 为 `{placeholder}` 占位符基线，校验零缺失和参数完全一致。
   - [test/fdroid_metadata_test.dart](../../test/fdroid_metadata_test.dart) 校验 `android/app/build.gradle.kts` 禁用了 `dependenciesInfo`、配置了 `standard`/`fdroid` 风味；校验 `android/app/src/fdroid/AndroidManifest.xml` 移除了 `REQUEST_INSTALL_PACKAGES`；校验 `third_party/*_fdroid_stub` 存在且无 JitPack 依赖；校验 `fastlane/metadata/android/{en-US,zh-CN}` 文本长度及 PNG 图标（`512x512`、`1024x500`）尺寸合规。

---

### 第 2 步：搭建 CI 门禁与 8-Job GitHub Actions 发布流水线

1. **轻量 PR 门禁（[.github/workflows/ci.yml](../../.github/workflows/ci.yml)）**：
   - 固定使用 Flutter `3.47.9`（`subosito/flutter-action@v2`），依次执行：
     1. `flutter pub get`
     2. `dart run slang`
     3. `flutter analyze lib test third_party/libclash_vpn_service`
     4. `flutter test`

2. **全平台发布流水线（[.github/workflows/release.yml](../../.github/workflows/release.yml)）**：
   - 各平台构建 Job 在 `quality-gate` 之外并行拉取对应 Mihomo 核心（`dart run tool/download_all_cores.dart`）并从 `pubspec.yaml` 自动提取 `version: <name>+<build>`：
     - **Windows (`windows-latest`)**：编译 `flutter build windows --release` 后，通过 Inno Setup (`packaging/windows/setup.iss`) 与 `Compress-Archive` 分别打包 `x64`（使用 `bind/windows/core/`）和 `arm64`（复用构建产物并替换 `bind/windows/core_arm64/` 核心）。
     - **Linux x64 / ARM64 (`ubuntu-latest` / `ubuntu-24.04-arm`)**：安装 `libgtk-3-dev`、`libayatana-appindicator3-dev`、`libkeybinder-3.0-dev`、`libsecret-1-dev`、`fpm` 等系统包，构建后调用 `tool/package_linux.sh` 输出 `.deb`、`.rpm`、`.AppImage`、Arch 包与 `.tar.gz`。
     - **Android (`ubuntu-latest`)**：通过 `secrets.ANDROID_KEYSTORE_BASE64` 恢复签名 keystore（缺失时用 `keytool` 生成临时密钥），写入 `~/.gradle/init.d/repositories.init.gradle` 统一仓库源，执行 `--flavor standard --split-per-abi` 与 Universal APK 构建。
     - **macOS & iOS (`macos-latest`)**：关闭 Swift Package Manager（`flutter config --no-enable-swift-package-manager`），先运行 `bash tool/patch_macos_deps.sh` 处理 Xcode 16 依赖兼容，再设置 `CODE_SIGNING_REQUIRED=NO` 构建后由 `tool/package_macos.sh` / `tool/package_ios.sh` 封装 DMG/ZIP 与 IPA。
     - **汇总发布 (`publish-release`)**：汇总全部 Artifact，生成 `SHA256SUMS.txt`，运行 `python3 tool/generate_release_notes.py` 后调用 `softprops/action-gh-release@v2` 发布正式 Release。

---

### 第 3 步：配置 F-Droid 源码清理、Mihomo 交叉编译与构建配方

1. **源码净化与 FOSS 桩注入（[tool/prepare_fdroid_source.sh](../../tool/prepare_fdroid_source.sh)）**：
   - 通过 Python 脚本向 `pubspec.yaml` 的 `dependency_overrides:` 注入两个纯 Dart FOSS 桩模块：
     - `flutter_js` -> `third_party/flutter_js_fdroid_stub`（移除依赖 JitPack 预编译 QuickJS `.so` 的原插件）；
     - `app_installer` -> `third_party/app_installer_fdroid_stub`（移除 APK 自安装调用）。
   - 删除 `android/app/wmimo.release.keystore`、`android/key.properties`、`bind/apple`、`bind/windows`、`android/libclash` 与预编译 `.so`；
   - 从 `android/settings.gradle.kts` 移除 `include(":libclash")`；
   - 支持可选 `--strip-asn` 参数从 `pubspec.yaml` 和 `assets/datas/` 剔除 `ASN.mmdb`。

2. **从源码交叉编译 Mihomo 核心（[tool/build_mihomo_android.sh](../../tool/build_mihomo_android.sh)）**：
   - 使用 Go + Android NDK（默认 API Level `26`）将上游 `MetaCubeX/mihomo` 编译为 `android/app/src/main/jniLibs/<abi>/libwmimoService.so`（支持 `arm64-v8a`、`armeabi-v7a`、`x86_64` 或 `all`）：

```bash
# tool/build_mihomo_android.sh 核心可复现构建参数
export CGO_ENABLED=1
export GOOS=android
export GOARCH="$goarch"
export CC="$cc"
export CXX="${cc}++"

go build \
  -trimpath \
  -buildvcs=false \
  -tags with_gvisor \
  -ldflags "-X github.com/metacubex/mihomo/constant.Version=${MIHOMO_VERSION} -X github.com/metacubex/mihomo/constant.BuildTime=1970-01-01T00:00:00Z -s -w -buildid=" \
  -o "$out_file" \
  .
```

   注意其中使用 `-trimpath`、`-buildvcs=false`、固定 `BuildTime` 与 `-buildid=` 剥离构建路径与时间戳差异，保障二进制可复现性。

3. **F-Droid 构建配方（[fdroid/com.wmimo.app.yml](../../fdroid/com.wmimo.app.yml)）**：
   - 声明 `srclibs`：`flutter@3.47.9`、`go@go1.26.0`、`mihomo@v1.19.34` 与 `ndk: 28.2.13676358`；
   - `prebuild` 阶段运行 `prepare_fdroid_source.sh`、`flutter pub get` 与 `dart run slang`；
   - `build` 阶段运行 `build_mihomo_android.sh` 后执行：
     `flutter build apk --release --flavor fdroid --dart-define=FDROID=true --dart-define=FLAVOR=fdroid --split-per-abi --no-pub`，产出 `app-fdroid-arm64-v8a-release-unsigned.apk`，并在 `scandelete` 中清理 `.pub-cache`。

---

## 5. 跨平台注意点与常见坑点

1. **CI Runner 磁盘空间清理**：`build-linux`、`build-linux-arm64` 与 `build-android` 在构建前均显式删除 `/usr/share/dotnet`、`/opt/ghc`、CodeQL 缓存与 Docker 镜像，避免 Flutter + Android NDK/SDK + FPM 打包期间磁盘写满。
2. **Gradle 插件仓库镜像/隔离修复**：`release.yml` 在 `build-android` 中向 `~/.gradle/init.d/repositories.init.gradle` 与 Flutter SDK 内的 `flutter_tools/gradle/settings.gradle.kts` 写入标准 `google()` / `mavenCentral()` / `gradlePluginPortal()`，防止 `FAIL_ON_PROJECT_REPOS` 与插件解析冲突。
3. **版本对齐规范**：`pubspec.yaml` 中的 `version: <name>+<build>`、`fdroid/com.wmimo.app.yml` 的 `versionName` / `versionCode` / `commit`（格式 `v<name>.<build>`）以及 `fastlane/metadata/android/{en-US,zh-CN}/changelogs/<versionCode>.txt` 必须保持严格同步，否则 `test/fdroid_metadata_test.dart` 会直接失败。
4. **`FDROID=true` 渠道行为隔离**：[lib/app/utils/app_distribution.dart](../../lib/app/utils/app_distribution.dart) 同时检查 `--dart-define=FDROID=true` 与 `--dart-define=FLAVOR=fdroid`，确保 F-Droid 构建版在运行时彻底关闭自更新检查、APK 安装器与远程配置轮询。

---

## 6. 调试与验证命令

```bash
# 1. 运行静态分析与全量自动化测试（与 CI 完全一致）
dart run slang
flutter analyze lib test third_party/libclash_vpn_service
flutter test

# 2. 单独运行性能基准测试并查看耗时与吞吐量日志
flutter test test/benchmark_profile_scale_test.dart

# 3. 验证 F-Droid 配方、Gradle 风味、FOSS 桩与 Fastlane 元数据合规性
flutter test test/fdroid_metadata_test.dart

# 4. 本地验证 F-Droid 源码预处理与 Mihomo 编译（需具备 Go & Android NDK 环境）
bash tool/prepare_fdroid_source.sh
bash tool/build_mihomo_android.sh --mihomo-src /path/to/mihomo --abi arm64-v8a --version v1.19.34 --ndk "$ANDROID_NDK_HOME"

# 5. 使用 fdroidserver 进行正式元数据与扫描校验（在 fdroiddata 目录中）
fdroid lint com.wmimo.app
fdroid readmeta
fdroid build -v -l com.wmimo.app
fdroid scanner com.wmimo.app
```

<!-- tutorial-nav -->

---

← 上一篇：[07 · 10 语言国际化与备份同步](07-i18n-backup-and-sync.md) · [教程目录](README.md) · [进入模块深度实现指南 →](../modules/README.md)
