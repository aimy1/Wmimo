# 第 6 步：实现首页仪表盘、流量监控、代理节点、测速引擎与网络诊断工具

## 1. 模块定位与架构边界

本教程聚焦 Wmimo 的核心业务界面与工具链实现，涵盖 **首页控制台、双端流量监控、代理节点编排、物理阻尼测速仪与五级网络自愈诊断**：

- **首页控制与模块化卡片（`HomeScreenWidgetPart1`）**：负责 VPN 启停防抖状态机（`140ms` 防抖 + 乐观 `_desiredConnected` 态）、代理模式切换（`Rule` / `Global` / `Direct`）、系统代理（PC）/ 分应用代理（Android）与 TUN 开关、快捷工具入口，以及可自定义排序/折叠/双栏并列的首页卡片引擎（`traffic`、`web_test`、`ip_info`、`plan_usage`、`quick_tools`）。
- **实时流量监控双载体（`TrafficChartCard` & `SidebarTrafficCard`）**：1 秒定时轮询 Mihomo 核心连接与流量接口，将原始字节速率与累计值通过 `ValueNotifier` 与 `SidebarTrafficController` 分发到首页 `CustomPainter` 贝塞尔面积图与桌面侧边栏紧凑卡片，避免整页 `setState`。
- **代理节点管理（`ProxyBoardScreen`）**：同时支持**已连接核心态（`ClashHttpApi`）**与**离线配置文件态（`ProxyNodeLoader`）**，提供搜索过滤、区域胶囊筛选（`NodeRegionHelper`）、延迟排序、自动合成区域组与链式代理入口，以及局部 `ValueNotifier<NodeLatencyState>` 延迟刷新。
- **测速引擎（`SpeedTestScreen`）**：基于 `Ticker` 弹簧阻尼物理指针 + HTTP 预热去噪 RTT/抖动计算 + 自适应多流（4 -> 8 -> 10 并发）下载与 256KB 分块上传测试 + 场景评级（游戏/流媒体/会议）。
- **网络诊断与排障（`NetCheckScreen` + `NetworkDiagnostics`）**：采用 Phase A/B 两阶段并发探测（物理网卡 -> DNS/Fake-IP -> 内核端口 -> 系统代理 -> 公网端到端握手），支持一键修复与域名级四维排查（DNS / TUN 直连 / 混合端口代理 / 系统路由表）。

---

## 2. 核心源码文件映射表

| 模块职责 | 源码路径 | 核心类型 / 符号 |
| :--- | :--- | :--- |
| 首页控制面板与核心流量轮询 | [lib/screens/home_screen_widgets.dart](../../lib/screens/home_screen_widgets.dart) | `HomeScreenWidgetPart1`、`ProxyHttpOverrides` |
| 首页卡片排序/显隐管理弹窗 | [lib/screens/widgets/home_cards_manager_sheet.dart](../../lib/screens/widgets/home_cards_manager_sheet.dart) | `HomeCardsManagerSheet` |
| 实时流量曲线图卡片 | [lib/screens/widgets/traffic_chart_card.dart](../../lib/screens/widgets/traffic_chart_card.dart) | `TrafficChartCard`、`TrafficDataRecord`、`ClashVergeChartPainter` |
| 桌面侧边栏实时流量卡片 | [lib/screens/widgets/sidebar_traffic_card.dart](../../lib/screens/widgets/sidebar_traffic_card.dart) | `SidebarTrafficCard`、`SidebarTrafficController`、`SidebarTrafficSnapshot` |
| 代理节点面板与测速调度 | [lib/screens/proxy_board_screen.dart](../../lib/screens/proxy_board_screen.dart) | `ProxyBoardScreen`、`NodeLatencyState` |
| 测速引擎与表盘动画 | [lib/screens/speed_test_screen.dart](../../lib/screens/speed_test_screen.dart) | `SpeedTestScreen` |
| 测速数据模型、评级与表盘绘制 | [lib/screens/widgets/speed_test_models.dart](../../lib/screens/widgets/speed_test_models.dart) | `SpeedTestPhase`、`SpeedTestServer`、`NetworkGrade`、`SpeedTestRecord`、`SpeedtestDialPainter` |
| 网络诊断与域名排障页面 | [lib/screens/net_check_screen.dart](../../lib/screens/net_check_screen.dart) | `NetCheckScreen` |
| 五级并发诊断与自愈逻辑 | [lib/app/utils/network_diagnostics.dart](../../lib/app/utils/network_diagnostics.dart) | `NetworkDiagnostics`、`DiagnosticStepId`、`DiagnosticStatus`、`DiagnosticReport` |

---

## 3. 数据流与状态驱动架构图

