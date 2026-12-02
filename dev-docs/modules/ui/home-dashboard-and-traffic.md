# 首页仪表盘、VPN 控制状态机与实时流量图表

> 本文档深入解析 Wmimo 首页仪表盘（`HomeScreenWidgetPart1`）、VPN 启停防抖与期望状态协同、动态卡片编排引擎（`HomeCardsManagerSheet`）、实时流量双曲线图表（`TrafficChartCard`）及桌面侧边栏流量卡片（`SidebarTrafficCard`）。

---

## 1. 模块定位与边界

- **首页控制中枢（`HomeScreenWidgetPart1`）**：位于 Tab 0（概览页），承担 VPN 开关与防抖调度、出站模式（`rule` / `global` / `direct`）切换、系统代理 / Android 分应用代理 / TUN 开关、当前节点展示、1 秒周期实时流量采集与全局广播分发（同步到图表、侧边栏、桌面小组件与系统托盘）。
- **首页卡片编排系统**：支持 5 类模块卡片（`traffic`、`web_test`、`ip_info`、`plan_usage`、`quick_tools`）的自定义拖拽排序、独立显示/隐藏、折叠持久化，以及宽屏（`>= 580px`）下的两两并排自适应栅格布局。
- **实时流量图表（`TrafficChartCard`）**：基于 `CustomPaint` + `ClashVergeChartPainter` 实现 1/5/10/15/30/60 分钟时间窗切换、平滑三次贝塞尔双曲线（上传琥珀橙 / 下载天蓝）及鼠标悬停/触摸拖拽交互式十字准线 Tooltip。
- **侧边栏流量摘要（`SidebarTrafficCard`）**：嵌入桌面端 `180px` 左侧边栏底部，通过 `SidebarTrafficController`（`ValueNotifier<SidebarTrafficSnapshot>`）实现零冗余重建的等宽数字（`tabularFigures`）实时速率与累计用量展示。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 首页仪表盘主控与流量轮询 | [home_screen_widgets.dart](../../../lib/screens/home_screen_widgets.dart) | `HomeScreenWidgetPart1`, `_HomeScreenWidgetPart1`, `ProxyHttpOverrides` |
| VPN UI 全局状态桥接 | [vpn_action_handler.dart](../../../lib/app/utils/vpn_action_handler.dart) | `VpnActionHandler`, `VpnUiStatus` |
| 实时流量双曲线图表卡片 | [traffic_chart_card.dart](../../../lib/screens/widgets/traffic_chart_card.dart) | `TrafficChartCard`, `ClashVergeChartPainter`, `TrafficDataRecord` |
| 侧边栏紧凑流量卡片与控制器 | [sidebar_traffic_card.dart](../../../lib/screens/widgets/sidebar_traffic_card.dart) | `SidebarTrafficCard`, `SidebarTrafficController`, `SidebarTrafficSnapshot` |
| 首页卡片管理面板（排序/显隐/折叠） | [home_cards_manager_sheet.dart](../../../lib/screens/widgets/home_cards_manager_sheet.dart) | `HomeCardsManagerSheet` |
| 首页嵌入式网站测速 / IP 卡片 | [website_test_card.dart](../../../lib/screens/widgets/website_test_card.dart), [ip_info_card.dart](../../../lib/screens/widgets/ip_info_card.dart) | `WebsiteTestCard`, `IpInfoCard` |
| 卡片顺序与折叠状态持久化 | [setting_manager.dart](../../../lib/app/modules/setting_manager.dart) | `SettingConfigItemUI` |

---

## 3. VPN 启停防抖与状态协同机制

首页开关、侧边栏底部开关、系统托盘菜单与全局快捷键均可触发连接/断开操作，所有入口统一收敛至 `VpnActionHandler` 注册的回调 `_vpnConnect` / `_vpnDisconnect` / `_vpnReconnect`。

### 3.1 期望状态与防抖状态机

```mermaid
stateDiagram-v2
    [*] --> Idle: "_desiredConnected = null, _isSwitchOperating = false"
    Idle --> Debouncing: "_requestToggle(target) -> 立即更新 _desiredConnected & VpnActionHandler.uiStatus"
    Debouncing --> Debouncing: "140ms 内再次点击: 重置 _debounceToggleTimer"
    Debouncing --> Operating: "Timer 到期 -> _executeToggle()"
    Operating --> Operating: "若运行中用户点断开(!target), 立即 unawaited(VPNService.stop())"
    Operating --> Idle: "执行成功且 _desiredConnected == actualConnected -> 清空 _desiredConnected"
    Operating --> Operating: "执行期间 _desiredConnected 反转 -> 递归执行 _executeToggle()"
    Operating --> FailedReset: "start() 失败 -> 重置 _desiredConnected = null, _state = disconnected"
```

