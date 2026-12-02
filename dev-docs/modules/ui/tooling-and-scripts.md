# `tool/` 自动化脚本工具箱与标准发版 Checklist 指南

> 本文档全面梳理 `tool/` 目录下的跨平台自动化脚本（内核拉取、F-Droid 源码级内核编译与净化、多端图标生成、多语言 README 生成、i18n 校验、五端安装包封包与 Release Notes 生成），并给出从改版本号到触发正式 Tag 发布的端到端标准发版 Checklist 与真实仓库坑点警示。

---

## 1. 模块定位与工具箱全景

`tool/` 目录承担了 Wmimo 从**开发准备 → 工程校验 → 资产生成 → 跨平台打包 → GitHub Release 聚合**的全链路自动化职责，是连接本地开发环境、F-Droid 开源构建与 `.github/workflows/release.yml` 流水线的核心基础设施：

- **内核与原生依赖治理**：
  - `tool/download_all_cores.dart` / `tool/download_core.ps1`：拉取并组装 Windows、macOS、Linux、Android 多架构 Mihomo 内核二进制与 Windows `wintun.dll`。
  - `tool/build_apple_core.sh` / `tool/build_mihomo_android.sh` / `tool/prepare_fdroid_source.sh` / `tool/patch_macos_deps.sh`：分别负责 Apple `Libclash.xcframework` 编译、Android F-Droid 纯源码内核编译与合规净化、Xcode 16 / Swift 6 依赖补丁。
- **工程资产与文档自动化**：
  - `tool/generate_all_icons.dart`：从单张源图自动抠图去黑边并生成 Flutter、Windows、Android（含 Adaptive Icon 与单色状态栏/磁贴剪影）、iOS、macOS、Web/Dashboard 全部图标资产。
  - `tool/generate_readmes.dart`：基于结构化规格数据同步生成 9 种语言的仓库根目录 `README*.md`。
- **本地化质量扫描**：
  - `tool/verify_i18n.dart`：统计多语言 JSON 键数量与完整度报告。
  - `tool/find_unlocalized.dart`：正则扫描 `lib/` 业务代码中遗漏 `i18n` 的硬编码 UI 文案。
- **跨平台封包与发布描述生成**：
  - `tool/package_macos.sh`、`tool/package_linux.sh`、`tool/package_windows.ps1`、`tool/package_ios.sh`：将 `flutter build` 产物注入核心二进制后封装为各平台标准安装包与便携包。
  - `tool/generate_release_notes.py`：汇总产物 SHA-256 校验和与选包指南，生成最终 GitHub Release 正文。

---

## 2. 核心源码文件映射