```mermaid
flowchart LR
    Core["Mihomo Core (HTTP / IPC)"] -->|"1s Timer: clashiApiTraffic & clashiApiConnections"| Poll["HomeScreenWidgetPart1._updateConnections()"]
    Poll -->|"ValueNotifier (uploadSpeedRaw / downloadSpeedRaw / _chartTick)"| Chart["TrafficChartCard + ClashVergeChartPainter (RepaintBoundary)"]
    Poll -->|"SidebarTrafficController.update()"| Sidebar["SidebarTrafficCard (桌面侧边栏)"]
    Poll -->|"HomeWidgetService.updateRealtimeMetrics()"| WidgetExt["iOS / Android 桌面小组件"]
    Poll -->|"Biz.trafficChanged()"| Tray["macOS 菜单栏速率标题"]

    subgraph ProxyAndTools["节点编排与诊断工具"]
        Proxy["ProxyBoardScreen"] -->|"NodeLatencyState per node"| NodeTile["局部节点延迟刷新"]
        Speed["SpeedTestScreen"] -->|"Ticker 弹簧阻尼 (stiffness=160, damping=20)"| Dial["SpeedtestDialPainter"]
        NetCheck["NetCheckScreen"] -->|"Phase A & B 并发探针"| Diag["NetworkDiagnostics (0~100 健康分)"]
    end
```

---

## 4. 从零搭建步骤

### 第 1 步：实现首页控制台与动态卡片引擎（`HomeScreenWidgetPart1`）

在 [lib/screens/home_screen_widgets.dart](../../lib/screens/home_screen_widgets.dart) 中构建首页：

1. **防抖开关与权限前置检查**：
   - 用户点击主开关或托盘/快捷方式触发 `_requestToggle(targetConnected, from: ...)`，先乐观更新 `_desiredConnected` 并通过 `VpnActionHandler.updateUiStatus` 同步侧边栏页脚状态，再经 `140ms` 防抖定时器进入 `_executeToggle()`。
   - 在 `start(from)` 中执行平台前置校验：
     - 未选配置时跳转 `ProfilesBoardScreen`；
     - Windows 开启 TUN 但非管理员时弹窗提示回退至系统代理；
     - macOS / Linux 开启 TUN 时检测 `FlutterVpnService.isServiceAuthorized(servicePath)`，未授权则调起原生 `pkexec` / `osascript` 或密码框；
     - Android / iOS 调用 `MobilePermissionHelper.requestVpnPermission()`。

2. **自定义卡片网格（`LayoutBuilder` + `homeCardsOrder`）**：
   - 读取 `SettingManager.getConfig().ui.homeCardsOrder`（默认顺序 `['traffic', 'web_test', 'ip_info', 'plan_usage', 'quick_tools']`）。
   - 当 `sideBySideLayout == true` 且可用宽度 `>= 580` 时，除独占整行的 `traffic` 图表外，其余可见卡片每两个一组通过 `Row(children: [Expanded(...), SizedBox(width: 10), Expanded(...)])` 双栏并排；右上角调起 `HomeCardsManagerSheet.show(context)`（桌面用 `Dialog`，移动用 `ModalBottomSheet`）实时调整显隐与顺序。

---

### 第 2 步：构建高频零卡顿流量监控（`TrafficChartCard` & `SidebarTrafficCard`）

为避免每秒 1 次的流量刷新触发整棵首页 Widget 树重建，采用**细粒度 `ValueListenableBuilder` + `RepaintBoundary` 隔离重绘**：

1. **1 秒核心轮询（`_updateConnections`）**：
   - 通过 `Future.wait` 并发拉取 `FlutterVpnService.clashiApiConnections(false)`（累计上下行总量、内存占用）和 `FlutterVpnService.clashiApiTraffic()`（瞬时上下行速率）。
   - 将速率记录追加到 `_trafficHistory`（环形上限 `600` 个点，即 10 分钟；初始化时预填充 60 个零点）。
   - 仅当 `uiConfig.showTrafficChart && !uiConfig.collapseTrafficChart` 时递增 `_chartTick.value++`。

2. **平滑贝塞尔图表（`ClashVergeChartPainter`）**：
   - 在 [lib/screens/widgets/traffic_chart_card.dart](../../lib/screens/widgets/traffic_chart_card.dart) 中支持 `[1, 5, 10, 15, 30, 60]` 分钟窗口切换与折叠态精简模式。
   - 绘制时自动计算动态 Y 轴上限（最低保底 `20 KB/s`），使用 `Path.cubicTo` 以水平中点 `midX = (prevX + currX) / 2` 连接相邻采样点，叠加垂直 `LinearGradient` 渐变填充，并支持鼠标 `onHover` / 触控 `onPanUpdate` 吸附最近采样点绘制虚线准星与浮窗 Tooltip。

