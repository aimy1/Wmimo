# 国际化（i18n）、捐赠页面、自动化测试体系与 CI/CD 发布流

> 本文档解析 Wmimo 基于 `slang` 的 10 语言国际化体系、捐赠页面（`DonateScreen`）多渠道架构、全仓 40 个自动化测试文件组织，以及 `.github/workflows/ci.yml` 与 `.github/workflows/release.yml` 跨平台构建发布流水线。

---

## 1. 模块定位与边界

- **国际化（`lib/i18n/`）**：采用 `slang` 4.18.0（+ `slang_flutter`）驱动强类型 Dart 翻译代码生成，涵盖 10 种语言（`ar`、`de`、`en`、`es`、`fa`、`ja`、`ko`、`ru`、`zh-CN`、`zh-TW`），每语言 998 个 Key（共计 9,980 条本地化字符串），以 `en` 为基础 locale（`part 'strings_en.g.dart'`），其余 9 种语言采用 `deferred as` 懒加载。
- **捐赠页面（`DonateScreen`）**：支持可配置多渠道（`DonateChannel`）、响应式宽屏双栏（`>= 740px`）/ 紧凑单栏布局、一键复制钱包地址与 2.2 秒状态反馈、点击二维码弹出高清放大弹窗。
- **自动化测试体系（`test/`）**：共 40 个 `*_test.dart` 文件，覆盖核心配置持久化、代理节点解析、网络诊断、测速引擎、主题/TV/快捷键、引导流、i18n 完整性及桌面小组件等模块。
- **CI / CD（`.github/workflows/`）**：
  - `ci.yml`：每次 `push` / `pull_request` 至 `main` 时执行 `dart run slang`、`flutter analyze` 与 `flutter test`。
  - `release.yml`：以 `quality-gate` 为前置门禁，并行构建 6 大平台产物（Windows x64/arm64、Linux x64、Linux arm64、Android 分 ABI + Universal APK、macOS Universal DMG/Zip、iOS No-Codesign IPA），最终汇聚至 `publish-release` 生成 SHA256 校验和并发布 GitHub Release。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 翻译生成入口与语言枚举 | [strings.g.dart](../../../lib/i18n/strings.g.dart) | `AppLocale`, `Translations`, `LocaleSettings`, `TranslationProvider`, `AppLocaleUtils` |
| 10 语言 JSON 源文件 | `lib/i18n/*.i18n.json` | `en`, `zh-CN`, `zh-TW`, `ja`, `ko`, `ru`, `es`, `de`, `fa`, `ar`（各 998 keys） |
| 语种选择设置页 | [language_settings_screen.dart](../../../lib/screens/language_settings_screen.dart) | `LanguageSettingsScreen` |
| 捐赠页与渠道模型 | [donate_screen.dart](../../../lib/screens/donate_screen.dart) | `DonateScreen`, `DonateChannel` |
| 翻译完整性与一致性测试/脚本 | [i18n_integrity_test.dart](../../../test/i18n_integrity_test.dart), [verify_i18n.dart](../../../tool/verify_i18n.dart) | — |
| 捐赠页组件测试 | [donate_screen_test.dart](../../../test/donate_screen_test.dart) | — |
| PR 持续集成工作流 | [ci.yml](../../../.github/workflows/ci.yml) | `analyze-and-test` |
| 多平台自动构建与发布工作流 | [release.yml](../../../.github/workflows/release.yml) | `quality-gate`, `build-*`, `publish-release` |

---

## 3. 国际化体系（`lib/i18n/`）

### 3.1 `slang` 懒加载与上下文切换机制

- **Base Locale 与 Deferred Loading**：在 [strings.g.dart](../../../lib/i18n/strings.g.dart) 中，`AppLocale.en` 作为基础语言直接通过 `part 'strings_en.g.dart'` 内联打包；而 `ar`、`de`、`es`、`fa`、`ja`、`ko`、`ru`、`zhCn`、`zhTw` 均通过 `deferred as l_xx` 延迟加载，调用 `LocaleSettings.setLocale(...)` 时触发 `await l_xx.loadLibrary()`。
- **两种访问模式**：
  - `t` 全局 getter：适用于非 Widget 逻辑层（如 `NetworkDiagnostics`、`SettingManager`）。
  - `Translations.of(context)` / `context.t`：依赖根部的 `TranslationProvider`，语言切换时自动触发监听页面重建。
- **原生端语言同步**：在 [main.dart](../../../lib/main.dart) 启动阶段和 `LocaleSettings.getLocaleStream()` 监听回调中，Android 端通过 `MethodChannel('com.wmimo.app/native_helper')` 调用 `setAppLocale` 与 `updateNotification` 同步前台通知文案。

### 3.2 翻译完整性校验（`i18n_integrity_test.dart`）