| 职责分类 | 文件路径 | 核心函数 / 配置字段 / 产物 |
| :--- | :--- | :--- |
| 全平台 Mihomo 内核下载器 | [download_all_cores.dart](../../../tool/download_all_cores.dart) | `kVersion`, `targets`, `getUrlCandidates`, `downloadBytes`, `lipo` 合并 |
| Windows x64 轻量核心下载 | [download_core.ps1](../../../tool/download_core.ps1) | `Invoke-WebRequest` 下载 `wmimoService.exe` |
| Apple XCFramework 构建 | [build_apple_core.sh](../../../tool/build_apple_core.sh) | `gomobile bind` 生成 `bind/apple/Libclash.xcframework` |
| Apple Go 桥接源码 | [libclash.go](../../../tool/apple_bridge/libclash.go) | 注入 Mihomo `./libclash` 供 `gomobile` 绑定 |
| Android F-Droid 内核编译 | [build_mihomo_android.sh](../../../tool/build_mihomo_android.sh) | `CGO_ENABLED=1`, `GOOS=android`, `-tags with_gvisor` 编译 `.so` |
| F-Droid 源码树净化 | [prepare_fdroid_source.sh](../../../tool/prepare_fdroid_source.sh) | 替换 `flutter_js`/`app_installer` 为纯 Dart stub，移除预编译二进制 |
| Xcode 16 依赖兼容补丁 | [patch_macos_deps.sh](../../../tool/patch_macos_deps.sh) | 修补 `WebAuthenticationSession.swift` `@objc` 协议声明 |
| 全平台图标资产生成器 | [generate_all_icons.dart](../../../tool/generate_all_icons.dart) | `unblackImage`, `createOpaqueMaster`, `createRoundIcon`, `createIco` |
| 9 语言 README 生成器 | [generate_readmes.dart](../../../tool/generate_readmes.dart) | `_ReadmeSpec`, `_renderReadme`, `_renderTable` |
| i18n 完整度统计脚本 | [verify_i18n.dart](../../../tool/verify_i18n.dart) | `flattenMap`, `locales`, 输出 Markdown 对齐表 |
| 未本地化字符串扫描脚本 | [find_unlocalized.dart](../../../tool/find_unlocalized.dart) | `patterns`, `ignored` 白名单正则扫描 |
| macOS 打包脚本 | [package_macos.sh](../../../tool/package_macos.sh) | `codesign` ad-hoc 签名、`ditto` Zip、`hdiutil` UDZO DMG |
| Linux 5 格式打包脚本 | [package_linux.sh](../../../tool/package_linux.sh) | `.tar.gz`, `.deb`, `.rpm`, `.pkg.tar.zst`, `.AppImage` |
| Windows 打包脚本 | [package_windows.ps1](../../../tool/package_windows.ps1) | 便携版 `.zip` 与 Inno Setup (`ISCC.exe`) 安装器 |
| iOS 打包脚本 | [package_ios.sh](../../../tool/package_ios.sh) | 校验 `.appex` 扩展并封装 `Wmimo-iOS-universal-<TAG>.ipa` |
| Release Notes 生成器 | [generate_release_notes.py](../../../tool/generate_release_notes.py) | `compute_sha256`, 生成 `RELEASE_NOTES.md` |
| Release CI 流水线 | [release.yml](../../../.github/workflows/release.yml) | `quality-gate`, `build-*`, `publish-release` |
| 版本与渠道配置（部分） | [pubspec.yaml](../../../pubspec.yaml), [app_utils.dart](../../../lib/app/utils/app_utils.dart), [build_time.dart](../../../lib/generated/build_time.dart) | `version`, `kDefaultFallbackVersion`, `getCoreVersion`, `buildDateTime` |
| 分发元数据与打包清单 | [SECURITY.md](../../../SECURITY.md), [PKGBUILD](../../../linux/packaging/arch/PKGBUILD), [setup.iss](../../../packaging/windows/setup.iss), [Runner.rc](../../../windows/runner/Runner.rc), [com.wmimo.app.yml](../../../fdroid/com.wmimo.app.yml) | `pkgver`, `MyAppVersion`, `VERSION_AS_NUMBER`, `Builds`, `CurrentVersion` |
| F-Droid / Fastlane 合规测试 | [fdroid_metadata_test.dart](../../../test/fdroid_metadata_test.dart) | 校验 `fastlane/metadata/android/*/changelogs/<build>.txt` 长度与格式 |

---

## 3. 全链路工具调度拓扑

```mermaid
flowchart TD
    subgraph Dev["本地开发与资产准备"]
        A1["tool/download_all_cores.dart<br/>拉取 Mihomo 内核与 Wintun DLL"]
        A2["tool/generate_all_icons.dart<br/>单源图生成 6 大平台图标"]
        A3["tool/generate_readmes.dart<br/>同步生成 9 种语言 README"]
        A4["tool/find_unlocalized.dart & verify_i18n.dart<br/>硬编码扫描与翻译完整度报告"]
    end

    subgraph Build["平台构建与环境适配"]
        B1["tool/patch_macos_deps.sh<br/>Xcode 16 Swift 兼容补丁"]
        B2["tool/build_apple_core.sh<br/>gomobile 编译 Libclash.xcframework"]
        B3["tool/prepare_fdroid_source.sh + build_mihomo_android.sh<br/>F-Droid 源码净化与 NDK 编译"]
    end

    subgraph Package["产物封包 (输出至 dist/)"]
        C1["tool/package_windows.ps1<br/>Portable Zip + Inno Setup .exe"]
        C2["tool/package_linux.sh<br/>tar.gz / deb / rpm / pkg.tar.zst / AppImage"]
        C3["tool/package_macos.sh<br/>Universal DMG + ditto Zip"]
        C4["tool/package_ios.sh<br/>No-Codesign IPA"]
    end

    subgraph Release["发布聚合 (.github/workflows/release.yml)"]
        D1["sha256sum * > SHA256SUMS.txt"]
        D2["tool/generate_release_notes.py<br/>生成选包指南与 SHA-256 折叠块"]
        D3["softprops/action-gh-release@v2<br/>发布 GitHub Release"]
    end

    A1 --> Build
    A1 --> Package
    B1 --> C3 & C4
    C1 & C2 & C3 & C4 --> D1 --> D2 --> D3
```