3. **桌面侧边栏流量卡片（`SidebarTrafficCard`）**：
   - 在 [lib/screens/widgets/sidebar_traffic_card.dart](../../lib/screens/widgets/sidebar_traffic_card.dart) 中定义不可变值对象 `SidebarTrafficSnapshot`（重写 `==` 与 `hashCode`）和静态 `SidebarTrafficController.notifier`。
   - 只有当数值真正变化时才通知 UI，数字文本启用 `FontFeature.tabularFigures()` 等宽数字，防止 180px 侧边栏每秒刷新时发生水平抖动。

---

### 第 3 步：实现双态代理节点面板（`ProxyBoardScreen`）

在 [lib/screens/proxy_board_screen.dart](../../lib/screens/proxy_board_screen.dart) 中实现兼容在线/离线的节点调度：

1. **双源节点加载（`_fetchProxies`）**：
   - 当 `VPNService.getStarted()` 为 `true` 时，先下发离线期间缓存的 `_pendingGroupSelections`，再调用 `ClashHttpApi.getProxies()`；
   - 若核心未启动或返回为空，自动回退至 `ProxyNodeLoader.loadCurrentProfileNodes()` 直接解析本地配置 YAML，确保未连接 VPN 时也能预览、搜索和预选节点。
   - 若配置文件仅有原始 `proxies` 而无有效策略组，`_getProxyGroups()` 会自动合成「代理选择 (`Selector`)」、「自动选择 (`URLTest`)」及按 `NodeRegionHelper.getRegion` 归类的区域组（香港/日本/新加坡/台湾/美国/韩国）。

2. **三级延迟测速策略**：
   - **单节点测速（`_testNodeDelay`）**：未启动核心时自动拉起核心并轮询等待就绪（最多 15 次 × 300ms），随后调用 `ClashHttpApi.getDelay()`；
   - **策略组测速（`_testGroupDelay`）**：优先调用 Mihomo 原生批量接口 `ClashHttpApi.getGroupDelay()`，失败时降级为最多 `16` 个异步并发 Worker 池逐个测速；
   - **全部 / 超时重测（`_testAllDelay` / `_testTimeoutNodesDelay`）**：对去重后的真实叶子节点（`isRealLeafProxy` 过滤掉 `DIRECT`、`REJECT`、链式中间跳及策略组）使用最多 `20`（全部）或 `16`（超时重测）并发 Worker 测试，并通过 `_nodeLatencyNotifiers[nodeName]`（`ValueNotifier<NodeLatencyState>`）仅重绘单个节点延迟徽标。

---

### 第 4 步：搭建弹簧阻尼测速引擎（`SpeedTestScreen`）

在 [lib/screens/speed_test_screen.dart](../../lib/screens/speed_test_screen.dart) 与 [lib/screens/widgets/speed_test_models.dart](../../lib/screens/widgets/speed_test_models.dart) 中实现三阶段测速流程：

1. **物理指针与局部重绘**：
   - 通过 `Ticker` 运行显式欧拉积分弹簧阻尼模型（`stiffness = 160.0`，`damping = 20.0`），结合分段线性刻度 `kSpeedtestDialTicks`（`0, 1, 5, 10, 50, 100, 250, 500, 1G` Mbps）将速度映射到 `[0, 1]` 指针角度。
   - 当指针和读数收敛到阈值内时自动调用 `_ticker.stop()`，待机状态零帧耗；运行时仅递增 `_dialTick.value++` 局部驱动 `SpeedtestDialPainter`。

2. **三阶段 HTTP 测量引擎（`_startTest`）**：
   - **Pre-flight 检查**：代理模式（`_useProxy == true`）先检查核心运行状态与 `ClashSettingManager.getMixedPort()`，未启动则弹出带「切换至直连」动作的提示条。
   - **Phase 1：Ping & Jitter（`_runPingTest`）**：固定同一目标 URL 连续发送 6 次 HTTP GET 探测，由 `SpeedTestScreen.computePingAndJitter` 丢弃第 1 次冷握手（TCP/TLS）样本后计算平均 RTT 与相邻样本绝对差均值（Jitter）。
   - **Phase 2：自适应多流下载（`_runDownloadTest`）**：持续 8 秒（前 `1500ms` 为预热期不计入稳态均值），初始启动 4 个并发 Worker；当 `120ms` 采样窗口平滑速率 `> 50 Mbps` 时扩容至 8 并发，`> 180 Mbps` 时扩容至 10 并发；主测速节点异常时自动切换至 Cloudflare fallback URL。
   - **Phase 3：分块多流上传（`_runUploadTest`）**：持续 6 秒（前 `1200ms` 预热），使用 `256 KB` 内存块避免慢速上行链路 5 秒超时饿死；初始 4 并发，速率 `> 30 Mbps` 时扩容至 6 并发。
   - **场景评级与历史存储**：结束后通过 `NetworkGrade.calculate` 输出游戏/流媒体/会议三项评级，并将最近 30 条 `SpeedTestRecord` 持久化到 `LocalStorage`（key 为 `speedtest_history`）。

