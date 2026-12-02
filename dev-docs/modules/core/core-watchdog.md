# 核心看门狗与崩溃自愈（Core Watchdog）

本文档解析 `CoreWatchdog`（[lib/app/modules/core_watchdog.dart](../../../lib/app/modules/core_watchdog.dart)）的内部状态机与熔断机制，并说明它如何与 `VPNService`、`VpnActionHandler`、`HomeScreen` 及 `HomeScreenWidgetPart1` 协同实现核心异常退出检测、后台自动拉起与前后台 UI 状态同步。

## 1. 模块定位与职责边界

在代理运行期间，底层 Mihomo 核心进程（`wmimoService`）或移动端原生隧道可能因 OOM、系统休眠唤醒、网络栈重置或未捕获异常意外终止。`CoreWatchdog` 的职责边界如下：

- **独立后台守护**：在 `VPNService.init()` 时启动每 `4` 秒一次的周期性巡检定时器，仅关注“用户是否仍期望保持连接（`_userWantsConnected`）”与“核心当前是否存活（`VPNService.getStarted()`）”。
- **带熔断的自愈拉起**：检测到意外掉线时自动触发 `VPNService.start(const Duration(seconds: 20))`，连续失败达到 `_maxRetries = 3` 次后主动熔断（清空 `_userWantsConnected`），防止无限重启风暴。
- **不直接操作 UI 或用户意图**：`CoreWatchdog` 自身不持有任何 BuildContext、Widget 引用或原生进程句柄；它通过 `VPNService` 的状态互斥锁（`_isOperating`）与事件广播（`notifyStateChanged`）间接驱动 `VpnActionHandler.uiStatus`、`HomeScreen`、`HomeScreenWidgetPart1` 和托盘菜单自动同步。

```mermaid
stateDiagram-v2
    [*] --> Idle: "VPNService.init() -> CoreWatchdog.init()\n_userWantsConnected = false, _consecutiveCrashes = 0"

    Idle --> Watching: "VPNService.start() 成功\nsetUserConnected(true)"
    Watching --> Watching: "每 4s 巡检: getStarted() == true\n重置 _consecutiveCrashes = 0"
    Watching --> Idle: "VPNService.stop() / 小组件断开\nsetUserConnected(false) 并清零计数"

    Watching --> Recovering: "getStarted() == false 且 _userWantsConnected == true\n且 !_isChecking && !VPNService.isOperating"
    Recovering --> Watching: "尝试次数 < 3 (_consecutiveCrashes++)\nVPNService.start(20s) 成功"
    Recovering --> CircuitOpen: "_consecutiveCrashes >= _maxRetries (3)\n停止自愈并置 _userWantsConnected = false"
    CircuitOpen --> Watching: "用户重新手动连接成功\nsetUserConnected(true)"
```

---

## 2. 核心源码文件映射表

| 模块 / 类 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 核心看门狗 `CoreWatchdog` | [lib/app/modules/core_watchdog.dart](../../../lib/app/modules/core_watchdog.dart) | 4 秒周期巡检、`_userWantsConnected` 意图追踪、3 次连续崩溃熔断与自动拉起 |
| 业务服务门面 `VPNService` | [lib/app/local_services/vpn_service.dart](../../../lib/app/local_services/vpn_service.dart) | 在 `init`/`uninit`/`start`/`stop` 节点操控 `CoreWatchdog` 生命周期与意图标记 |
| UI 状态总线 `VpnActionHandler` | [lib/app/utils/vpn_action_handler.dart](../../../lib/app/utils/vpn_action_handler.dart) | 托管全局 `ValueNotifier<VpnUiStatus>`，桥接 `VPNService` 与多处 UI 订阅者 |
| 主宿主页 `HomeScreen` | [lib/screens/home_screen.dart](../../../lib/screens/home_screen.dart) | 监听 `VPNService.onEventStateChanged` 与 `VpnActionHandler.uiStatus`，驱动侧边栏与 `Biz.vpnStateChanged` |
| 首页状态控制器 `HomeScreenWidgetPart1` | [lib/screens/home_screen_widgets.dart](../../../lib/screens/home_screen_widgets.dart) | 140ms 防抖开关、1s 前台状态轮询（`_timerStateChecker`）与流量采集（`_timerConnectToCore`） |
| 小组件后台服务 `HomeWidgetService` | [lib/app/utils/home_widget_service.dart](../../../lib/app/utils/home_widget_service.dart) | 在桌面小组件/原生断开链路同步调用 `CoreWatchdog.setUserConnected(false)` |

