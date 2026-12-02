# 第 1 步 — 从零搭建 Flutter 跨平台工程骨架与依赖体系

> 本文是 Wmimo「从零搭建教程」系列的第 1 篇，带你从环境初始化出发，搭建兼容 Windows / macOS / Linux / Android / iOS 五端、具备单实例守护、托盘管理、跨平台路径隔离与模块化生命周期编排的 Flutter 工程骨架。

## 1. 模块定位与边界

在 Wmimo 中，工程启动骨架层承担“在任何代理逻辑或 UI 渲染开始前，把跨平台运行环境、目录约定、本地依赖与模块初始化顺序立稳”的职责。它的核心边界如下：

- **向上支撑**：为 `HomeScreen`、系统托盘（`TrayListener`）与窗口控制器（`WindowListener`）提供统一的初始化完成回调与主题/多语言状态上下文。
- **向下隔离**：屏蔽 Windows 便携模式（Portable Mode）、Apple App Group 共享容器、Linux 发行版包格式（`pacman` / `deb` / `rpm` / `appimage`）以及桌面端单实例锁的平台差异。
- **不直接负责**：代理内核进程启动、TUN 网卡创建与订阅 YAML 解析（这些职责分别由 `VPNService`、`FlutterVpnService` 与 `ProfileManager` 承担，骨架层仅通过 `Biz.init(...)` 按拓扑序串联它们）。

---

## 2. 核心源码文件映射表

| 模块 / 文件 | 职责定位 | 源码路径 |
| :--- | :--- | :--- |
| 依赖与资源清单 | 声明 Flutter/Dart SDK 约束、第三方与本地 `third_party` 路径依赖、`assets` 资源 | [pubspec.yaml](../../pubspec.yaml) |
| 应用主入口与桌面生命周期 | 执行启动前置校验、桌面端单实例锁、`MyApp` 根组件、托盘菜单与退出清理 | [lib/main.dart](../../lib/main.dart) |
| 业务模块编排总线 | 定义 `Biz.init()` / `Biz.uninit()` 初始化拓扑与全局事件回调列表 | [lib/app/modules/biz.dart](../../lib/app/modules/biz.dart) |
| 跨平台路径解析器 | 统一解析 `profileDir()`、便携目录、App Group 目录、核心二进制及配置路径 | [lib/app/utils/path_utils.dart](../../lib/app/utils/path_utils.dart) |
| 平台与发行版识别工具 | 提供 `isPC()`、`isMobile()` 与 Linux `getLinuxPackageType()` 检测 | [lib/app/utils/platform_utils.dart](../../lib/app/utils/platform_utils.dart) |
| 应用标识与版本常量 | 提供 `AppUtils.getId()`、`getGroupId()`、`getBundleId()` 等元信息 | [lib/app/utils/app_utils.dart](../../lib/app/utils/app_utils.dart) |
| 启动命令行参数常量 | 定义自启动参数 `--launch_startup` | [lib/app/utils/app_args.dart](../../lib/app/utils/app_args.dart) |

---

## 3. 从零搭建步骤

### 第 1 步：初始化工作区与工具链

根据 [pubspec.yaml](../../pubspec.yaml) 的约束，工程要求 **Dart SDK `>=3.12.2 <4.0.0`** 与 **Flutter `>=3.35.0`**。在全新环境克隆仓库后，依次执行以下命令完成依赖拉取与 i18n 代码生成：

```bash
# 1. 克隆仓库并进入根目录
git clone https://github.com/aimy1/Wmimo.git && cd Wmimo

# 2. 拉取 pub 依赖（含 third_party 本地包与 git override）
flutter pub get

# 3. 生成 slang 多语言绑定（输出 lib/i18n/strings.g.dart）
dart run slang

# 4. 生成 json_serializable 序列化代码（如 clash_config.g.dart）
dart run build_runner build --delete-conflicting-outputs
```

> [!TIP]
> `pubspec.yaml` 中配置了 `enable-swift-package-manager: false`，保证 Apple 端统一通过 CocoaPods 管理原生依赖；若需重新生成五端应用图标，可执行 `dart run flutter_launcher_icons`。

### 第 2 步：规划本地与 Git 覆盖依赖体系

