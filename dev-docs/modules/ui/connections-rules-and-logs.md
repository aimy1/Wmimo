# 连接监控、规则查看与实时日志流（Connections, Rules & Logs）

> 本文档深入解析 Wmimo 的三大核心运行时可观测性页面：实时连接监控（`ConnectionsScreen`）、分流规则查看（`RulesScreen`）及实时核心日志控制台（`LogsScreen`）。

---

## 1. 模块定位与边界

- **连接监控（`ConnectionsScreen`）**：位于主导航 Tab 3，负责每 `1.5s` 轮询 Clash Core 活跃连接，基于相邻两次采样差值计算每条连接的实时上下行速率，支持 TCP/UDP 协议筛选、多字段检索、6 种排序、连接详情 JSON 检视以及单条/全部连接强行关闭。
- **规则查看（`RulesScreen`）**：从首页快捷入口进入，实时拉取内核当前生效的分流规则（未连接 VPN 时自动回退解析本地订阅 YAML 的 `rules:` 区块），支持按 `DOMAIN` / `IP-CIDR` / `GEOIP` / `RULE-SET` / `MATCH` 等类型过滤及一键复制规则文本。
- **日志控制台（`LogsScreen`）**：从首页快捷入口进入，启动时先从磁盘日志文件尾部最多读取 `384 KB`（最近 `500` 行）以保证冷启动视图立即可读，随后连接 `ClashHttpApi.getLogsStream(level: "debug")` 实时流，采用 `120ms` 批量合批缓冲与最多 `2000` 条环形裁剪保证高吞吐场景下的 UI 流畅度。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 实时连接监控与单连接测速/断开 | [connections_screen.dart](../../../lib/screens/connections_screen.dart) | `ConnectionsScreen`, `_ConnectionsScreenState`, `ConnectionSortType`, `_TrafficSnapshot` |
| 分流规则在线/离线双源查看 | [rules_screen.dart](../../../lib/screens/rules_screen.dart) | `RulesScreen`, `_RulesScreenState` |
| 实时日志流与日志文件尾部解析 | [logs_screen.dart](../../../lib/screens/logs_screen.dart) | `LogsScreen`, `_LogsScreenState` |
| Clash HTTP API 连接/规则/日志模型 | [clash_http_api.dart](../../../lib/app/clash/clash_http_api.dart) | `ClashHttpApi`, `ClashConnections`, `ClashConnectionsTrack`, `ClashLog` |
| 离线规则提取器 | [proxy_node_loader.dart](../../../lib/app/utils/proxy_node_loader.dart) | `ProxyNodeLoader.loadCurrentProfileRules` |
| 统一应用栏与搜索输入框 | [wmimo_app_bar.dart](../../../lib/screens/widgets/wmimo_app_bar.dart) | `WmimoAppBar`, `WmimoSearchBar` |

---

## 3. 实时连接监控（`ConnectionsScreen`）

### 3.1 Tab 激活感知与后台节流

`ConnectionsScreen` 位于 `IndexedStack` 内，为避免非当前 Tab 或后台时持续轮询耗电，双重门控轮询条件：
- `didChangeDependencies()` 监听 `TickerMode.of(context)` 更新 `_isTabActive`：切换离开 Tab 3 时静默跳过轮询，切回 Tab 3 且开启自动刷新时立即触发一次 `_fetchConnections(silent: true)`。
- 订阅 `AppLifecycleStateNofity`：进入后台 `_onStatePaused()` 停止 `1500ms` 定时器，回到前台 `_onStateResumed()` 恢复定时器。

### 3.2 单连接实时速率差分与排序模型

```mermaid
flowchart LR
    Fetch["1.5s 周期拉取 ClashHttpApi.getConnections()"] --> Loop["遍历 conn in data.connections"]
    Loop --> CheckPrev{"_prevConnTraffic[conn.id] 存在?"}
    CheckPrev -->|"是且 dt > 0.3s"| Calc["upSpeed = (conn.upload - prev.upload) / dt<br/>downSpeed = (conn.download - prev.download) / dt"]
    CheckPrev -->|"否"| Zero["速率暂置 0，仅记录快照"]
    Calc & Zero --> Save["_prevConnTraffic[conn.id] = _TrafficSnapshot(upload, download, now)"]
    Save --> FilterSort["_filteredConnections: 协议过滤 -> 关键词多字段匹配 -> 6 种排序"]
```

- **过滤字段**：支持协议胶囊（`ALL` / `TCP` / `UDP`）和关键词匹配（同时覆盖 `host`、`destinationIP`、`sourceIP`、`rule`、`rulePayload`、`process`、`chains`）。在连接卡片中点击进程名或规则名，可直接将其填入 `_searchController` 进行快速反查。
- **6 种排序（`ConnectionSortType`）**：
  - `defaultOrder`：按 `start` 时间降序（最新建立的连接置顶）。
  - `downloadDesc` / `uploadDesc`：按累计下载/上传字节降序。
  - `speedDesc`：按 `(_connDownloadSpeeds[id] ?? 0) + (_connUploadSpeeds[id] ?? 0)` 实时总速率降序。
  - `durationDesc`：按 `start` 升序（持续时间最长置顶）。
  - `hostAsc`：按目标域名/IP 字典序。
- **交互操作**：支持单条关闭（`ClashHttpApi.closeConnection(id)`）、二次确认全部断开（`closeAllConnections()`），以及点击卡片打开详情弹窗（支持复制 Host、复制进程路径、复制完整 JSON 及断开连接）。

---