---

## 3. `CoreWatchdog` 实现细节解析

[lib/app/modules/core_watchdog.dart](../../../lib/app/modules/core_watchdog.dart#L5-L65) 全部为静态状态与方法，结构紧凑：

```dart
class CoreWatchdog {
  static bool _userWantsConnected = false;
  static bool _isWatchdogEnabled = true;
  static bool _isChecking = false;
  static Timer? _watchdogTimer;
  static int _consecutiveCrashes = 0;
  static const int _maxRetries = 3;
```

每次 `Timer.periodic(const Duration(seconds: 4), ...)` 触发时执行三重防护检查：
1. **开关与意图门控**：`if (!_isWatchdogEnabled || !_userWantsConnected || _isChecking) return;`
2. **操作互斥门控**：`if (VPNService.isOperating) return;` —— 确保当用户正在执行 `start()`、`restart()` 或 `reload()` 的异步等待窗口时，看门狗不会并发介入。
3. **重入锁**：进入异步 `await VPNService.getStarted()` 前设置 `_isChecking = true`，并在 `finally` 中释放，避免上一个 20 秒超时拉起尚未结束时下一个 4 秒 tick 重复触发。

当检测到 `!isRunning && _userWantsConnected` 时：
- 若 `_consecutiveCrashes >= _maxRetries`（3），打印告警日志并置 `_userWantsConnected = false` 完成熔断；
- 否则递增 `_consecutiveCrashes` 并调用 `await VPNService.start(const Duration(seconds: 20))` 尝试重启恢复；一旦某次巡检发现 `isRunning == true`，立即将 `_consecutiveCrashes` 归零。

---

## 4. `CoreWatchdog`、`VPNService` 与 `HomeScreen` 协同全流程

```mermaid
sequenceDiagram
    participant User as "用户 / 托盘 / Scheme"
    participant HSW as "HomeScreenWidgetPart1"
    participant HS as "HomeScreen"
    participant VS as "VPNService"
    participant CW as "CoreWatchdog"
    participant FVS as "FlutterVpnService"

    User->>HSW: "点击连接 (_vpnConnect)"
    HSW->>HSW: "_requestToggle(true) -> 140ms 防抖 -> _executeToggle()"
    HSW->>VS: "VPNService.start(60s)"
    VS->>FVS: "FlutterVpnService.start(60s)"
    FVS-->>VS: "Done (state = connected)"
    VS->>CW: "CoreWatchdog.setUserConnected(true)"
    VS->>HS: "notifyStateChanged(connected) -> VpnActionHandler & onEventStateChanged"
    HS->>HS: "Biz.vpnStateChanged(true) (更新托盘图标)"
    HSW->>HSW: "_onStateChanged(connected) -> _connectToCore() 启动 1s 流量轮询"

    Note over FVS,CW: "场景 A: 核心进程意外崩溃退出"
    FVS->>VS: "exitCode 回调 -> _notifyState(disconnected)"
    VS->>HSW: "_onStateChanged(disconnected) -> _disconnectToCore()"
    CW->>VS: "4s 巡检发现 !getStarted() 且 _userWantsConnected == true"
    CW->>VS: "VPNService.start(20s) 自动拉起"
    VS-->>HSW: "恢复 connected -> 重新 _connectToCore() & Biz.vpnStateChanged(true)"

    Note over User,CW: "场景 B: 用户主动断开"
    User->>HSW: "点击断开 (_vpnDisconnect)"
    HSW->>VS: "VPNService.stop()"
    VS->>CW: "CoreWatchdog.setUserConnected(false) (立刻置 false 防止误拉起)"
    VS->>FVS: "FlutterVpnService.stop()"
```

### 4.1 `VPNService` 中的关键协同点

1. **初始化与销毁**：`VPNService.init()` 在完成启动残留清理后调用 `CoreWatchdog.init()`；应用退出执行 `VPNService.uninit()` 时调用 `CoreWatchdog.destroy()` 取消定时器。
2. **成功才标记期望连接**：`VPNService.start()` 只有在通过全部配置校验、启动超时检测、错误日志检查及模式同步后，才会在第 579 行执行 `CoreWatchdog.setUserConnected(true)`。这意味着若启动本身因配置错误或权限不足失败，看门狗**不会**对一个从未成功过的启动做无意义的 3 次重试。
3. **停止优先解除看门狗**：`VPNService.stop()` 在第 590 行（实际停止系统代理与核心进程之前）就先行调用 `CoreWatchdog.setUserConnected(false)`，确保在断开过程中即使核心提前退出，也不会触发看门狗回弹重连。

### 4.2 `HomeScreen` 与 `HomeScreenWidgetPart1` 的状态协同

在 UI 层，状态同步由 **事件推送** 与 **前台轻量轮询** 双轨构成：

1. **主宿主页 `HomeScreen`（[lib/screens/home_screen.dart](../../../lib/screens/home_screen.dart#L143-L331)）**：
   - 在 `initState()` 中同时注册 `VPNService.onEventStateChanged` 与 `VpnActionHandler.uiStatus.addListener`，并通过 `VPNService.getState()` 拉取初始连接状态。
   - 在 `_onStateChanged()` 中更新 `VpnActionHandler.updateUiStatus(...)` 并调用 `Biz.vpnStateChanged(true/false)`，从而通知 `MyAppState` 刷新桌面托盘图标（灰/彩）和 macOS 菜单栏网速显示。
2. **首页控制器 `HomeScreenWidgetPart1`（[lib/screens/home_screen_widgets.dart](../../../lib/screens/home_screen_widgets.dart#L1387-L1971)）**：
   - **防抖与状态队列**：所有开关操作通过 `_requestToggle` 注入 140 ms 防抖；执行中若用户再次反向点击（`_isSwitchOperating == true && !target`），立即补充调用 `VPNService.stop()` 中断正在进行的启动流程。
   - **前台状态核对器（`_timerStateChecker`）**：在 `AppLifecycleStateNofity` 处于活跃态时每秒执行一次 `_checkState()`（当 `_isSwitchOperating || VPNService.isOperating` 时跳过），直接读取 `VPNService.getState()` 纠正可能遗漏的状态变化；当应用进入后台（`_onStatePaused`）时停止该定时器（macOS 除外，因 macOS 窗口关闭后仍常驻菜单栏托盘运行）。
   - **流量与连接采集器（`_timerConnectToCore`）**：当核心变为 `connected` 且应用处于前台（`!AppLifecycleStateNofity.isPaused()`）时，启动 1 秒周期轮询 `_updateConnections()`，同步刷新侧边栏流量卡（`SidebarTrafficController`）、桌面小组件（`HomeWidgetService.updateRealtimeMetrics`）与首页图表。

---

## 5. 跨平台注意点与常见坑点

1. **`restart` 与 `CoreWatchdog` 的竞态规避**：`VPNService.restart()` 内部将 `_isOperating` 置为 `true`（仅在核心未启动回退 `start()` 时重置），而 `CoreWatchdog` 在每个 tick 都会检查 `if (VPNService.isOperating) return;`，因此配置切换或 TUN 开关触发的正常重启不会误消耗看门狗的崩溃计数。
2. **`_userWantsConnected` 为纯内存态**：`CoreWatchdog._userWantsConnected` 不会持久化到磁盘。若应用本身崩溃或被系统强杀后冷启动，自动连接行为由 `HomeScreenWidgetPart1._onInitAllFinish()` 读取 `SettingManager.getConfig().autoConnectAfterLaunch` 负责，而不是由看门狗触发。
3. **macOS 后台隐藏窗口的特殊处理**：在 [lib/screens/home_screen_widgets.dart](../../../lib/screens/home_screen_widgets.dart#L1826-L1843) 与 `#L1746-L1752` 中，macOS 在收到 `paused` 通知时不会取消 `_timerStateChecker`，且在开启 `showTrayTraffic` 时也不会调用 `_disconnectToCore`，以保证状态栏托盘图标与网速标题持续更新。
4. **原生侧无 UI 断开场景**：当 Android 桌面小组件或原生通知栏直接操作关闭 VPN 时，`HomeWidgetService` 同步调用 `CoreWatchdog.setUserConnected(false)`（[lib/app/utils/home_widget_service.dart#L896](../../../lib/app/utils/home_widget_service.dart#L896)），避免 Flutter 引擎被唤醒时看门狗误以为核心崩溃而自动重连。

---

## 6. 调试与验证命令

```bash
# 静态分析看门狗及相关协同模块
flutter analyze lib/app/modules/core_watchdog.dart lib/app/local_services/vpn_service.dart lib/app/utils/vpn_action_handler.dart lib/screens/home_screen.dart lib/screens/home_screen_widgets.dart

# 运行 UI 状态同步与小组件服务测试
flutter test test/vpn_sidebar_status_test.dart test/home_widget_service_test.dart
```