在搭建自己的跨平台 Flutter 客户端时，Wmimo 的 [pubspec.yaml](../../pubspec.yaml) 展示了一种非常实用的混合依赖组织方式：

1. **本地 `third_party/` 包解耦核心能力**：
   - `libclash_vpn_service`（路径：`third_party/libclash_vpn_service`）：统一封装 Mihomo 内核进程拉起、系统代理设置与移动端原生通道。
   - `webdav_client_plus`（路径：`third_party/webdav_client_plus`）：WebDAV 配置备份同步。
   - `move_to_background`（路径：`third_party/move_to_background`）：移动端返回键退至后台。
   - `board_service`（路径：`third_party/board_service`）：面板服务与加解密工具（如 `Crypto`）。
2. **使用 `dependency_overrides` 精准修复桌面端兼容性**：
   - 通过 `flutter_inappwebview_linux_stub` 为 Linux 提供编译期桩实现，避免无 WebView 运行时导致桌面构建失败。
   - 通过 KaringX 定制分支固定 `window_manager`（`bf21977eaa4e6035b1d81e249f91525a74f86ffd`）与 `flutter_inappwebview`（`8da513f6003fef0830e57a999a38211feb949eb8`）。
   - 显式锁定 `protocol_handler: 0.1.6` 与 `launch_at_startup: 0.2.2`（源码注释明确提示更高版本在 Windows 退出或 `StartupApproved` 注册表项上存在阻塞/异常）。
3. **按平台声明 `assets`**：
   - `assets/datas/geoip.zip`、`assets/datas/geosite.zip` 覆盖五端，而 `assets/datas/ASN.mmdb` 通过 `platforms: [windows, linux, macos, android]` 排除 iOS，以控制 iOS Packet Tunnel 扩展包体与内存占用。

### 第 3 步：建立跨平台路径与运行目录规范

代理客户端需要读写订阅 YAML、内核配置、日志、Geo 数据库与可执行服务文件，因此必须先落盘一套确定性的目录解析器。参考 [lib/app/utils/path_utils.dart](../../lib/app/utils/path_utils.dart)，最小核心结构如下：

```dart
class PathUtils {
  static String _profileDir = "";
  static bool _portableMode = false;

  /// Windows 下若可执行文件同级存在可写的 portable/ 目录，则启用便携模式
  static Future<String> profileDir() async {
    if (_profileDir.isNotEmpty) return _profileDir;

    if (Platform.isWindows) {
      final portable = Directory(path.join(exeDir(), "portable"));
      if (await portable.exists()) {
        final testDir = Directory(path.join(portable.path, "__test_dir__"));
        await testDir.create(recursive: true);
        await testDir.delete();
        _profileDir = portable.path;
        _portableMode = true;
        return _profileDir;
      }
    }

    _profileDir = await profileDirNonPortable();
    return _profileDir;
  }

  /// 非便携模式：优先 Apple App Group 共享容器，其次 ApplicationSupport/<appId>
  static Future<String> profileDirNonPortable() async {
    Directory? shared = await FlutterVpnService.getAppGroupDirectory(
      AppUtils.getGroupId(), // "group.com.wmimo.app"
    );
    if (shared != null) {
      if (!await shared.exists()) await shared.create(recursive: true);
      return shared.path;
    }
    Directory appSupport = await getApplicationSupportDirectory();
    String dirPath = path.join(appSupport.path, AppUtils.getId()); // "com.wmimo.app"
    Directory dir = Directory(dirPath);
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir.path;
  }
}
```

这套路径约定同时决定了后续所有配置文件的落盘位置：
- 订阅目录：`profilesDir()` → `<profileDir>/profiles`
- 覆写补丁目录：`profilePatchsDir()` → `<profileDir>/profilePatchs`
- 运行时核心配置：`serviceCorePatchFinalPath()` → `<profileDir>/service_core_patch_final.json`
- 服务守护日志：`serviceLogFilePath()` → `<profileDir>/service_core.log`
- 核心可执行路径：`serviceExePath()` 会在 Windows（区分 `arm64` / `x64`）、macOS（依次探测 `MacOS/wmimoService`、`Frameworks/` 与 `bind/macos/core/wmimoService_{arm64,amd64}`）与 Linux（`exeDir()/wmimoService`）中按候选优先级查找。

