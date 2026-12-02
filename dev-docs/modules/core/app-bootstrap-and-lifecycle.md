# 应用启动引导与生命周期（App Bootstrap & Lifecycle）

本文档深入解析 Wmimo 客户端从进程启动、单实例保护、预检校验、业务模块初始化到系统托盘/窗口生命周期管理、URL Scheme 注册与本地键值持久化的完整实现。

## 1. 模块定位与架构边界

应用启动与生命周期管理层位于整个客户端的最外层（UI 宿主页 `HomeScreen` 之前），负责以下职责边界：

- **进程级入口与预检**：[lib/main.dart](../../../lib/main.dart) 中的 `main()` 与 `run()` 负责绑定初始化、多语言加载、日志系统、桌面单实例互斥、安装路径与系统版本校验。
- **业务编排总线**：[lib/app/modules/biz.dart](../../../lib/app/modules/biz.dart) 中的 `Biz` 维护全局业务模块初始化顺序（`Biz.init`）、两阶段就绪屏障（`initAllFinish`）以及退出/VPN 状态/流量/节点选中的事件分发。
- **生命周期状态分发器**：[lib/app/utils/app_lifecycle_state_notify.dart](../../../lib/app/utils/app_lifecycle_state_notify.dart) 中的 `AppLifecycleStateNofity`（注意源码类名为 `Nofity`）将 Flutter 原生 `AppLifecycleState` 与桌面窗口隐藏/最小化/托盘恢复事件统一抽象为前后台通知。
- **系统协议注册**：[lib/app/utils/system_scheme_utils.dart](../../../lib/app/utils/system_scheme_utils.dart) 中的 `SystemSchemeUtils` 负责 `wmimo://` 与 `clash://` Deep Link 的跨平台注册与校验。
- **轻量持久化存储**：[lib/app/utils/local_storage.dart](../../../lib/app/utils/local_storage.dart) 中的 `LocalStorage` 基于 `storage.json` 提供懒加载异步键值读写，支撑首次语言选择与用户协议确认等基础状态。

```mermaid
flowchart TD
    Entry["main(args)"] --> Binding["WidgetsFlutterBinding & ImageCache (150 / 30MB)"]
    Binding --> EarlyInit["Locale / ABI / RemoteConfig / SettingManager / Theme / BoardManager"]
    EarlyInit --> DesktopCheck{"是否桌面平台?"}
    DesktopCheck -- "是 (Windows/Linux/macOS)" --> SingleInst["_ensureSingleInstanceOrExit()"]
    SingleInst -- "已存在实例" --> ForwardScheme["focus({args}) 转发 Scheme 并 exit(0)"]
    SingleInst -- "首个实例" --> RunFn["run(args)"]
    DesktopCheck -- "否 (Android/iOS)" --> RunFn

    RunFn --> Preflight["预检: profileDir / Log.init / cacheDir / 可执行文件名 / 安装路径 / Win10+"]
    Preflight --> WindowInit["PC: windowManager & WindowStateManager"]
    WindowInit --> RunApp["runApp(TranslationProvider(child: MyApp()))"]

    RunApp --> MyAppInit["MyAppState.initState() -> _init()"]
    MyAppInit --> BizInit["Biz.init() 串行初始化核心 Managers & VPNService"]
    RunApp --> HomeFirstLayout["HomeScreen.afterFirstLayout() -> Biz.initHomeFinish()"]

    BizInit --> Barrier{"initAllFinish() 双重屏障"}
    HomeFirstLayout --> Barrier
    Barrier -- "_initFinish && _initHomeFinish" --> OnAllFinish["触发 Biz.onEventInitAllFinish"]
```

---

## 2. 核心源码文件映射表

| 模块 / 类 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 应用入口 / 窗口 / 托盘 | [lib/main.dart](../../../lib/main.dart) | `main()`、`run()`、`_ensureSingleInstanceOrExit()`、`MyAppState`、`WindowListener`、`TrayListener` |
| 业务协调总线 `Biz` | [lib/app/modules/biz.dart](../../../lib/app/modules/biz.dart) | 全局 Manager 串行初始化/反初始化、`initAllFinish` 屏障、全局事件回调 |
| 生命周期通知中心 `AppLifecycleStateNofity` | [lib/app/utils/app_lifecycle_state_notify.dart](../../../lib/app/utils/app_lifecycle_state_notify.dart) | 前后台事件注册表（`_onStateResumed` / `_onStateInactive` / `_onStatePaused`）与 `_isPaused` 状态 |
| URL Scheme 工具 `SystemSchemeUtils` | [lib/app/utils/system_scheme_utils.dart](../../../lib/app/utils/system_scheme_utils.dart) | `wmimo://` 与 `clash://` 跨平台协议注册、查询与注销 |
| 轻量键值存储 `LocalStorage` | [lib/app/utils/local_storage.dart](../../../lib/app/utils/local_storage.dart) | `storage.json` 懒加载读取、格式化写入与 JSON 完整性校验重试 |
| 宿主页生命周期与 Scheme 入口 | [lib/screens/home_screen.dart](../../../lib/screens/home_screen.dart) | 触发 `Biz.initHomeFinish()`、调用 `SystemSchemeUtils.register()`、读写 `LocalStorage` |