## 4. 分流规则查看（`RulesScreen`）

`RulesScreen` 实现了在线核心规则与离线订阅 YAML 规则的无缝降级：

1. **双源读取（`_fetchRules`）**：
   - 若 `VPNService.getStarted()` 为真，优先调用 `ClashHttpApi.getRules()` 获取核心运行时展开后的完整规则列表（含 `RULE-SET` 展开状态或核心默认规则）。
   - 若未连接或核心未返回数据，回退调用 `ProxyNodeLoader.loadCurrentProfileRules()` 直接解析当前激活订阅文件 `rules:` 区块。
2. **多维过滤与色彩语义**：
   - 顶部支持关键词检索（匹配 `type`、`payload`、`proxy`）与水平类型胶囊筛选：`ALL`、`DOMAIN`、`IP-CIDR`、`GEOIP`、`RULE-SET`、`MATCH`。
   - 规则类型徽章配色：DOMAIN 蓝（`kColorBlue`）、IP/CIDR 紫、GEO 青、RULE-SET 靛蓝、MATCH 橙；出站目标配色：`DIRECT` 绿（`kColorGreenBright`）、`REJECT` 红、其他策略组蓝。
3. **一键复制**：点击任意规则条目将其还原为标准 Clash 格式（`"$type,$payload,$proxy"` 或 `"$type,$proxy"`）写入剪贴板并弹出 SnackBar。

---

## 5. 实时日志控制台（`LogsScreen`）

### 5.1 历史加载 + 实时流双阶段管线

```mermaid
sequenceDiagram
    participant UI as LogsScreen
    participant File as "磁盘日志 (serviceLogFilePath / StdError)"
    participant Core as "ClashHttpApi.getLogsStream(debug)"

    UI->>File: 1. _loadFileLogs(): 读取尾部最多 384 KB / 500 行
    File-->>UI: ClashLog.fromLogLine() 解析并渲染
    UI->>Core: 2. VPNService.getStarted() == true -> 建立日志流订阅
    loop 高频日志到达
        Core-->>UI: onData(log) -> 追加到 _pendingLogs
        Note over UI: 若用户已上滑 (_userScrolledUp), 累加 _newLogsWhilePaused
    end
    UI->>UI: 每 120ms _batchUpdateTimer 批量合批写入 _logs (上限 2000 条)
    Core-->>UI: onError / onDone -> 3s 后 _scheduleStreamReconnect() 重连
```

### 5.2 日志分级、类别提取与性能优化

1. **日志级别归一化（`LogsScreen.normalizeLevel`）**：将原始 `type` 统一归类为 `ERROR`（含 `error`/`fatal`）、`WARN`（含 `warning`/`warn`）、`DEBUG`（`debug`）和 `INFO`（默认/未知），并在筛选栏动态展示各级别实时计数 `_cachedLevelCounts`。
2. **类别标签提取与前缀剥离（`LogsScreen.parseLogCategory`）**：
   - 自动识别 `[DNS]`、`[TCP]`、`[UDP]`、`[Rule]` / `match rule`、`[Process]`、`[Sniffer]` 并生成彩色短标签（`DNS`、`TCP`、`UDP`、`RULE`、`PROC`、`SNIFF`）。
   - 同时从正文头部剥离对应 `[Prefix]` 以节省列表横向空间；点击某条日志打开详情 BottomSheet 后，可一键点击“按类别过滤”将 `rawBracketTag` 填入搜索框。
3. **高吞吐防卡顿机制**：
   - **磁盘尾部定长读取（`_parseLinesFromTail`）**：若日志文件大于 `384 * 1024` 字节，通过 `RandomAccessFile.setPosition(length - maxReadBytes)` 仅读取尾部 `384 KB`（丢弃首行截断残片），再截取最后 `500` 行解析，避免大日志文件引发 OOM。
   - **批量合批（`120ms`）与上限裁剪（`2000` 条）**：避免核心 debug 日志爆发时每条都触发 `setState`。
   - **单次扫描缓存（`_recomputeLogCaches`）**：在一次遍历中同时计算 `_cachedLevelCounts` 与 `_cachedFilteredLogs`，`build()` 直接读取缓存。
   - **智能滚动锁定**：监听 `_scrollController`，当距底部超过 `120px` 时判定用户正在回看历史（`_userScrolledUp = true`），暂停自动滚到底部并在底部中央弹出“回到底部 + N 条新日志”悬浮胶囊。

---

## 6. 跨平台注意点与验证命令

### 常见坑点
1. **日志行格式差异**：`ClashLog.fromLogLine` 需兼容标准 Go `logrus` 格式（`time="..." level=... msg="..."` 且含转义引号 `\"`）与裸文本/Panic 行（例如 `FATAL: ...` 自动归类为 `error`）。
2. **Windows 链路径 Emoji 渲染**：`ConnectionsScreen` 展示代理链 `chains.join('  ➜  ')` 时，在 Windows 上显式设置 `fontFamilyFallback: const ['Emoji']`，防止带国旗节点名的代理链出现乱码方块。
3. **日志文件回退**：当核心标准日志 `PathUtils.serviceLogFilePath()` 不存在或为空时，`_readRecentLogsFromFile()` 自动回退读取 `PathUtils.serviceStdErrorFilePath()`，便于排查内核启动崩溃类问题。

### 调试与验证命令

```bash
# 运行日志解析（logrus/转义引号/Panic 兜底）、级别归一化、类别标签剥离与过滤单元测试
flutter test test/logs_screen_test.dart
```