关键细节：
1. **乐观 UI 响应**：`_requestToggle` 在设置 `140ms` 防抖定时器前先更新 `_desiredConnected` 并调用 `_syncUiStatus()`，让开关与指示灯在用户点击瞬间即进入响应状态，同时防止快速连点导致多次拉起/销毁底层核心。
2. **启动前平台合规与权限检查（`start(String from)`）**：
   - 未选中配置时跳转至 `ProfilesBoardScreen` 并复位状态。
   - **Windows**：若启用了 `Tun` 但非管理员权限（`!VPNService.isRunAsAdmin()`），弹窗询问是否关闭 TUN 并自动回退至系统代理模式（`autoSetSystemProxy = true`）。
   - **Linux / macOS**：若启用了 `Tun` 且服务未授权（`!FlutterVpnService.isServiceAuthorized`），先尝试免密/系统提权（`pkexec` / `osascript`），失败时弹出密码输入框 `DialogUtils.showPasswordInputDialog`。
   - **Android / iOS**：调用 `MobilePermissionHelper.requestVpnPermission()` 申请系统 VPN 权限。
3. **启动并发保护**：若 `_isSwitchOperating == true` 时用户点击断开（`!target`），会跳过排队直接触发 `unawaited(VPNService.stop())` 中断连接流程。

---

## 4. 实时流量采集、分发与绘图引擎

### 4.1 1 秒轮询与多端广播链路

```mermaid
flowchart LR
    Timer["1s 周期定时器 (_timerConnectToCore)"] --> Poll["并行调用 Clash Core API"]
    Poll --> Conn["FlutterVpnService.clashiApiConnections(false)"]
    Poll --> Traf["FlutterVpnService.clashiApiTraffic()"]
    Conn --> Totals["_uploadTotalRaw / _downloadTotalRaw / _memoryRaw"]
    Traf --> Speeds["_uploadSpeedRaw / _downloadSpeedRaw + _trafficHistory (max 600)"]
    Totals & Speeds --> Biz["Biz.trafficChanged() (macOS 菜单栏)"]
    Totals & Speeds --> Widget["HomeWidgetService.updateRealtimeMetrics() (桌面小组件)"]
    Totals & Speeds --> Sidebar["SidebarTrafficController.update() -> SidebarTrafficCard"]
    Totals & Speeds --> Chart["前台时 _chartTick.value++ -> TrafficChartCard"]
```

- **生命周期节流**：App 进入后台（`AppLifecycleStateNofity.isPaused()`）时 `_onStatePaused()` 会停止状态轮询与 Core 数据拉取（macOS 开启托盘流量显示 `showTrayTraffic` 时除外，仍继续更新托盘标题但跳过 `_chartTick.value++` 避免后台无意义重绘）。
- **历史环形缓冲**：初始化时预填充 60 个过去 60 秒的零值记录（`TrafficDataRecord`），运行中每秒追加一条，上限保留 `600` 条（即 10 分钟高频采样点；若长时间运行配合时间窗裁剪展示）。
- **断开清零（`_disconnectToCore(resetUI: true)`）**：复位所有 `ValueNotifier`、调用 `SidebarTrafficController.reset()`、重建 60 个零点历史并触发 `_chartTick.value++`。

### 4.2 `TrafficChartCard` 与 `ClashVergeChartPainter` 实现细节

- **时间窗切换**：内置 `_kMinuteOptions = [1, 5, 10, 15, 30, 60]`（默认 `10` 分钟），点击图表左上角胶囊可循环切换；`_getVisibleHistory()` 按 `DateTime.now().subtract(Duration(minutes: _selectedMinutes))` 过滤记录，若不足 2 条则截取尾部数据保证曲线可绘制。
- **自适应 Y 轴与贝塞尔曲线**：
  - 最小满刻度为 `20 KB/s`（`1024 * 20`），遍历可见历史取 upload/download 最大值动态撑开刻度（0%、50%、100% 三条水平网格线）。
  - `_drawCurve()` 使用水平中点控制点 `midX = (prevX + currX) / 2` 调用 `path.cubicTo(midX, prevY, midX, currY, currX, currY)` 绘制平滑 S 形曲线，并配以垂直线性渐变填充（暗色 32% → 0%，亮色 22% → 0%）。
