# 5 级网络链路体检、单域名深度排查与自愈引擎（NetCheck & Diagnostics）

> 本文档深入解析 Wmimo 的双模式网络诊断界面（`NetCheckScreen`）与底层 5 级并发诊断/自愈引擎（`NetworkDiagnostics`），覆盖物理网卡探针、Fake-IP 与 DNS 污染识别、内核端口冲突检测、系统代理僵尸残留清理及单域名穿透排查。

---

## 1. 模块定位与边界

- **诊断 UI 工作台（`NetCheckScreen`）**：采用 `TabController(length: 2)` 划分为两大模式：
  1. **一键链路体检（Tab 0）**：展示健康评分环（0~100）、5 节点拓扑条（网卡 → DNS → 内核 → 代理 → 公网）、逐项可展开诊断卡片，以及单步/一键修复与诊断报告复制功能（支持 `autoStart: true` 进入即检）。
  2. **高级单域名排查（Tab 1）**：针对指定域名并行测试核心 DNS（A / AAAA 查询及 Fake-IP/污染检测）、经 TUN 直连 HTTPS、经 Mixed Port 代理 HTTPS 与本机路由表快照（非 iOS 平台）。
- **底层诊断引擎（`NetworkDiagnostics`）**：位于 `lib/app/utils/network_diagnostics.dart`，通过两阶段并发流水线（Phase A + Phase B）流式回调 `onStepUpdate` 刷新每一步状态，并为可修复故障绑定 `repairAction` 闭包，输出 `DiagnosticReport`。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 诊断 UI 工作台与单域名排查 | [net_check_screen.dart](../../../lib/screens/net_check_screen.dart) | `NetCheckScreen`, `_NetCheckScreenState` |
| 5 级并发诊断与自愈引擎 | [network_diagnostics.dart](../../../lib/app/utils/network_diagnostics.dart) | `NetworkDiagnostics`, `DiagnosticReport`, `DiagnosticStepResult`, `DiagnosticStepId`, `DiagnosticStatus` |
| 公共 IP / 路由表辅助工具 | [network_utils.dart](../../../lib/app/utils/network_utils.dart), [system_utils.dart](../../../lib/app/utils/system_utils.dart) | `NetworkUtils.isPublicIp`, `SystemUtils.getRouteTable` |
| 诊断模型、评分与 UI 测试 | [network_diagnostics_test.dart](../../../test/network_diagnostics_test.dart) | — |

---

## 3. 5 级并发诊断流水线与健康评分

### 3.1 Phase A / Phase B 并发编排架构

```mermaid
flowchart TD
    Start["NetworkDiagnostics.runDiagnostics()"] --> CoreCheck["VPNService.getStarted()"]
    CoreCheck --> PhaseA["Phase A: Future.wait 并发独立探针"]
    PhaseA --> S0["Step 1: _checkPhysicalNetwork<br/>物理网卡区分 + TCP:53 竞速探针"]
    PhaseA --> S1["Step 2: _checkDnsResolution<br/>系统 DNS + Core DNS 并行解析 + Fake-IP 检测"]
    PhaseA --> S2["Step 3: _checkCoreAndPort<br/>127.0.0.1 Mixed/API 端口探测 + getConfigs()"]

    S0 & S1 & S2 --> PhaseB["Phase B: 依赖内核状态的并发校验"]
    PhaseB --> S3["Step 4: _checkSystemProxy<br/>TUN 对齐校验 / 僵尸系统代理检测"]
    PhaseB --> S4["Step 5: _checkInternetHandshake<br/>Cloudflare 204 (回退 gstatic 204) 节点握手"]

    S3 & S4 --> Score["calculateHealthScore(steps) -> DiagnosticReport"]
```

每一步完成即通过 `onStepUpdate?.call(res)` 实时推送回 `NetCheckScreen`，UI 即刻更新进度环与拓扑条，无需等待最慢的网络超时完成。

### 3.2 五级诊断细则与内置自愈动作（`repairAction`）