### 第 4 步：实现应用启动序列与单实例锁

在 [lib/main.dart](../../lib/main.dart) 中，`main(List<String> args)` 到 `Biz.init(...)` 的初始化被严格划分为“渲染前轻量同步/异步初始化”和“UI 挂载后业务模块初始化”两个阶段。

```mermaid
flowchart TD
    A["main(args) 入口"] --> B["WidgetsFlutterBinding & ImageCache 限额"]
    B --> C["LocaleSettings & VPNService.initABI()"]
    C --> D["RemoteConfigManager / SettingManager / Theme 同步"]
    D --> E{"PlatformUtils.isPC()?"}
    E -- "是 (生产环境)" --> F["_ensureSingleInstanceOrExit()"]
    F -- "已有实例" --> G["focus(args) 传递 DeepLink 并 exit(0)"]
    F -- "首个实例" --> H["run(args) 安装环境与路径检查"]
    E -- "否 (移动端)" --> H
    H --> I{"startFailedReason == null?"}
    I -- "否" --> J["展示 LaunchFailedScreen"]
    I -- "是" --> K["runApp(MyApp) -> HomeScreen"]
    K --> L["MyAppState._init() -> Biz.init(_launchAtStartup)"]
    L --> M["ClashSettingManager -> ProfileManager -> ProfilePatchManager -> DiversionTemplateManager -> ChainProxyManager -> VPNService"]
    M --> N["触发 onEventInitFinish & initAllFinish()"]
```

在编写 `main.dart` 时，有三个关键设计值得直接复刻：

1. **ImageCache 内存封顶**：
   ```dart
   PaintingBinding.instance.imageCache.maximumSize = 150;
   PaintingBinding.instance.imageCache.maximumSizeBytes = 30 << 20; // 30 MiB
   ```
   防止节点列表、内置 WebView 或国家/地区资源导致桌面端或移动端内存持续膨胀。
2. **启动环境安全校验（`run(args)`）**：
   - `PlatformUtils.isPC()` 下检查进程可执行文件名是否合法（必须匹配 `PathUtils.getExeName()`、`wmimo.exe` 或 `wmimo`）。
   - macOS 生产包若直接从 `/Volumes/`（DMG 只读镜像内）运行，设置 `StartFailedReason.invalidInstallPath` 并提示用户移至“应用程序”。
   - Windows 拒绝从 `UNC/` 网络路径或系统临时目录（`getTemporaryDirectory()`）直接运行，且校验 `VersionHelper.instance.majorVersion >= 10`（需 Windows 10 及以上）。
3. **桌面单实例防重入（`_ensureSingleInstanceOrExit()`）**：
   ```dart
   FlutterSingleInstance.processName = AppUtils.getId(); // 避免 Linux AppImage 路径变化导致锁失效
   FlutterSingleInstance.onFocus = (metadata) {
     // 解析 args 中的 wmimo:// 或 clash:// Scheme 并回调 Biz.onEventSingletonInstance
   };
   final isFirst = await singleInstance.isFirstInstance(
     maxRetries: Platform.isLinux ? 5 : 1,
     retryInterval: const Duration(milliseconds: 250),
   );
   if (!isFirst) {
     await singleInstance.focus({"args": processArgs});
     exit(0);
   }
   ```

### 第 5 步：构建模块化初始化总线 `Biz`

`Biz`（[lib/app/modules/biz.dart](../../lib/app/modules/biz.dart)）采用无状态静态门面模式，负责按依赖顺序初始化与反初始化各核心模块，并通过回调列表广播生命周期事件：

- **初始化顺序（`Biz.init`）**：
  1. `ClashSettingManager.init()`：加载核心配置并绑定 `ClashHttpApi` 端口/密钥回调，释放 Geo 资源。
  2. `ProfileManager.init()`：加载 `profiles.json` 并扫描 `profiles/` 目录。
  3. `ProfilePatchManager.init()`：加载 YAML/JS 覆写规则。
  4. `DiversionTemplateManager.init()`：加载分流规则模板与策略组模板。
  5. `ChainProxyManager.init()`：加载 `chain_proxies.json` 多跳链式代理配置。
  6. `VPNService.init()`：初始化端口防火墙、开机自启、`CoreWatchdog` 与残留代理清理。