---

## 4. 核心脚本深度解析

### 4.1 内核下载与源码编译工具链

#### `tool/download_all_cores.dart`
以常量 `kVersion = 'v1.19.34'` 为基准，从 MetaCubeX 官方 Release 批量拉取并部署全平台 Mihomo 内核：
1. **多架构目标映射（`targets`）**：
   - **Windows**：`amd64` 解压至 `bind/windows/core/wmimoService.exe` 与 `build/windows/x64/runner/Release/wmimoService.exe`；`arm64` 解压至 `bind/windows/core_arm64/wmimoService.exe`。
   - **Android**：将 `arm64-v8`、`armv7`、`amd64` 的 `.gz` 分别解压为 `android/app/src/main/jniLibs/{arm64-v8a,armeabi-v7a,x86_64}/libwmimoService.so`。
   - **Linux**：解压至 `bind/linux/core/wmimoService` 与 `bind/linux/core_arm64/wmimoService`。
   - **macOS**：分别保存 `bind/macos/core/wmimoService_arm64` 与 `wmimoService_amd64`。
2. **双通道下载与镜像回退**：
   - `getUrlCandidates` 按顺序生成 4 个候选地址：GitHub 直连、`https://gh-proxy.com/`、`https://ghproxy.net/`、`https://github.moeyy.xyz/`。
   - `downloadBytes` 优先调用系统 `curl` / `curl.exe`（`-L -f -s -S --connect-timeout 15 --retry 2`），失败后无缝降级为 `dart:io` `HttpClient`（25s 响应超时、120s 流式读取超时）。
3. **幂等跳过与增量参数**：默认校验目标文件是否存在且大小 `>= 1 MiB`，已存在则跳过；传入 `--force` 或 `-f` 可强制覆盖重下。
4. **Wintun 与 Universal Binary 后处理**：
   - 自动下载 `wintun-0.14.1.zip` 并分发 `amd64` / `arm64` 架构的 `wintun.dll` 至 `bind/windows/core*/` 及 x64 Release 输出目录。
   - 若同时存在 macOS `arm64` 与 `amd64` 二进制，调用 `lipo -create -output bind/macos/core/wmimoService` 合成双架构胖二进制；在非 macOS 宿主上 `lipo` 不可用时则回退拷贝单架构。最后统一执行 `chmod 755` 赋予 Unix 可执行权限。

> [!TIP]
> 在 Windows 本地只需快速测试 x64 内核时，可直接运行轻量脚本 [download_core.ps1](../../../tool/download_core.ps1)（不依赖 Flutter/Dart 包解析）。

#### F-Droid 与 Apple 源码构建脚本
- [build_mihomo_android.sh](../../../tool/build_mihomo_android.sh)：供 F-Droid 可复现构建使用，接收 `--mihomo-src`、`--abi`（`arm64-v8a | armeabi-v7a | x86_64 | all`）、`--version`、`--ndk`、`--api`（默认 `26`）。通过 `CGO_ENABLED=1`、`GOOS=android`、`GOARCH` 与 `-tags with_gvisor`，并固定 `-trimpath -buildvcs=false` 与链接器时间戳 `-X github.com/metacubex/mihomo/constant.BuildTime=1970-01-01T00:00:00Z -buildid=` 确保产物二进制可复现。
- [prepare_fdroid_source.sh](../../../tool/prepare_fdroid_source.sh)：向 `pubspec.yaml` 的 `dependency_overrides:` 注入 `flutter_js` 与 `app_installer` 的纯 Dart FOSS stub（`third_party/flutter_js_fdroid_stub`、`third_party/app_installer_fdroid_stub`），清理 keystore 与 `bind/apple`、`bind/windows`、`android/libclash` 及 `jniLibs/*.so`，移除 `android/settings.gradle.kts` 中的 `include(":libclash")`，可选 `--strip-asn` 剔除 `assets/datas/ASN.mmdb`。
- [build_apple_core.sh](../../../tool/build_apple_core.sh)：克隆 Mihomo `v1.19.34` 并注入 [libclash.go](../../../tool/apple_bridge/libclash.go)，通过 `gomobile bind -target=ios,iossimulator,macos -bundleid=com.wmimo.app.libclash -ldflags="-s -w"` 生成 `bind/apple/Libclash.xcframework`。
- [patch_macos_deps.sh](../../../tool/patch_macos_deps.sh)：扫描 `$HOME/.pub-cache` 与 `third_party/` 下的 `WebAuthenticationSession.swift`，为 `presentationAnchor(for session: ASWebAuthenticationSession)` 补齐 `@objc` 标记并清理重复的 `ASWebAuthenticationPresentationContextProviding` 声明，规避 Xcode 16 / Swift 6 编译报错。