- **局部刷新隔离**：图表绘制区包裹在 `ValueListenableBuilder<int>(valueListenable: widget.tickNotifier)` 与 `RepaintBoundary` 内，1 秒一次的图表刷新不会重建外层卡片与首页其他组件。
- **交互式悬停 Tooltip**：支持桌面端 `MouseRegion.onHover` 与移动端 `GestureDetector.onPanUpdate`，自动吸附最近数据点索引，绘制垂直虚线、曲线高亮双圆点及自动防越界翻转的深色浮层卡片（显示 `HH:mm:ss` 与精确上下行速率）。

### 4.3 `SidebarTrafficCard` 的精确更新优化

- `SidebarTrafficSnapshot` 重写了 `operator ==` 与 `hashCode`，仅当 `uploadSpeed`、`downloadSpeed`、`uploadTotal`、`downloadTotal` 任一字段发生变化时 `SidebarTrafficController.update()` 才触发 `ValueNotifier` 通知。
- 所有数值文本开启 `fontFeatures: const [FontFeature.tabularFigures()]`（等宽数字），避免速率频繁跳变时引发宽度抖动。
- 点击卡片通过回调 `onTap` 直接将 `HomeScreen._currentNavIndex` 切换至 Tab 3（ConnectionsScreen）。

---

## 5. 动态卡片编排与双栏栅格布局

首页的 5 个功能卡片 ID 定义在 `SettingConfigItemUI.kDefaultHomeCardsOrder`：
`['traffic', 'web_test', 'ip_info', 'plan_usage', 'quick_tools']`

- **拖拽排序与管理（`HomeCardsManagerSheet`）**：
  - 桌面端（Windows / macOS / Linux）以居中 `Dialog`（宽 `480px`）弹出，移动端以 `ModalBottomSheet`（顶部圆角 `24px`）弹出。
  - 使用 `ReorderableListView.builder` + `ReorderableDragStartListener` 更新 `ui.homeCardsOrder` 并调用 `SettingManager.notifyHomeCardsChanged()` 实时刷新首页。
  - 顶部提供 **全部折叠**、**全部展开**、**恢复默认** 三个快捷胶囊（同时重置 `maskIp = true` 与默认顺序）。
- **宽屏并列排布算法（`home_screen_widgets.dart` L655-L753）**：
  - 当 `settings.ui.sideBySideLayout == true` 且 `constraints.maxWidth >= 580` 时激活宽屏双栏排布（`isWide = true`）。
  - 遍历 `homeCardsOrder` 时，`'traffic'`（流量图表）始终独占整行：若之前已有半行挂起卡片（`pendingPair.length == 1`），会先调用 `flushPendingPair()` 结束上一行再渲染流量图表；其余卡片每 2 个自动组成 `Row(Expanded, SizedBox(10), Expanded)`。

### 5.1 快捷工具入口（`quick_tools`）

包含 5 个高频功能直达入口：
1. **规则（`RulesScreen`）**
2. **内核日志（`LogsScreen`）**
3. **网络检测（`NetCheckScreen`）**
4. **节点测速（`SpeedTestScreen`）**
5. **运行时配置（`_onTapRunTimeProfile`）**：依次回退读取 `serviceCoreRuntimeProfileFilePath()` -> `serviceCorePatchFinalPath()` -> 当前订阅原始文件，并在 `FileViewScreen` 中展示。

---

## 6. 跨平台注意点与验证命令

### 常见坑点
1. **Windows 代理覆盖（`ProxyHttpOverrides`）**：`home_screen_widgets.dart` 定义了 `ProxyHttpOverrides`，对 `localhost` / `127.0.0.1` / `::1` 强制直连（`"DIRECT"`），其余域名走 `"PROXY 127.0.0.1:$proxyPort; DIRECT"`，避免本地回环请求经由自身代理死循环。
2. **Android 离线切换与实时更新分应用代理**：点击分应用代理开关时，若 VPN 已连接会优先尝试热更新 `VPNService.updateAndroidPerApp()`，返回 `false` 时才回退触发 `vpnReconnect`。
3. **订阅切换防抖重启（`_onCurrentChanged`）**：切换当前配置时使用 `250ms` 防抖后再调用 `VPNService.restart(60s)`，防止在配置列表快速连续切换订阅导致底层核心重复重启。

### 调试与验证命令

```bash
# 侧边栏流量卡片实时数值更新与暗/亮主题渲染测试
flutter test test/sidebar_traffic_card_test.dart

# 首页卡片管理面板（Dialog、全部折叠/展开、拖拽排序、恢复默认、maskIp 序列化）测试
flutter test test/home_cards_manager_test.dart

# 侧边栏 VPN 状态与 HomeCards 设置集成测试
flutter test test/vpn_sidebar_status_test.dart test/settings_and_home_cards_test.dart
```