---

### 第 5 步：接入五级网络诊断与域名排障（`NetCheckScreen`）

在 [lib/app/utils/network_diagnostics.dart](../../lib/app/utils/network_diagnostics.dart) 与 [lib/screens/net_check_screen.dart](../../lib/screens/net_check_screen.dart) 中提供双标签页排障界面：

1. **Tab 1 — 五级并发健康诊断（`NetworkDiagnostics.runDiagnostics`）**：
   - **Phase A（并发执行）**：
     - `DiagnosticStepId.physicalNetwork`：枚举物理网卡并过滤虚拟网卡（`tun`、`utun`、`mihomo`、`wintun` 等），竞速 TCP 53 端口连通性（失败扣 35 分）；
     - `DiagnosticStepId.dnsResolution`：校验本地 DNS 解析与 Fake-IP（`198.18.0.0/15`）引擎；
     - `DiagnosticStepId.coreAndPort`：检查核心存活与监听端口（失败扣 25 分）。
   - **Phase B（依赖核心状态并发执行）**：
     - `DiagnosticStepId.systemProxy`：比对系统代理设置与混合端口对齐情况；
     - `DiagnosticStepId.internetHandshake`：通过当前激活节点进行端到端公网握手（失败扣 25 分）。
   - 每个存在 `repairAction` 的异常步骤支持单步修复或调用 `NetworkDiagnostics.repairAllIssues` 一键自愈，并可导出完整报告到剪贴板。

2. **Tab 2 — 高级域名排查（`_startDomainCheck`）**：
   - 通过 `NetCheckScreen.normalizeDomainInput` 清洗输入的 URL/端口/路径，随后并发执行 4 项检测：Mihomo `A` / `AAAA` DNS 查询（自动标注 `[Fake-IP]` 或疑似污染）、TUN 直连 HTTP 探测、经 `MixedPort` 代理 HTTP 探测，以及非 iOS 平台的系统路由表提取（`SystemUtils.getRouteTable()`）。

---

## 5. 跨平台注意点与常见坑点

1. **桌面与移动端首页快捷开关差异**：在 `HomeScreenWidgetPart1` 中，Android 端左侧模式开关渲染 **分应用代理（`PerAppAndroidScreen`）**，支持热更新或自动重连；PC 端则渲染 **系统代理（`autoSetSystemProxy`）**，由 `VPNService.setSystemProxy(value)` 即时生效。
2. **macOS 后台保活特殊逻辑**：`HomeScreenWidgetPart1._onStatePaused()` 中，当 `Platform.isMacOS && SettingManager.getConfig().showTrayTraffic` 为 `true` 时，隐藏主窗口不会停止流量轮询定时器，以维持菜单栏实时网速刷新。
3. **测速内存与端口泄漏防护**：`SpeedTestScreen` 在 `dispose()` 和 `_stopTest()` 中均置位 `_aborted = true`、取消 `_sampleTimer` 并强制关闭 `HttpClient(force: true)`，且下载阶段统一收集 `StreamSubscription` 并在退出时逐一 `cancel()`。
4. **iOS 路由表权限限制**：`NetCheckScreen` 的域名排查 Tab 显式通过 `if (!Platform.isIOS)` 跳过系统路由表抓取，避免沙盒越权报错。

---

## 6. 调试与验证命令

```bash
# 1. 验证侧边栏实时流量卡片（值更新、reset 与暗/亮模式 180px 布局）
flutter test test/sidebar_traffic_card_test.dart

# 2. 验证首页卡片管理、排序持久化与宽屏双栏布局
flutter test test/home_cards_manager_test.dart test/side_by_side_layout_test.dart test/settings_and_home_cards_test.dart

# 3. 验证代理节点分组、区域滚动与测速逻辑
flutter test test/proxy_group_test.dart test/region_scroll_test.dart test/speed_test_optimization_test.dart

# 4. 验证五级网络诊断、Fake-IP 识别与域名归一化
flutter test test/network_diagnostics_test.dart

# 5. 静态分析核心 UI 与诊断文件
flutter analyze lib/screens/home_screen_widgets.dart lib/screens/proxy_board_screen.dart lib/screens/speed_test_screen.dart lib/screens/net_check_screen.dart lib/app/utils/network_diagnostics.dart
```

<!-- tutorial-nav -->

---

← 上一篇：[05 · 主题体系、双端壳层与引导流](05-ui-shell-and-navigation.md) · [教程目录](README.md) · 下一篇：[07 · 10 语言国际化与备份同步](07-i18n-backup-and-sync.md) →