---

### 4.2 图标与文档资产自动化

#### `tool/generate_all_icons.dart`
基于纯 Dart `package:image` 实现，支持无外部图形软件的跨平台离线批量出图：
- **源图优先级**：优先取首个命令行参数 `args[0]`，否则依次查找 `tool/app_icon_source.jpg` 或 `assets/images/app_icon_1024.png`（若传入外部图片，会自动备份一份至 `tool/app_icon_source.jpg`）。
- **核心图像处理管道**：
  - `unblackImage`：从圆角矩形源图剥离外部黑底，识别中央白猫主体区域（`x ∈ [110, 910]`、`y ∈ [210, 890]`）保留原始白色，外围透明边缘将 RGB 统一锁死为品牌青（`kBrandR=8, kBrandG=187, kBrandB=223`, `#08BBDF`）并按蓝色通道计算 Alpha，避免下采样产生暗色锯齿边，产出 `masterMatted`。
  - `createOpaqueMaster`：在 `#08BBDF` 实色画布上合成 `masterMatted`，生成严格 100% 不透明的 `masterOpaque`（满足 iOS App Store 严禁图标包含 Alpha 通道的规范）。
  - `createRoundIcon`：亚像素距离抗锯齿圆形裁剪，输出 Android `ic_launcher_round.png`。
  - `createMonochromeSilhouette`：按红色通道提取纯白单色剪影（85% 居中留白），输出通知栏图标 `ic_statusbar.png`（48×48）与快捷磁贴 `ic_tile.png`（192×192）。
  - `createAdaptiveForeground` & `createTvBanner`：生成 `432×432`（65% 居中前景）Adaptive Icon 及 `ic_launcher_background.xml` / `mipmap-anydpi-v26/*.xml`，以及 `320×180` Android TV Banner。
  - `createIco` & `saveSvgWithPng`：原生手写 `ICONDIR`/`ICONDIRENTRY` 二进制头封装多尺寸 PNG 的 `.ico` 文件，并生成带 `<clipPath>` 圆角（`rx="115"`）的 Base64 内嵌 SVG。
- **覆盖目录**：`assets/images/` & `assets/demo/`（含彩/灰托盘 `.png` 与 `.ico`）、`windows/runner/resources/app_icon.ico`、`android/app/src/main/res/`、`ios/Runner/Assets.xcassets/`（21 个 AppIcon 尺寸 + 3 个 LaunchImage）、`macos/Runner/Assets.xcassets/AppIcon.appiconset/`，以及存在时自动更新 `web/` 与 `assets/zashboard/`。

#### `tool/generate_readmes.dart`
通过 `_ReadmeSpec` 数据类与 `_renderReadme` / `_renderTable` 模板引擎，同步渲染并覆盖根目录的 **9 份多语言 README**：
- `README.md`（English）、`README.zh-CN.md`、`README.zh-TW.md`、`README.ja.md`、`README.ko.md`、`README.ru.md`、`README.es.md`、`README.ar.md`、`README.fa.md`。
- 统一维护顶部语言导航栏、Shields 徽章、浅/暗双主题预览图、支持平台矩阵、核心能力矩阵、快速上手、源码构建命令、性能基准、安全与许可证、社区入口及致谢列表。

---

### 4.3 i18n 质量检查脚本