1. **Key 100% 对齐校验**：递归扁平化所有 JSON 键路径，断言与基准语言（`zh-CN`，998 keys）零缺失、数量 100% 一致。
2. **占位符参数一致性校验**：使用正则 `\{([a-zA-Z0-9_]+)\}` 提取 `en` 文案中的命名插值参数，核验所有语种的占位符集合与英文完全一致，防止运行时或生成期参数不匹配。
3. **当前实测统计**：10 个 `*.i18n.json` 文件均包含精确的 `998` 个叶子 key（`strings.g.dart` 头部注释记录 `Locales: 10`、`Strings: 9980 (998 per locale)`）。

> [!NOTE]
> `lib/i18n/` 已包含德语 `de.i18n.json`（共 10 种语言），但 `test/i18n_integrity_test.dart` 与 `tool/verify_i18n.dart` 中的 `const locales` 列表目前仍只列举了 9 种语言（尚未将 `'de'` 加入数组）。扩展校验覆盖时需同步补全 `'de'`。

---

## 4. 捐赠页面架构（`DonateScreen`）

`DonateScreen` 通过数据驱动的 `DonateChannel` 模型解耦支付渠道信息与 UI 渲染：

- **渠道配置模型（`DonateChannel`）**：包含 `id`、`currency`、`currencyName`、`networkName`、`walletAddress`、`qrAssetPath`、`accentColor`。默认渠道 `defaultChannels` 配置了 `USDT · APTOS` 主网地址及静态二维码资源 `assets/images/donate_qr.png`。当传入多个 `channels` 时自动在顶部展示可横向滑动的渠道切换器（`_buildChannelSelector`）。
- **自适应断点布局（`_kWideBreakpoint = 740.0`）**：
  - 宽屏（`donate_wide_layout`）：最大 `840px` 双栏布局（左栏 `flex: 11` 展示标题、致谢文案、币种/主网规格卡与安全提示；右栏 `flex: 10` 展示二维码舞台、可点击/可划选地址框与复制按钮）。
  - 窄屏（`donate_compact_layout`）：最大 `480px` 单栏纵向流式布局。
- **交互细节**：
  - 点击二维码区域（`Key('donate_qr_stage')`）弹出带白底圆角边框的放大二维码 `Dialog`（尺寸钳位 `200~268px`），内嵌直接复制并关闭按钮。
  - 点击地址卡片或底部按钮均调用 `_copyAddress`，复制地址至剪贴板并触发 2.2 秒绿色成功状态切换（`_copiedResetTimer`）。

---

## 5. 自动化测试体系（`test/`）

`test/` 目录下共 40 个单元测试与 Widget 测试文件，按职责划分为五大类别：

| 测试类别 | 代表测试文件 | 核心验证目标 |
| :--- | :--- | :--- |
| **主题、导航与引导** | `theme_test.dart`, `onboarding_flow_test.dart`, `user_agreement_screen_test.dart`, `desktop_window_caption_bar_test.dart`, `ui_animations_test.dart`, `header_search_bar_alignment_test.dart` | 设计令牌、原子写回滚、引导流程双向切换、无边框标题栏 |
| **首页与平台适配** | `home_cards_manager_test.dart`, `sidebar_traffic_card_test.dart`, `vpn_sidebar_status_test.dart`, `side_by_side_layout_test.dart`, `settings_and_home_cards_test.dart`, `tv_mode_test.dart`, `app_hotkey_manager_test.dart`, `desktop_autostart_test.dart`, `home_widget_service_test.dart`, `perapp_android_screen_test.dart` | 卡片排序折叠、侧边栏流量/VPN 状态、TV 弹窗输入防重入、桌面自启与快捷键 |
| **代理、规则与测速诊断** | `proxy_group_test.dart`, `node_region_helper_test.dart`, `region_scroll_test.dart`, `chain_proxy_test.dart`, `chain_proxy_manager_test.dart`, `bypass_domain_test.dart`, `tun_stack_mips_test.dart`, `logs_screen_test.dart`, `network_diagnostics_test.dart`, `speed_test_optimization_test.dart`, `ip_info_test.dart`, `profiles_search_test.dart`, `benchmark_profile_scale_test.dart` | YAML 解析性能、地区识别、滚轮拖拽、链式代理、日志解析、5 级诊断与测速表盘 |
| **系统服务与生命周期** | `auto_update_test.dart`, `backup_and_sync_test.dart`, `platform_features_test.dart`, `architectural_refactoring_test.dart`, `phase1_enhancements_test.dart`, `phase2_features_test.dart` | 自动更新版本比对、WebDAV/iCloud 备份、跨平台特性回归 |
| **工程合规与本地化** | `i18n_integrity_test.dart`, `donate_screen_test.dart`, `about_screen_license_test.dart`, `brand_vector_icon_test.dart`, `fdroid_metadata_test.dart` | 翻译零缺失与占位符一致、开源许可证展示、F-Droid 元数据合规 |

---

## 6. CI/CD 构建与跨平台发布流

### 6.1 `release.yml` 全链路拓扑

