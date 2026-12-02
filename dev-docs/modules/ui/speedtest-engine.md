# 宽带测速引擎、物理弹簧仪表盘与网络评级（Speedtest Engine）

> 本文档深入解析 Wmimo 内置测速引擎（`SpeedTestScreen`）与数据/绘图模型（`speed_test_models.dart`）：涵盖代理/直连双模式 HttpClient 路由、多并发自适应扩缩容吞吐压测、冷启动预热剔除算法、按需 120Hz 弹簧指针物理引擎及多场景网络质量评级。

---

## 1. 模块定位与边界

- **测速引擎（`SpeedTestScreen`）**：从首页快捷工具栏进入，提供 **当前代理（经 Clash Mixed Port）** 与 **直连** 两种模式，按 `Ping & Jitter -> Multi-stream Download -> Multi-stream Upload -> Completed` 四阶段流水线运行，支持 4 个全球 CDN 测速服务器自动择优与测速历史持久化（最多保存 30 条）。
- **视觉与评分模型（`speed_test_models.dart`）**：
  - `SpeedTestPhase`：测速状态机枚举（`idle` / `ping` / `download` / `upload` / `completed` / `stopped`）。
  - `SpeedTestServer`：预置 Cloudflare Anycast、Fast.com/Netflix、Apple/Akamai CDN、CacheFly CDN 四大测速源。
  - `SpeedtestDialPainter` & `speedToProgress`：270° 仿 Speedtest 物理刻度盘与分段线性刻度映射。
  - `SpeedChartPainter`：下载/上传双波形面积曲线绘制器。
  - `NetworkGrade`：从 Ping/Jitter/Download/Upload 四维指标计算 **电竞游戏**（S/A/B/C）、**流媒体**（8K/4K/1080P/SD）和 **视频会议**（极佳/良好/一般）场景评级。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 测速状态机、并发压测与弹簧物理引擎 | [speed_test_screen.dart](../../../lib/screens/speed_test_screen.dart) | `SpeedTestScreen`, `_SpeedTestScreenState` |
| 测速服务器预设、仪表盘画笔与网络评级 | [speed_test_models.dart](../../../lib/screens/widgets/speed_test_models.dart) | `SpeedTestPhase`, `SpeedTestServer`, `NetworkGrade`, `SpeedTestRecord`, `SpeedtestDialPainter`, `SpeedChartPainter`, `speedToProgress` |
| 活跃代理节点名称解析 | [network_diagnostics.dart](../../../lib/app/utils/network_diagnostics.dart) | `NetworkDiagnostics.resolveActiveProxyNode` |
| 测速算法与表盘单元测试 | [speed_test_optimization_test.dart](../../../test/speed_test_optimization_test.dart) | — |

---

## 3. 四阶段测速状态机与核心算法

### 3.1 测速主流程状态图

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> PreCheck: "点击开始 (_startTest)"
    PreCheck --> Idle: "_useProxy && (!VPNStarted || mixedPort <= 0): 提示切换直连"
    PreCheck --> Ping: "前置校验通过 -> 清零状态, _aborted = false"
    Ping --> Download: "6 次同源 HTTP RTT 采样结束 -> _runDownloadTest()"
    Download --> Upload: "8s 下载完成 (1.5s 预热剔除) -> _runUploadTest()"
    Upload --> Completed: "6s 上传完成 (1.2s 预热剔除) & 有有效数据"
    Upload --> Stopped: "所有指标均为 0 -> testFailedNoData"
    Ping --> Stopped: "用户点击停止 (_stopTest) 或异常"
    Download --> Stopped: "用户点击停止 (_stopTest) 或异常"
    Completed --> Completed: "保存 SpeedTestRecord (LocalStorage max 30)"