- **双路汇合点（`initAllFinish()`）**：只有当后台模块（`_initFinish = true`）与首页首屏（`Biz.initHomeFinish()` 设置 `_initHomeFinish = true`）均就绪时，才会触发 `onEventInitAllFinish`，避免启动弹窗或自连逻辑抢跑。
- **对称清理（`Biz.uninit()`）**：退出时逆序释放 `BoardProviderNoticeManager`、`RemoteConfigManager`、`AutoUpdateManager`、`AppLifecycleStateNofity`、`VPNService`（在 PC 端会自动 `stop()` 内核进程）、`ProfilePatchManager`、`ProfileManager`、`DiversionTemplateManager` 与 `ClashSettingManager`。

---

## 4. 关键状态流转与跨平台细节

### 桌面托盘与窗口托管（`MyAppState`）

在 `MyAppState.initState()` 中，针对桌面端（`PlatformUtils.isPC()`）会注册 `windowManager.setPreventClose(true)` 与 `TrayListener`：
- 点击关闭按钮（`onWindowClose`）不会直接杀掉进程，而是立即保存 `WindowStateManager` 与 `SettingManager`，调用 `windowManager.hide()` 隐藏到系统托盘。
- Windows 托盘图标必须使用 `.ico`（`grey_tray.ico` / `tray.ico`），macOS 与 Linux 使用 `.png`（macOS 开启 `isTemplate: true` 适配状态栏深浅色，Linux 下因部分桌面环境托盘刷新限制，每次切换状态前会先执行 `trayManager.destroy()` 再重建）。
- 仅在 macOS 上订阅 `Biz.onEventTrafficChanged` 并通过 `trayManager.setTitle("$traffic $speed")` 在菜单栏实时展示网速。

### 平台识别与 Linux 特殊环境变量

- `PlatformUtils.getLinuxPackageType()` 通过编译期 `--dart-define=PACKAGE_TARGET=...` / `CHANNEL=...`、运行期环境变量以及特征文件（`/usr/bin/pacman`、`/usr/bin/dpkg`、`/usr/bin/rpm`、`APPIMAGE`）识别 `pacman`、`deb`、`rpm` 或 `appimage`，从而决定更新策略与托盘/路径行为。
- `lib/main.dart` 还保留了 `WMIMO_ROTATE_180=1` 环境变量判断（`linuxRotate180Fix`），用于在部分倒置显示的 Linux 掌机/设备上通过 `RotatedBox(quarterTurns: 2)` 修正画面方向。

---

## 5. 常见坑点与调试验证命令

### 常见坑点

1. **`_ensureSingleInstanceOrExit()` 在调试模式不拦截**：该方法开头判断了 `const bool.fromEnvironment("dart.vm.product")`，因此 `flutter run` Debug 模式下允许多开，只有在 `--release` / `--profile` 生产构建中才会触发单实例退出。
2. **Windows 便携模式未生效**：`PathUtils.profileDir()` 不仅检查 `<exeDir>/portable` 是否存在，还会尝试在其中创建并删除 `__test_dir__`；若应用安装在 `C:\Program Files\` 等受保护目录且无管理员写入权限，会自动回退到 `AppData\Roaming\com.wmimo.app`。
3. **忘记运行 `slang` 或 `build_runner`**：修改 `lib/i18n/*.i18n.json` 或 `clash_config.dart` 后，若未重新生成 `strings.g.dart` 与 `clash_config.g.dart`，会导致编译报错。

### 调试与验证命令

```bash
# 检查工程依赖与静态分析
flutter pub get
flutter analyze lib test third_party/libclash_vpn_service

# 验证多语言完整性（10 种语言 key 对齐检查）
flutter test test/i18n_integrity_test.dart

# 桌面端本地调试运行（Linux / Windows / macOS 按当前宿主系统启动）
flutter run
```

<!-- tutorial-nav -->

---

[教程目录](README.md) · 下一篇：[02 · 集成 Mihomo 核心](02-mihomo-core-integration.md) →