```mermaid
flowchart TD
    Trigger["触发: push tag 'v*' 或 workflow_dispatch"] --> Gate["quality-gate (ubuntu-latest)<br/>dart run slang -> flutter analyze -> flutter test"]

    Gate --> Win["build-windows (windows-latest)<br/>Inno Setup + Zip (x64 & arm64)"]
    Gate --> LinX64["build-linux (ubuntu-latest)<br/>tool/package_linux.sh (Deb/RPM/AppImage/Arch/Tarball)"]
    Gate --> LinArm["build-linux-arm64 (ubuntu-24.04-arm)<br/>源码编译 Flutter 3.47.9 + package_linux.sh arm64"]
    Gate --> And["build-android (ubuntu-latest)<br/>standard flavor split-per-abi + universal APK"]
    Gate --> Mac["build-macos (macos-latest)<br/>patch_macos_deps.sh + package_macos.sh (Universal DMG/Zip)"]
    Gate --> iOS["build-ios (macos-latest)<br/>--no-codesign + package_ios.sh (Sideload/TrollStore IPA)"]

    Win & LinX64 & LinArm & And & Mac & iOS --> Pub["publish-release (ubuntu-latest)<br/>sha256sum -> generate_release_notes.py -> softprops/action-gh-release"]
```

### 6.2 各平台关键构建细节

1. **统一前置准备**：所有构建 Job 均固定 Flutter `3.47.9`（stable），依次执行 `flutter pub get` → `dart run slang` → `dart run tool/download_all_cores.dart`（拉取多平台 Mihomo 内核二进制），并从 `pubspec.yaml` 自动解析 `--build-name` 与 `--build-number`。
2. **Windows（`build-windows`）**：打包完成后将 `bind/windows/core/wmimoService.exe` 与 `wintun.dll`（及 `core_arm64/` 对应 ARM64 变体）注入输出目录，调用 Inno Setup（`ISCC.exe` + `packaging/windows/setup.iss`）编译安装程序并压缩便携版 Zip。
3. **Linux（`build-linux` & `build-linux-arm64`）**：释放 GitHub Runner 磁盘空间后安装 `libgtk-3-dev`、`libayatana-appindicator3-dev`、`libkeybinder-3.0-dev`、`libsecret-1-dev`、`fpm`（Ruby gem）等；编译时追加 `-Wno-error -Wno-deprecated-declarations` 规避严格告警中断，由 `tool/package_linux.sh` 统一打包多种发行版格式。
4. **Android（`build-android`）**：优先从 `secrets.ANDROID_KEYSTORE_BASE64` 解码还原签名证书（若缺失则自动通过 `keytool` 生成占位 release keystore），并通过 Gradle init script 与注入 `flutter_tools/gradle/settings.gradle.kts` 强制限定 Google/MavenCentral/GradlePluginPortal 仓库，产物同时包含 `arm64-v8a`、`armeabi-v7a`、`x86_64` 分包与 `universal` 全量包。
5. **macOS & iOS（`build-macos` & `build-ios`）**：关闭 Swift Package Manager（`flutter config --no-enable-swift-package-manager`），执行 `tool/patch_macos_deps.sh` 修复 Xcode 16 依赖兼容性，在禁用代码签名（`CODE_SIGNING_REQUIRED=NO`、`CODE_SIGN_IDENTITY="-"`/`""`）下构建并通过 `tool/package_macos.sh` / `tool/package_ios.sh` 封包。
6. **发布聚合（`publish-release`）**：需等待 `quality-gate` 与全部 6 个构建 Job 通过后执行，汇总 `release-assets/*`，生成 `SHA256SUMS.txt` 并调用 `python3 tool/generate_release_notes.py` 生成 Release Notes 后推送正式 GitHub Release。

---

## 7. 跨平台注意点与验证命令

### 常见坑点
1. **修改 `.i18n.json` 后必须重新生成**：更新任意语言 JSON 后若未运行 `dart run slang`，`strings_*.g.dart` 不会更新，CI 虽会自动生成，但本地提交应保证生成的 `.g.dart` 与 JSON 同步。
2. **`flutter analyze` 范围一致性**：`ci.yml` 与 `release.yml` 均显式检查 `flutter analyze lib test third_party/libclash_vpn_service`，提交前需保持三处均零 error/warning。
3. **macOS `flutter-action` 网络重试**：`release.yml` 在 `build-macos` 与 `build-ios` 中专门为 `subosito/flutter-action@v2` 配置了 `continue-on-error: true` + 失败自动重试步骤，以应对 macOS Runner 偶发的网络拉取抖动。

### 调试与验证命令

```bash
# 重新生成 10 语言强类型翻译代码
dart run slang

# 生成 i18n 完整度统计表与运行 i18n 完整性单测
dart run tool/verify_i18n.dart
flutter test test/i18n_integrity_test.dart

# 运行捐赠页多视口布局与二维码弹窗测试
flutter test test/donate_screen_test.dart

# 执行与 CI 一致的全量静态分析与自动化测试套件
flutter analyze lib test third_party/libclash_vpn_service
flutter test
```