- **`tool/verify_i18n.dart`**：
  - 读取 `lib/i18n/<locale>.i18n.json`，通过 `flattenMap` 递归展开嵌套 JSON 为点分路径（如 `home.cards.title`），以 `zh-CN` 为基准集合输出 `Total Keys`、`Missing Keys` 与 `Completeness` Markdown 表格。
- **`tool/find_unlocalized.dart`**：
  - 遍历 `lib/`（排除 `lib/i18n/` 与协议转换文件 `subscription_converter`、`proxy_node_loader`、`node_region_helper`），跳过注释行后使用 5 条正则匹配 `Text('...')`、`TextSpan(text: '...')`、`tooltip: '...'`、`showAlertDialog(..., '...')`、`showSnackBar(SnackBar(content: Text('...')))`。
  - 通过 `ignored` 集合过滤单位（`ms`、`Mbps`、`KB/s`）、协议/模式名（`TUN`、`SOCKS5`、`DIRECT`、`Rule`）及纯符号/单字符，打印所有可疑硬编码行号以便人工迁移至 `t.*`。

---

### 4.4 平台打包脚本与 Release Notes 生成

| 脚本 | 输入产物路径 | 关键打包处理 | 输出路径（`dist/`） |
| :--- | :--- | :--- | :--- |
| `tool/package_macos.sh` | `build/macos/Build/Products/Release/Wmimo.app`（及候选目录） | 嵌入或 `lipo` 合并 `wmimoService` 至 `Contents/MacOS/`；`xattr -cr` 清理隔离属性；使用 `Runner.entitlements` 对 Frameworks、可执行文件与 `.app` 执行 `codesign --force --sign -`；`file` 自动识别 `universal`/`arm64`/`x64`；`ditto` 压缩 Zip；`hdiutil create -format UDZO -fs HFS+` 制作带 `/Applications` 软链的 DMG（内置 5 次重试及 `trap cleanup EXIT`） | `Wmimo-macOS-<arch>-<TAG>.zip`<br/>`Wmimo-macOS-<arch>-<TAG>.dmg` |
| `tool/package_linux.sh` | `build/linux/<arch>/release/bundle`（`x64` 或 `arm64`） | 注入 `bind/linux/core[_arm64]/wmimoService`；生成便携版 `install.sh`（自动执行 `pkexec`/`sudo setcap cap_net_admin,cap_net_bind_service=+ep`）；构建 `/opt/wmimo` + `com.wmimo.policy` + `postinst` 阶段目录打包 `.deb`（`dpkg-deb`）、`.rpm`（`fpm`）、`.pkg.tar.zst`（`fpm` + `bsdtar`）；构建 `AppDir` + 自定义 `AppRun` 并按需下载 `appimagetool-<arch>` 以 `APPIMAGE_EXTRACT_AND_RUN=1` 打包 `.AppImage` | `Wmimo-Linux-<arch>-<TAG>.tar.gz`<br/>`Wmimo-Linux-<arch>-<TAG>.deb`<br/>`Wmimo-Linux-<arch>-<TAG>.rpm`<br/>`Wmimo-Linux-<arch>-<TAG>.pkg.tar.zst`<br/>`Wmimo-Linux-<arch>-<TAG>.AppImage` |
| `tool/package_windows.ps1` | `build/windows/x64/runner/Release` | 拷贝 `bind/windows/core/wmimoService.exe` 与 `wintun.dll`；排除 `*.pdb` 输出干净便携目录并压制双名 Zip；自动定位 `ISCC.exe` 并传参 `/DMyAppVersion`、`/DMyAppArch=x64`、`/DSourceDir`、`/DOutputDir` 编译 [setup.iss](../../../packaging/windows/setup.iss) | `Wmimo-Windows-x64-<Tag>.zip`<br/>`Wmimo-Windows-x64-Portable-<Tag>.zip`<br/>`Wmimo-Windows-x64-Setup-v<rawVer>.exe` |
| `tool/package_ios.sh` | `build/ios/iphoneos/{Wmimo,Runner}.app`（及候选目录） | 校验 `PlugIns/wmimoService.appex` 与 `PlugIns/wmimoWidgetExtension.appex` 是否嵌入；`xattr -cr` 清理；拷入 `build/ios/Payload/` 后 `zip -r -y` 保留符号链接压缩为未签名 IPA（适配 TrollStore / AltStore / Sideloadly） | `Wmimo-iOS-universal-<TAG>.ipa` |
| `tool/generate_release_notes.py` | `release-assets/`（`CLI: <tag> <repo> <assets_dir> <output_file> [build_number]`） | 遍历制品目录（跳过隐藏文件与 `SHA256SUMS.txt`），以 `hashlib.sha256` 64 KiB 分块计算摘要，渲染包含 5 大平台「选包建议」与折叠 `<details>` SHA-256 列表的 Markdown | `<output_file>`（CI 中为 `RELEASE_NOTES.md`） |