```

### 3.2 HttpClient 代理与直连隔离

`_createHttpClient()` 创建独立 `HttpClient`（`connectionTimeout = 8s`、`maxConnectionsPerHost = 20`）：
- `_useProxy == true`：通过 `ClashSettingManager.getMixedPort()` 绑定 `client.findProxy = (Uri uri) => "PROXY 127.0.0.1:$mixedPort"`，强迫流量走代理隧道。
- `_useProxy == false`：显式置 `client.findProxy = null` 绕过本地代理进行直连基准测试。

### 3.3 Ping & Jitter（冷握手剔除算法）

`_runPingTest()` 向选定服务器的**同一个** `activeUrl` 连续发起 6 次 GET 请求（间隔 `70ms`，单次超时 `3s`；仅当首轮 `i == 0` 失败时才切换至备用 `pingUrls[1]`，保证后续 keep-alive RTT 不会被切域名污染）。
统计逻辑见 `SpeedTestScreen.computePingAndJitter(List<double> rawSamples)`：
- 当样本数大于 1 时，自动丢弃第 1 个包含 TCP/TLS 冷握手开销的样本（`rawSamples.sublist(1)`）。
- 平均延迟 `avg = sum(valid) / valid.length`；抖动 `jitter = sum(|valid[i] - valid[i-1]|) / (valid.length - 1)`。

### 3.4 多流下载 & 上传压测（预热剔除与动态扩缩容）

| 阶段 | 总时长 | 预热剔除窗口 | 初始并发 | 动态扩容阈值 | 单请求保护与容错 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Download** (`_runDownloadTest`) | `8s` | 前 `1500ms` | 4 workers | `> 50 Mbps` 扩至 8 workers；`> 180 Mbps` 扩至 10 workers (`maxWorkers`) | 附加随机参数 `w=$id&r=$rand` 防止 CDN 缓存；若主源返回非 2xx 或零字节失败，自动回退 `speed.cloudflare.com/__down?bytes=25000000` |
| **Upload** (`_runUploadTest`) | `6s` | 前 `1200ms` | 4 workers | `> 30 Mbps` 扩至 6 workers | 使用 `256 KB` 固定 `Uint8List` 块（防止慢速上行链路在 8s 超时窗口内饿死无回传） |

**实时速率平滑与最终均速计算**：
- 采样定时器每 `120ms` 计算一次区间瞬时速率 `instantMbps = (deltaBytes * 8.0) / (deltaUs / 1e6) / 1e6`，并取最近 3 次稳态样本的滑动平均作为表盘显示值与波形采样点（`_downloadSamples` / `_uploadSamples` 上限 64 点）。
- 测试结束时，剔除预热期间累计字节数 `warmupBytes` 与耗时 `steadyStartUs`，用稳态区间 `(totalBytes - warmupBytes)` 除以稳态时长计算最终准确均速 `_downloadFinalMbps` / `_uploadFinalMbps`。

---

## 4. 按需物理弹簧指针与分段线性刻度盘

### 4.1 零空闲消耗的 `Ticker` + `ValueNotifier` 局部刷新

早期的 120Hz 持续 `setState` 会导致页面空闲时仍在高频重建整棵 Widget 树。当前实现将表盘动画彻底隔离：
1. **按需启停（`_ensureTickerRunning`）**：`initState` 仅创建 `_ticker = createTicker(_onPhysicsTick)` 而不启动；只有调用 `_setTargetSpeed()` 时才启动 `Ticker`。
2. **弹簧阻尼动力学（`_onPhysicsTick`）**：
   - 采用二阶弹簧阻尼方程：`stiffness = 160.0`、`damping = 20.0`，计算指针加速度 `force + dampingForce` 积分更新 `_needleProgress`（钳位在 `[0.0, 1.05]` 允许轻微过冲回弹），数字显示 `_displaySpeedMbps` 以非对称平滑系数（上升 `0.18` / 下降 `0.12`）收敛。
   - 当指针位移误差 `< 0.0005`、角速度 `< 0.0005` 且速率差 `<= 0.05` 时，自动调用 `_ticker.stop()` 停表，空闲期 CPU 占用为 0（见 `test/speed_test_optimization_test.dart` 中的空闲稳态测试）。
3. **局部重绘作用域**：仅 270×270 的表盘区域包裹在 `ValueListenableBuilder<int>(valueListenable: _dialTick)` 与 `RepaintBoundary` 中，`_onPhysicsTick` 仅递增 `_dialTick.value++`，避免触发外层列表、历史记录和按钮的 rebuild。

### 4.2 非线性业务刻度映射（`speedToProgress` & `SpeedtestDialPainter`）

270° 圆弧（起始角 `135°`，扫角 `270°`）被 `kSpeedtestDialTicks` 均分为 8 段（每段占 `1 / 8` 弧度），使常规宽带与千兆宽带均具备良好辨识度：

`[0, 1, 5, 10, 50, 100, 250, 500, 1000(1G)]` Mbps

- 其中 `50 Mbps` 恰好位于 `0.5`（正上方 12 点钟位置），每段内部细分为 5 个小刻度（`subDivisionsPerSegment = 5`），不与主刻度重叠。
- 指针带有平衡尾翼（`tailLength = 12.0`）与三层中心轴盘，并开启 `FontFeature.tabularFigures()` 防止数字跳变抖动。

---

## 5. 多场景网络质量评级（`NetworkGrade`）

测试完成后，`NetworkGrade.calculate` 根据实测值给出三大场景评级（并支持通过 `_shareResult()` 复制文本战报）：

| 评估维度 | 评级档位 | 判定条件 |
| :--- | :--- | :--- |
| **电竞游戏（Game）** | `S 级` / `A 级` / `B 级` / `C 级` | S: `0 < ping <= 45 && jitter <= 10`；A: `ping <= 85 && jitter <= 20`；B: `ping <= 160`；其余为 C |
| **流媒体（Stream）** | `8K 超清` / `4K 臻彩` / `1080P` / `标清` | 8K: `download >= 80`；4K: `>= 30`；1080P: `>= 12`；其余为标清 |
| **视频会议（Meeting）** | `极佳` / `良好` / `一般` | 极佳: `upload >= 20 && jitter <= 15`；良好: `upload >= 6 && jitter <= 30`；其余为一般 |

---

## 6. 跨平台注意点与验证命令

### 常见坑点
1. **代理模式未启动内核时的防御**：在 `_startTest()` 开头会检查 `VPNService.getStarted()` 与 `ClashSettingManager.getMixedPort() > 0`，未运行时阻止空跑并在底部 SnackBar 与顶部告警条中提供一键 **切换至直连** 按钮。
2. **Widget 测试中的帧沉降**：`SpeedTestScreen` 使用物理弹簧 `Ticker`，只有当 `settled` 条件满足后才会停止 `Ticker`；因此在 Widget 测试中使用 `pumpAndSettle` 时，只要指针处于静止状态即可迅速完成沉降而不会超时。
3. **测速历史存储上限**：`_saveHistory()` 通过 `LocalStorage.write('speedtest_history', ...)` 仅持久化最近 `30` 条 `SpeedTestRecord`，避免长期使用后 JSON 膨胀。

### 调试与验证命令

```bash
# 测速服务器预设、NetworkGrade 分级、Record 序列化、冷握手剔除、刻度盘映射与空闲重建测试
flutter test test/speed_test_optimization_test.dart
```