| 步骤（`DiagnosticStepId`） | 核心检测逻辑 | 典型异常判定 | 绑定的 `repairAction` |
| :--- | :--- | :--- | :--- |
| **1. `physicalNetwork`** | 遍历 IPv4 `NetworkInterface.list(includeLoopback: false)`，跳过 `127.*` / `169.254.*`，用 `isVirtualInterfaceName()`（`tun`/`utun`/`ppp`/`wg`/`mihomo`/`sing-box`/`wintun`/`lo`）与 `isFakeIp()` 区分物理网卡；并发竞速连接 `223.5.5.5:53`、`114.114.114.114:53`、`1.1.1.1:53`（`_probeFastestGateway`，超时 `1500ms`） | 无非回环 IP → `failed`；全部 TCP:53 探针超时 → `warning` | 无（提示检查物理网络/网关） |
| **2. `dnsResolution`** | 并行执行系统 `InternetAddress.lookup('dns.alidns.com')`（3s 超时）与核心运行时的 `ClashHttpApi.dnsQuery('cp.cloudflare.com', queryType: 'A')`；识别 `198.18.0.0/15` Fake-IP 段 | 解析为空或异常 → `failed`；耗时 `> 800ms` → `warning` | `flushDnsCache`（Windows `ipconfig /flushdns`、macOS `dscacheutil` + `mDNSResponder`、Linux `systemd-resolve --flush-caches`） |
| **3. `coreAndPort`** | 并发 `Socket.connect('127.0.0.1', port, 600ms)` 探测 `mixedPort` 与 `apiPort`，并校验 `ClashHttpApi.getConfigs()` | 核心未运行但端口被占 → `failed`（端口冲突）；未启动 → `failed`；REST API 报错 → `failed` | 端口冲突/API 假死 → `VPNService.restart(5s)`；未启动 → `VPNService.start(10s)` |
| **4. `systemProxy`** | 移动端或桌面端 TUN 已开启时直接视为路由正常（`healthy`）；否则对比 `SettingManager.getConfig().autoSetSystemProxy` 与 `VPNService.getSystemProxyEnable()` | 核心已停但系统代理仍开启 → `failed`（僵尸代理残留）；期望开启但系统未生效 → `failed` | 僵尸代理 → `VPNService.resetAndCleanSystemProxy`；未生效 → `VPNService.setSystemProxy(true)` |
| **5. `internetHandshake`** | 若核心未运行则跳过（`warning`）；否则通过 `resolveActiveProxyNode()` 解析当前出站链叶子节点，调用 `ClashHttpApi.getDelay` 测试 `cp.cloudflare.com/generate_204`（失败回退 `www.gstatic.com/generate_204`，超时 `4s`） | 节点延迟 `<= 0` 或报错 → `failed`；延迟 `> 500ms` → `warning` | 无（建议在代理页切换更快节点） |

### 3.3 健康评分权重（`calculateHealthScore`）

满分 `100` 分，按以下扣分规则累计并下限钳位至 `0`：
- `DiagnosticStatus.failed`：
  - `physicalNetwork`：`-35` 分
  - `coreAndPort`：`-25` 分
  - `internetHandshake`：`-25` 分
  - 其他步骤（`dnsResolution` / `systemProxy`）：`-20` 分
- `DiagnosticStatus.warning`：统一 `-10` 分。

结论分级：`100` 极佳（`conclusionPerfect`）、`>= 80` 良好（`conclusionGood`）、`>= 50` 存在隐患（`conclusionWarning`）、`< 50` 严重异常（`conclusionCritical`）。

---

## 4. 一键自愈与高级单域名排查（Tab 1）

### 4.1 一键修复链路（`repairAllIssues`）

点击评分卡片上的“一键修复”按钮触发 `_repairAll()`，顺序遍历 `report.steps` 中状态为 `failed` 或 `warning` 且 `repairAction != null` 的步骤并执行修复；完成后自动重新运行 `_runDiagnostics()` 刷新健康评分与步骤状态。

### 4.2 单域名四维并行排查（`_startDomainCheck`）

用户输入 URL 或域名后，经 `NetCheckScreen.normalizeDomainInput(raw)` 剥离协议头（`https://`）、路径（`/path`）及端口号（`:443`），随后并发执行 4 项检测：
1. **DNS 查询（`_checkDns`）**：同时查询 `A` 与 `AAAA` 记录，标记 `198.18.0.0/15` 为 `[Fake-IP]`，非公网 IP（`!NetworkUtils.isPublicIp(ip)`）标记为疑似污染（`suspectedPollution`）。
2. **HTTP Via TUN（`_checkHttpDirect`）**：仅当 `coreConfig.tun.enable == true` 时使用 `findProxy = (_) => 'DIRECT'` 发起 `https://$domain/` 请求（`followRedirects = false`，超时 `10s`），否则显示 `tunNotEnabled`。
3. **HTTP Via Proxy（`_checkHttpWithMixPort`）**：强制通过 `PROXY 127.0.0.1:$mixPort` 发起请求验证代理节点链路可达性。
4. **系统路由表（`SystemUtils.getRouteTable`）**：非 iOS 平台采集本机路由表并支持折叠展开查看；右上角复制按钮可将完整排查结果导出至剪贴板。

---

## 5. 跨平台注意点与验证命令

### 常见坑点
1. **iOS 平台无系统代理与路由表查询**：Step 4 对 Android/iOS 与桌面 TUN 模式统一走虚接口校验分支，避免在移动端误报系统 HTTP 代理未设置；Tab 1 单域名排查在 `Platform.isIOS` 下隐藏并跳过 `SystemUtils.getRouteTable()`。
2. **Linux DNS 缓存刷新命令差异**：`flushDnsCache()` 在 Linux 上调用 `systemd-resolve --flush-caches`；部分非 systemd-resolved 发行版上若命令不存在会捕获异常并返回 `false`，但不会导致诊断流程崩溃。
3. **测试隔离（`autoStart: false`）**：`NetCheckScreen` 默认 `autoStart = true`，在 Widget 单元测试中应传入 `NetCheckScreen(autoStart: false)` 以避免触发真实网络 I/O 与后台 Timer 挂起。

### 调试与验证命令

```bash
# 运行 5 级诊断步骤模型、评分权重、虚拟网卡/Fake-IP 识别、域名归一化、修复逻辑与 UI 测试
flutter test test/network_diagnostics_test.dart
```