---

## 5. 版本号同步清单与标准发版 Checklist

### 5.1 八大版本号与元数据同步矩阵

Wmimo 采用 `MAJOR.MINOR.PATCH+BUILD`（`pubspec.yaml`）与四段点分 `MAJOR.MINOR.PATCH.BUILD`（Git Tag `v1.4.5.1531`、桌面展示与安装包）双格式协同。发版升级版本时需逐一核对以下 8 处文件（以当前 `1.4.5+1531` 为参照）：

| 序号 | 文件路径 | 需同步的字段 / 路径 | 当前格式示例 | 作用说明 |
| :---: | :--- | :--- | :--- | :--- |
| **1** | [pubspec.yaml](../../../pubspec.yaml#L10) | `version:` | `1.4.5+1531` | **单一事实来源**：CI 解析 `--build-name` 与 `--build-number`，以及所有打包脚本未传 `TAG` 时的默认 Tag 推导均源于此 |
| **2** | [app_utils.dart](../../../lib/app/utils/app_utils.dart#L9) | `kDefaultFallbackVersion`（及 `getCoreVersion()`、`build_time.dart`） | `"1.4.5.1531"` | 平台信息读取异常时的兜底版本号；若升级 Mihomo 内核需同步 `getCoreVersion()` 与 `download_all_cores.dart` 的 `kVersion`；[build_time.dart](../../../lib/generated/build_time.dart) 记录静态构建日期 |
| **3** | [SECURITY.md](../../../SECURITY.md#L13-L49) | 支持通道表格、`apksigner` / `keytool` 验证命令示例 | `v1.4.x`、`Wmimo-Android-arm64-v8a-v1.4.5.1531.apk` | 若跨越主/次版本（如 `v1.5.x`）需更新第 1 节支持版本通道表与第 2 节验签示例文件名 |
| **4** | [PKGBUILD](../../../linux/packaging/arch/PKGBUILD#L3-L4) | `pkgver=`、`pkgrel=`（及可选 `sha256sums`） | `pkgver=1.4.5.1531`、`pkgrel=1` | Arch Linux AUR 打包配方，直接决定下载 URL 中的 `v${pkgver}` 路径 |
| **5** | [setup.iss](../../../packaging/windows/setup.iss#L9) | `#define MyAppVersion` | `"1.4.5.1531"` | Windows Inno Setup 脚本默认版本宏（CI 通过 `/DMyAppVersion` 覆写，本地直接用 IDE 编译依赖此值） |
| **6** | [Runner.rc](../../../windows/runner/Runner.rc#L66-L72) | `VERSION_AS_NUMBER`、`VERSION_AS_STRING` | `1,4,5,1531`、`"1.4.5.1531"` | Windows `.exe` 文件属性 `VS_VERSION_INFO` 的兜底版本宏（`FLUTTER_VERSION_*` 未定义时生效） |
| **7** | [com.wmimo.app.yml](../../../fdroid/com.wmimo.app.yml#L16-L46) | `Builds` 段 `versionName`/`versionCode`/`commit` + 底部 `CurrentVersion`/`CurrentVersionCode` | `1.4.5` / `1531` / `v1.4.5.1531` | F-Droid 构建配方与自动更新检查基准（升级内核时还需同步 `srclibs: mihomo@...` 与 `build_mihomo_android.sh --version`） |
| **8** | `fastlane/metadata/android/*/changelogs/` | `en-US/changelogs/<buildNumber>.txt` 与 `zh-CN/changelogs/<buildNumber>.txt` | `1531.txt` | F-Droid / IzzyOnDroid 更新日志，文件名**必须**与 `pubspec.yaml` 的 `+buildNumber` 严格一致 |

---

### 5.2 标准发版流程（Standard Release Checklist）

```mermaid
sequenceDiagram
    participant Dev as 开发者本地
    participant Repo as Git 仓库 / Fastlane
    participant CI as GitHub Actions (release.yml)
    participant GH as GitHub Releases

    Dev->>Dev: 1. 同步 8 处版本号与 build_time.dart
    Dev->>Dev: 2. 新增 fastlane en-US / zh-CN changelog (<build>.txt)
    Dev->>Dev: 3. 若改动 UI 文案/内核/README: 运行 slang, verify_i18n, generate_readmes
    Dev->>Dev: 4. 本地门禁: flutter analyze & flutter test (含 fdroid_metadata_test)
    Dev->>Repo: 5. git commit & push main
    Dev->>Repo: 6. git tag v<ver>.<build> && git push origin v<ver>.<build>
    Repo->>CI: 7. 触发 quality-gate (analyze + test)
    CI->>CI: 8. 并行构建 Windows(x64/arm64), Linux(x64/arm64), Android, macOS, iOS
    CI->>GH: 9. sha256sum + generate_release_notes.py 发布正式 Release
    Dev->>Repo: 10. (如发布 AUR) 核对 PKGBUILD sha256sums 并推送
```

**逐项可执行检查清单**：
- [ ] **Step 1：版本与内核核对** —— 按 5.1 节更新全部 8 处文件；确认 `pubspec.yaml` 的 `+buildNumber` 严格递增；若变更构建日期同步更新 [build_time.dart](../../../lib/generated/build_time.dart)。
- [ ] **Step 2：Fastlane 变更日志** —— 在 `fastlane/metadata/android/en-US/changelogs/` 与 `zh-CN/changelogs/` 创建 `<buildNumber>.txt`（均不得超过 **500 字符**）。
- [ ] **Step 3：生成物与文档同步** —— 若有文案修改执行 `dart run slang`；若修改了内核版本或 README 规格执行 `dart run tool/generate_readmes.dart`（先更新脚本内硬编码版本/语言数）；若有图标变更执行 `dart run tool/generate_all_icons.dart`。
- [ ] **Step 4：本地静态检查与全量测试** —— 依次运行以下命令确保零错误通过（尤其是 `i18n_integrity_test.dart` 与 `fdroid_metadata_test.dart`）：
  ```bash
  dart run slang
  flutter analyze lib test third_party/libclash_vpn_service
  flutter test
  ```
- [ ] **Step 5：推送代码与打 Tag 发布** —— 先推送代码至 `main` 确保 CI `ci.yml` 变绿，再推送 `v<MAJOR>.<MINOR>.<PATCH>.<BUILD>` 格式 Tag 触发 `release.yml`（也可通过 GitHub Actions `workflow_dispatch` 手动触发并指定 `tag_name`）。
- [ ] **Step 6：发布后校验** —— 在 GitHub Release 页面确认 6 大平台制品数量齐全、`SHA256SUMS.txt` 与 Release Notes 正常生成，并抽检 Android APK 签名指纹与 [SECURITY.md](../../../SECURITY.md) 一致。

---

## 6. 实操坑点与已知局限（源码实测）

1. **`fdroid/com.wmimo.app.yml` 底部版本字段滞后风险**：
   - 在当前仓库的 [com.wmimo.app.yml](../../../fdroid/com.wmimo.app.yml#L16-L46) 中，顶部 `Builds` 条目已更新至 `versionName: 1.4.5`、`versionCode: 1531`、`commit: v1.4.5.1531`，但末尾的 `CurrentVersion: 1.4.4` 与 `CurrentVersionCode: 1530` 尚未同步。发版前务必同时修改顶部 `Builds` 与底部 `CurrentVersion*`。
2. **`verify_i18n.dart` 与 `generate_readmes.dart` 尚未同步德语（`de`）及最新键数**：
   - `lib/i18n/` 已包含 10 种语言（各 998 个 key），但 [verify_i18n.dart](../../../tool/verify_i18n.dart#L5) 的 `const locales` 数组仍只列了 9 种语言（缺少 `'de'`），统计输出不会覆盖德语；此外该脚本不校验 `{param}` 插值一致性，完整校验应以 `flutter test test/i18n_integrity_test.dart` 为准（注：`i18n_integrity_test.dart` 同样需手动补入 `'de'`）。
   - [generate_readmes.dart](../../../tool/generate_readmes.dart) 目前仅生成 9 份 README（不含 `README.de.md`），且 `_ReadmeSpec` 文案中仍写着 `"9 languages × 898 keys"`；每次大版本发布或更新 Mihomo 内核前应先同步脚本内的硬编码字符串再执行生成。
3. **`package_windows.ps1` 本地脚本仅覆盖 `x64`，`arm64` 打包逻辑在 CI 中**：
   - [package_windows.ps1](../../../tool/package_windows.ps1#L21) 硬编码读取 `build/windows/x64/runner/Release` 并仅传 `/DMyAppArch=x64` 给 `setup.iss`。而 `.github/workflows/release.yml` 的 `build-windows` Job 会将 x64 构建产物复制一份后替换 `bind/windows/core_arm64/{wmimoService.exe,wintun.dll}`，再以 `/DMyAppArch=arm64` 编译 ARM64 安装包与 Zip。如需在本地打 ARM64 包需参照 `release.yml` 逻辑操作。
4. **`generate_release_notes.py` 的参数与标签前缀约定**：
   - 脚本签名为 `generate_release_notes.py <tag> <repo> <assets_dir> <output_file> [build_number]`，其中 `<repo>`（`sys.argv[2]`）与 `[build_number]`（`sys.argv[5]`）目前在脚本内部未参与渲染（仅作为位置参数占位）；同时脚本、Linux/macOS/iOS 打包脚本都会自动为缺少 `v` 前缀的 `TAG` 补全 `v`。
5. **macOS 与 Linux 本地打包的前置工具依赖**：
   - `package_macos.sh` 依赖宿主环境提供 `hdiutil`、`ditto`、`codesign`、`lipo`；若磁盘映像残留 `/Volumes/Wmimo` 挂载点脚本会强制 `hdiutil detach` 并重试 5 次。
   - `package_linux.sh` 生成 `.rpm` 与 `.pkg.tar.zst` 依赖 Ruby `fpm`（以及 Arch 包所需的 `bsdtar`），缺少时脚本会打印 `[Notice]` 并优雅跳过，但生成 `.AppImage` 时若当前目录没有 `appimagetool-<arch>` 会现场从 GitHub 下载（离线环境需预先放置到仓库根目录）。
6. **`download_all_cores.dart` 与 `app_utils.dart` 的 Mihomo 版本耦合**：
   - 升级 Mihomo 内核时，必须同时修改 `tool/download_all_cores.dart` 的 `kVersion`、`tool/download_core.ps1` 的 `$zipUrl`、`tool/build_apple_core.sh` 的 `MIHOMO_TAG`、`tool/build_mihomo_android.sh` 的默认 `MIHOMO_VERSION`、`fdroid/com.wmimo.app.yml` 的 `mihomo@...` 与 `--version`，以及 `lib/app/utils/app_utils.dart` 的 `getCoreVersion()`。

---

## 7. 常用验证与执行命令速查

```bash
# 1. 拉取全平台 Mihomo 内核与 Wintun DLL（加 --force 强制覆盖）
dart run tool/download_all_cores.dart

# 2. 重新生成全平台图标（默认读取 tool/app_icon_source.jpg）
dart run tool/generate_all_icons.dart

# 3. 检查未本地化硬编码文案 & 统计 i18n 完整度
dart run tool/find_unlocalized.dart
dart run tool/verify_i18n.dart

# 4. 同步生成 9 语言 README
dart run tool/generate_readmes.dart

# 5. 本地发版前全量门禁校验（含 F-Droid / Fastlane 元数据校验）
dart run slang
flutter analyze lib test third_party/libclash_vpn_service
flutter test test/fdroid_metadata_test.dart test/i18n_integrity_test.dart
flutter test

# 6. 各平台本地打包示例（在对应 OS 执行 flutter build --release 后）
bash tool/package_linux.sh v1.4.5.1531 x64
bash tool/package_macos.sh v1.4.5.1531
bash tool/package_ios.sh v1.4.5.1531
pwsh -File tool/package_windows.ps1 -Tag v1.4.5.1531
```
