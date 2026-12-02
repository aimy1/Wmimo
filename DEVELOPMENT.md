# Wmimo 开发指南（Development Guide）

本文档汇总了 **Wmimo** 项目的全部开发相关说明，涵盖本地构建、多语言维护、Rust 工作区、Apple（macOS / iOS）适配、F-Droid 开源构建以及测试与性能基准。

## 目录

1. [环境准备与快速构建](#1-环境准备与快速构建)
2. [多语言（i18n）开发与同步](#2-多语言i18n开发与同步)
3. [Rust Workspace 核心模块](#3-rust-workspace-核心模块)
4. [Apple（macOS & iOS）开发与打包](#4-applemacos--ios开发与打包)
5. [F-Droid / IzzyOnDroid 开源构建与上架](#5-f-droid--izzyondroid-开源构建与上架)
6. [静态分析、测试与性能基准](#6-静态分析测试与性能基准)
7. [相关文档与参考索引](#7-相关文档与参考索引)

---

## 1. 环境准备与快速构建

### 基础工具链
- **Flutter SDK**: `>= 3.35.0`
- **Dart SDK**: `>= 3.12.2`
- **平台工具链**：
  - **Windows**: Visual Studio 2022（C++ 桌面开发）
  - **macOS / iOS**: Xcode + CocoaPods + Go（如需编译 `Libclash.xcframework`）
  - **Linux**: GTK3 / Clang / CMake / Ninja
  - **Android**: Android SDK & NDK（F-Droid 源码构建需额外安装 Go）

### 快速启动与打包
```bash
git clone https://github.com/aimy1/Wmimo.git && cd Wmimo

# 1. 拉取依赖并生成 slang 多语言代码
flutter pub get
dart run slang

# 2. 下载各平台 Mihomo 核心二进制
dart run tool/download_all_cores.dart

# 3. 本地运行调试
flutter run

# 4. 生产构建（按目标平台选择）
flutter build windows --release
flutter build macos --release
flutter build linux --release
flutter build apk --release --flavor standard --split-per-abi
```

---

## 2. 多语言（i18n）开发与同步

Wmimo 当前完整支持 **10 种语言**（`zh-CN`、`zh-TW`、`en`、`ja`、`ko`、`ru`、`es`、`de`、`fa`、`ar`，共 998 个 key，100% 对齐）：

- **应用文案**：位于 `lib/i18n/*.i18n.json`。修改或新增 key 后必须运行：
  ```bash
  dart run slang
  ```
- **用户协议与隐私政策**：位于 `assets/txts/user_agreement_*.txt` 与 `assets/txts/privacy_policy_*.txt`，路径映射维护在 [lib/app/utils/assets_utils.dart](lib/app/utils/assets_utils.dart)。
- **语言选择入口**：首次引导页 [lib/screens/welcome_language_screen.dart](lib/screens/welcome_language_screen.dart) 与设置页 [lib/screens/language_settings_screen.dart](lib/screens/language_settings_screen.dart)。
- **移动端原生文案**：Android 通知栏/小组件位于 `android/app/src/main/res/values-*/strings.xml`，iOS 小组件本地化表位于 [ios/wmimoWidget/AppIntent.swift](ios/wmimoWidget/AppIntent.swift)。

---

## 3. Rust Workspace 核心模块

`rust/` 目录包含模块化 Rust 核心库（详见 [rust/README.md](rust/README.md)）：

| Crate | 职责说明 |
| :--- | :--- |
| `wmimo_common` | 公共数据模型、错误类型与基础工具函数 |
| `wmimo_client` | Mihomo Controller 异步 HTTP / WebSocket 客户端 |
| `wmimo_config_engine` | Clash / Mihomo YAML 配置安全生成与校验 |
| `wmimo_core_mgr` | 核心进程生命周期管理（守护、健康检查、自动重连） |
| `wmimo_firewall` | 原生系统防火墙规则助手（Windows WFP / Linux nftables） |
| `wmimo_sys_proxy` | Windows / macOS / Linux 系统代理编排 |
| `wmimo_bridge` | 高层编排门面，串联各引擎组件 |

- **许可说明**：各 crate 独立分发时采用 MIT / Apache-2.0 双重许可；随 Wmimo 应用整体构建分发时遵循 **GPL-3.0-or-later**（详见 [docs/LICENSES_AND_COMPONENTS.md](docs/LICENSES_AND_COMPONENTS.md) 与 [THIRDPARTY_LICENSES.md](THIRDPARTY_LICENSES.md)）。

---

## 4. Apple（macOS & iOS）开发与打包

完整细节见 [docs/APPLE_DEVELOPMENT.md](docs/APPLE_DEVELOPMENT.md)。

### macOS
- **系统代理**：通过 `networksetup` 管理 HTTP / HTTPS / SOCKS5 与绕过列表，普通权限即可运行。
- **TUN 模式**：通过 AppleScript（`osascript`）触发原生 Touch ID / 管理员授权弹窗，一次性赋予核心 SUID（`4755`）权限后即可免密透明运行。
- **一键打包**：
  ```bash
  dart run tool/download_all_cores.dart
  flutter build macos --release
  bash tool/package_macos.sh
  ```
  产物输出到 `dist/Wmimo-macOS-universal-<version>.dmg` 与 `.zip`。

### iOS
- **Network Extension 架构**：主应用（`com.wmimo.app`）+ Packet Tunnel 扩展（`com.wmimo.app.wmimoService`）+ 控制中心与桌面小组件（`com.wmimo.app.wmimoWidget`），共享 App Group `group.com.wmimo.app`。
- **编译 Go 核心**：在具备 Xcode 与 Go 环境的 macOS 上运行：
  ```bash
  bash tool/build_apple_core.sh
  ```
  产出包含真机与模拟器架构的 `bind/apple/Libclash.xcframework`。

---

## 5. F-Droid / IzzyOnDroid 开源构建与上架

完整清单与审核说明见 [docs/FDROID_SUBMISSION.md](docs/FDROID_SUBMISSION.md)。

- **双风味隔离**：Android 提供 `standard`（GitHub Release）与 `fdroid`（F-Droid 纯源码风味）；`fdroid` 风味禁用 `dependenciesInfo`、剥离 `REQUEST_INSTALL_PACKAGES` 权限，并通过 `--dart-define=FDROID=true` 关闭应用内自更新与后台远程配置拉取。
- **纯 Dart FOSS 桩模块**：`third_party/flutter_js_fdroid_stub/` 与 `third_party/app_installer_fdroid_stub/` 替代含预编译二进制或自安装权限的插件。
- **源码准备与 Mihomo 交叉编译**：
  - `bash tool/prepare_fdroid_source.sh`：注入 FOSS 桩依赖并清理非源码文件（支持 `--strip-asn`）。
  - `bash tool/build_mihomo_android.sh --mihomo-src <path> --abi arm64-v8a --version v1.19.34 --ndk <ndk>`：使用 Android NDK Clang + Go 从上游源码交叉编译 `libwmimoService.so`。
- **元数据与配方**：Fastlane 元数据位于 `fastlane/metadata/android/`，F-Droid 构建配方模板位于 [fdroid/com.wmimo.app.yml](fdroid/com.wmimo.app.yml)。
- **本地 F-Droid 自测**：
  ```bash
  fdroid lint com.wmimo.app
  fdroid readmeta
  fdroid build -v -l com.wmimo.app
  fdroid scanner com.wmimo.app
  ```

---

## 6. 静态分析、测试与性能基准

完整基准数据见 [docs/BENCHMARKS.md](docs/BENCHMARKS.md)。

### 常用验证命令
```bash
# 静态分析（跳过 vendored example）
flutter analyze lib test third_party/libclash_vpn_service

# 运行全部单元测试与组件测试
flutter test

# 单独运行订阅解析性能基准（5,000 节点 Isolate 解析约 ~163 ms）
flutter test test/benchmark_profile_scale_test.dart

# 运行多语言完整性校验与报告
flutter test test/i18n_integrity_test.dart
dart run tool/verify_i18n.dart

# 运行 F-Droid 合规与元数据测试
flutter test test/fdroid_metadata_test.dart
```

---

## 7. 相关文档与参考索引

| 文档 | 说明 |
| :--- | :--- |
| [docs/APPLE_DEVELOPMENT.md](docs/APPLE_DEVELOPMENT.md) | macOS / iOS 架构、签名与打包详细说明 |
| [docs/FDROID_SUBMISSION.md](docs/FDROID_SUBMISSION.md) | F-Droid 官方主仓提交流程与合规清单 |
| [docs/BENCHMARKS.md](docs/BENCHMARKS.md) | 订阅解析吞吐基准与多语言完整度矩阵 |
| [docs/LICENSES_AND_COMPONENTS.md](docs/LICENSES_AND_COMPONENTS.md) | 核心组件与许可证架构说明 |
| [rust/README.md](rust/README.md) | Rust Workspace 模块与双重许可说明 |
| [SECURITY.md](SECURITY.md) | 安全策略、APK SHA-256 证书指纹与 Wintun 验签 |
| [THIRDPARTY_LICENSES.md](THIRDPARTY_LICENSES.md) | 第三方依赖许可证全文声明 |