---

## 3. 关键流程与实现细节解析

### 3.1 启动引导与两阶段预检（`main` & `run`）

在 [lib/main.dart](../../../lib/main.dart#L56-L211) 中，启动过程被明确划分为 **绑定前准备** 与 **运行时预检** 两个阶段：

1. **早期初始化（`main()`）**：
   - 捕获命令行参数 `processArgs = args`，检测 Linux 特定环境变量 `WMIMO_ROTATE_180 == "1"` 以启用 `RotatedBox(quarterTurns: 2)` 屏幕倒置兼容。
   - 限制 Flutter 图片缓存：`PaintingBinding.instance.imageCache.maximumSize = 150` 与 `maximumSizeBytes = 30 << 20`（30 MB）。
   - 注册开源许可证 `_initLicenses()`，加载系统语言 `LocaleSettings.useDeviceLocale()`，探测 ABI `VPNService.initABI()`，并按序初始化 `RemoteConfigManager`、`SettingManager`、`NativeThemeHelper.syncTheme(...)`。
   - Android 平台通过 `MethodChannel('com.wmimo.app/native_helper')` 调用 `setAppLocale` 同步原生通知与服务文案语言。
   - 设置日志等级后初始化 `BoardSessionPersistentManager` 与 `BoardProviderManager`。
   - 若为桌面端，调用 `_ensureSingleInstanceOrExit()`。

2. **单实例保护（`_ensureSingleInstanceOrExit()`）**：
   - 仅在 Release/Product 模式（`const bool.fromEnvironment("dart.vm.product")`）生效，避免开发热重载调试被拦截。
   - 使用 `FlutterSingleInstance.processName = AppUtils.getId()` 固定锁标识（防止 Linux 下 `AppImage` 或 `xdg-open` 启动路径差异导致锁名漂移）。
   - 当检测到非首个实例时，通过 `singleInstance.focus({"args": processArgs})` 将参数转发给主实例后直接 `exit(0)`；主实例在 `FlutterSingleInstance.onFocus` 中提取 `wmimo://` 或 `clash://` 参数并触发 `Biz.onEventSingletonInstance?.call(schemeArg)`。

3. **预检闭环（`run()`）**：
   使用 `do { ... } while (false)` 结构执行故障快速熔断，一旦失败设置全局变量 `startFailedReason` 与 `startFailedReasonDesc`，最终交由 `MyAppState.build` 渲染 `LaunchFailedScreen` 而非 `HomeScreen`：
   - **目录可用性**：校验 `PathUtils.profileDir()` 与 `PathUtils.cacheDir()` 非空。
   - **可执行文件名校验**（PC）：`baseExe` 必须匹配 `PathUtils.getExeName().toLowerCase()`、`wmimo.exe` 或 `wmimo`，否则标记 `StartFailedReason.invalidProcess`。
   - **macOS DMG 只读卷拦截**（Production）：若 `exePath.startsWith("/Volumes/")`，提示用户移至 `Applications`（`StartFailedReason.invalidInstallPath`）。
   - **Windows 路径与系统版本校验**：禁止在 UNC 网络路径或系统临时目录 `getTemporaryDirectory()` 下直接运行；若 `VersionHelper.instance.majorVersion < 10`，标记 `StartFailedReason.systemVersionLow`。

---

### 3.2 `Biz` 业务总线与双重就绪屏障

[lib/app/modules/biz.dart](../../../lib/app/modules/biz.dart#L16-L108) 是应用级服务初始化与跨层解耦的事件中枢：

- **串行依赖初始化顺序（`Biz.init`）**：
  1. `ClashSettingManager.init()` —— 加载核心配置并绑定 `ClashHttpApi.getControlPort` / `getSecret`
  2. `ProfileManager.init()` —— 加载订阅列表与当前激活配置
  3. `ProfilePatchManager.init()` —— 加载覆写/脚本补丁配置
  4. `DiversionTemplateManager.init()` —— 加载分流规则模板
  5. `ChainProxyManager.init()` —— 加载链式代理配置
  6. `VPNService.init()` —— 初始化底层服务监听、清理残留进程/系统代理、启动 `CoreWatchdog`
  7. 触发 `onEventInitFinish`、置 `_initFinish = true` 并尝试触发 `initAllFinish()`
  8. 初始化 `AppLifecycleStateNofity.init()` 与 `BoardProviderNoticeManager.init()`

- **双重就绪屏障（`initAllFinish`）**：
  业务层初始化（`Biz.init`）与首帧 UI 渲染（`HomeScreen.afterFirstLayout` 调用 `Biz.initHomeFinish()`）异步并发执行。`Biz.initAllFinish()` 仅当 `_initFinish && _initHomeFinish` 同时成立时才广播 `onEventInitAllFinish`，确保自动连接（`autoConnectAfterLaunch`）、Scheme 注册与冷启动深链跳转均在 UI 树和配置管理器双重就绪后执行。

```dart
static void initAllFinish() {
  if (_initFinish && _initHomeFinish) {
    Log.d("initAllFinish");
    for (var callback in onEventInitAllFinish) {
      callback();
    }
  }
}
```

- **优雅退出链路**：
  `Biz.quit()` -> `MyAppState._quit()`：同步保存设置与窗口状态（`SettingManager.saveSync()`、`WindowStateManager.saveImmediate()`、`SettingManager.save()`）-> `_uninit()`（隐藏桌面窗口、执行 `Biz.uninit()` 逆序卸载所有 Manager 与停止桌面端核心、销毁托盘图标）-> `Log.uninit()` -> `ServicesBinding.instance.exitApplication(AppExitType.required)`。

---

### 3.3 `MyAppState` 窗口与系统托盘集成

`MyAppState` 同时混入 `WidgetsBindingObserver`、`WindowListener`、`TrayListener`（[lib/main.dart](../../../lib/main.dart#L260-L1077)）：

- **关闭拦截与最小化到托盘**：`initState()` 中调用 `windowManager.setPreventClose(true)`；`onWindowClose()` 保存窗口与设置后仅 `windowManager.hide()` 并派发 `AppLifecycleStateNofity.statePaused("close")`，真正退出须经托盘菜单 `kMenuExit`、`didRequestAppExit` 或系统关机事件 `onWindowDeviceShutdown`。
- **macOS 特殊适配**：
  - 订阅 `Biz.onEventTrafficChanged`，在 `showTrayTraffic` 开启时通过 `trayManager.setTitle("$traffic $speed")` 更新状态栏实时网速；断开连接时清空 `_trafficOld`、`_speedOld` 与托盘标题。
  - 通过 `_windowVisibleForMac` 辅助追踪窗口焦点，在 `onWindowFocus()` 中补偿触发 `stateResumed("restore")`。
  - 支持 `SettingManager.getConfig().hideDockIcon` 调用 `FlutterVpnService.hideDockIcon(true)`。
- **动态托盘菜单（`_setTrayMenu`）**：
  右键或状态变化时动态重建菜单，涵盖连接/断开/重启核心、系统代理开关、TUN 模式开关、出站模式（Rule/Global/Direct）、前 30 个叶子节点快速切换（优先使用 `ClashHttpApi.getProxies()` 实时列表，离线回退 `ProxyNodeLoader.loadCurrentProfileNodes()`）、订阅切换与更新、复制终端代理命令（PowerShell/CMD/Bash）、12 并发延迟测速、打开配置/日志目录以及网络修复（`VPNService.resetAndCleanSystemProxy()`）。

---

### 3.4 `AppLifecycleStateNofity` 生命周期状态机

[lib/app/utils/app_lifecycle_state_notify.dart](../../../lib/app/utils/app_lifecycle_state_notify.dart#L3-L103) 统一收敛了 Flutter 原生前后台回调与桌面端窗口显隐事件：

```mermaid
stateDiagram-v2
    [*] --> Active: "stateLaunch(launchAtStartup)"
    Active --> Inactive: "inactive / hidden -> stateInactive()"
    Inactive --> Paused: "paused / close / minimize / tray_hide -> statePaused() (_isPaused=true)"
    Active --> Paused: "close / minimize / tray_hide -> statePaused() (_isPaused=true)"
    Paused --> Active: "resumed / restore -> stateResumed() (_isPaused=false)"
    Inactive --> Active: "resumed / restore -> stateResumed() (_isPaused=false)"
```

实现要点：
- 注册函数 `onStateResumed(int? hashcode, void Function()? callback)` / `onStateInactive` / `onStatePaused` 支持两种模式：
  - 传入非空 `hashcode`（如页面 State 的 `hashCode`）：写入对应 key，传入 `null` 回调时移除注销，避免内存泄漏。
  - 传入 `hashcode == null`：使用自增 `_hashCode++` 永久注册（如 `RemoteConfigManager`、`AutoUpdateManager`、`ProfileManager`）。
- 所有状态回调均通过 `Future.delayed(const Duration(milliseconds: 10), ...)` 异步派发，防止在 Flutter 生命周期回调栈内直接触发 `setState` 或同步阻塞。
- 全局 `isPaused()` 供 `HomeScreenWidgetPart1`、`ConnectionsScreen`、`IpInfoCard` 等组件判断是否暂停后台轮询与 UI 刷新。

---

### 3.5 `SystemSchemeUtils` 跨平台 URL Scheme 注册

[lib/app/utils/system_scheme_utils.dart](../../../lib/app/utils/system_scheme_utils.dart#L6-L128) 管理 `wmimo://` 与 `clash://` 协议关联，在 `HomeScreen._onInitAllFinish()` 中仅对 Windows 与 Linux 主动触发注册（macOS/iOS 依赖 Bundle `Info.plist` / Android 依赖 `AndroidManifest.xml`）：

| 平台 | 注册方式 | 查询 / 注销机制 |
| :--- | :--- | :--- |
| Windows | `protocolHandler.register(scheme)` 写入当前用户注册表 | 通过 `win32_registry` 检查 `HKCU\Software\Classes\<scheme>\shell\open\command` 默认值是否以 `Platform.resolvedExecutable` 开头；`unregister()` 删除对应注册表键 |
| Linux | 遍历候选桌面文件 `[WMIMO_DESKTOP_FILE, "com.wmimo.app.desktop", "wmimo.desktop"]`，执行 `xdg-mime default <desktop> x-scheme-handler/<scheme>` | 通过 `xdg-mime query default x-scheme-handler/<scheme>` 校验是否已绑定或注册成功 |
| macOS / Mobile | `protocolHandler.register(scheme)`（主要由系统打包配置声明） | `isRegistered()` 在非 Windows 平台固定返回 `false` |

---

### 3.6 `LocalStorage` 轻量本地存储

[lib/app/utils/local_storage.dart](../../../lib/app/utils/local_storage.dart#L8-L52) 提供静态极简键值存储，用于保存语言引导完成标记（`first_launch_language_selected`）、协议同意状态（`userAgreementAgreedKey`）及测速历史等轻量数据：

- 持久化路径由 `PathUtils.storageFilePath()` 决定，位于 `profileDir()` 下的 `storage.json`。
- 采用 `_loaded` 标志位实现首次 `read()`/`write()` 时懒加载；写入时使用 `JsonEncoder.withIndent('  ')` 与 `flush: true`，并通过 `FileUtils.validJsonFile(filePath)` 验证写入完整性，若校验失败则自动重试写一次。

---

## 4. 跨平台注意点与常见坑点

1. **类名拼写保留**：源码中类名为 `AppLifecycleStateNofity`（`Nofity` 而非 `Notify`），跨文件引用或检索时需按原拼写匹配。
2. **Debug 模式下单实例关闭**：`_ensureSingleInstanceOrExit()` 检查 `dart.vm.product`，在 `flutter run` 调试模式下不会拦截多开，仅 Release 包生效。
3. **Linux Tray 图标重建特性**：在 `_setTray()` 中，Linux 平台每次更新图标均会先执行 `trayManager.destroy()` 再重设图标与菜单（[lib/main.dart](../../../lib/main.dart#L662-L666)），且跳过 `trayManager.setToolTip` 与 `popUpContextMenu` 调用，以规避部分桌面环境（AppIndicator/StatusNotifier）的兼容性问题。
4. **Windows 便携模式（Portable Mode）**：`PathUtils.profileDir()` 在 Windows 下会检测可执行文件同级目录是否存在可写的 `portable/` 文件夹，若存在则所有配置文件（含 `storage.json`、`app.log`）均重定向至 `portable/`。
5. **`LocalStorage` 空文件边界**：若 `storage.json` 存在但内容为空字符串，`_load()` 会提前 `return` 而未将 `_loaded` 置为 `true`，导致后续每次 `read()` 重复读盘；正常初始化后至少应写入合法 JSON 对象 `{}` 或由首写触发修正。

---

## 5. 调试与验证命令

```bash
# 静态分析启动与生命周期核心文件
flutter analyze lib/main.dart lib/app/modules/biz.dart lib/app/utils/app_lifecycle_state_notify.dart lib/app/utils/system_scheme_utils.dart lib/app/utils/local_storage.dart

# 运行启动引导流程测试（包含首次语言/协议持久化流程）
flutter test test/onboarding_flow_test.dart test/user_agreement_screen_test.dart

# Linux 调试屏显 180 度旋转与自定义 Desktop 文件环境变量示例
WMIMO_ROTATE_180=1 WMIMO_DESKTOP_FILE=com.wmimo.app.desktop flutter run -d linux
```
