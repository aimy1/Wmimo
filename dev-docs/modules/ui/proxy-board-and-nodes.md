# 代理面板、节点地区识别与排序过滤机制

> 本文档深入解析 Wmimo 代理面板（`ProxyBoardScreen`）的在线/离线双源节点加载、策略组合成与出站模式切换、并发延迟测速引擎，以及节点地区识别与过滤排序辅助类（`NodeRegionHelper`、`LatencyTestTarget`、`ProxyNodeLoader`）。

---

## 1. 模块定位与边界

- **代理面板视图（`ProxyBoardScreen`）**：位于 Tab 1，负责展示代理策略组与响应式节点卡片网格（1~4 列自适应），支持 `rule` / `global` / `direct` 模式切换、节点切换与离线预选缓存、分场景延迟测速、正则/关键词搜索、按地区/超时过滤、7 种排序方式及链式代理（`ChainProxyScreen`）状态联动。
- **节点地区识别（`NodeRegionHelper`）**：基于 25 个预置国家/地区词典与正则词边界匹配，为任意节点名称自动解析 `NodeRegion`（地区码、中英文名、国旗 Emoji），去除重复前置国旗并统计各地区节点数量。
- **测速目标预设（`LatencyTestTarget`）**：提供默认（跟随设置）、Cloudflare、Google/YouTube、OpenAI、Bilibili、Netflix、GitHub 及自定义 URL 目标切换，驱动单节点、策略组及全节点延迟测速。
- **离线/冷启动解析器（`ProxyNodeLoader`）**：当 VPN 核心尚未启动或节点不含分组时，利用 `Isolate.run` 异步解析本地订阅 YAML / Base64 / 节点 URI，并支持自动合成 `节点选择` / `自动选择` / `故障转移` 及地区分组。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 代理策略组与节点看板 UI | [proxy_board_screen.dart](../../../lib/screens/proxy_board_screen.dart) | `ProxyBoardScreen`, `_ProxyBoardScreenState`, `NodeLatencyState` |
| 节点地区识别与测速目标预设 | [node_region_helper.dart](../../../lib/app/utils/node_region_helper.dart) | `NodeRegionHelper`, `NodeRegion`, `RegionNodeSummary`, `LatencyTestTarget` |
| 离线订阅节点解析与缓存 | [proxy_node_loader.dart](../../../lib/app/utils/proxy_node_loader.dart) | `ProxyNodeLoader` |
| 链式代理状态联动与跳转 | [chain_proxy_manager.dart](../../../lib/app/modules/chain_proxy_manager.dart), [chain_proxy_screen.dart](../../../lib/screens/chain_proxy_screen.dart) | `ChainProxyManager`, `ChainProxyScreen` |
| Clash HTTP API 模型与链解析 | [clash_http_api.dart](../../../lib/app/clash/clash_http_api.dart) | `ClashHttpApi`, `ClashProxiesNode`, `ClashProtocolType` |
| 场景品牌矢量图标组件 | [brand_vector_icon.dart](../../../lib/screens/widgets/brand_vector_icon.dart) | `BrandVectorIcon` |

---

## 3. 在线/离线节点加载与策略组编排

### 3.1 数据加载与离线预选同步流程

```mermaid
flowchart TD
    Trigger["进入页面 / VPN 状态变更 / 订阅变更 / 切换模式"] --> Debounce["_debouncedFetchProxies() 合并短时重复刷新"]
    Debounce --> CheckStarted{"VPNService.getStarted() ?"}
    CheckStarted -->|"true (在线)"| FlushPending["提交离线缓存的 _pendingGroupSelections"]
    FlushPending --> ApiGet["ClashHttpApi.getProxies()"]
    ApiGet --> ValidCheck{"包含分组且存在真实叶子节点?"}
    ValidCheck -->|"是"| UseApi["采用核心实时数据"]
    ValidCheck -->|"否"| FallbackOffline
    CheckStarted -->|"false (离线)"| FallbackOffline["ProxyNodeLoader.loadCurrentProfileNodes()"]
    FallbackOffline --> RestorePending["回填 _pendingGroupSelections 中的预选状态"]
    UseApi & RestorePending --> MergeDelays["合并已测延迟 existingDelays & _recalculateGroupDelays()"]
    MergeDelays --> UpdateNotifiers["更新 _nodeLatencyNotifiers -> 局部刷新节点卡片"]
```

核心设计亮点：
1. **并发防重入保护**：`_fetchProxies` 通过 `_isFetchingProxies` 与 `_hasPendingFetch` 标志防止并发请求交错覆盖；事件源通过 `_debouncedFetchProxies(300ms)` 节流。
2. **离线预选无缝衔接**：在 VPN 未启动时点击 `Selector` 组内节点，会把选中关系写入 `_pendingGroupSelections[group.name] = node.name` 并立即在 UI 展示选中态；一旦 VPN 启动后首次 `_fetchProxies`，优先将其逐一同步至内核（`ClashHttpApi.setProxiesNode`）。
3. **无分组订阅的兜底合成**：
   - 在 `_getProxyGroups()` 中，若当前配置没有任何包含真实叶子节点（`isRealLeafProxy`）的策略组，前端自动合成 `Selector`（`proxySelection`）、`URLTest`（`autoSelect`）及 HK/JP/SG/TW/US/KR 地区组。
   - 在 `ProxyNodeLoader.ensureProfileHasProxyGroups()` 中，则会在 `Isolate.run` 内将 Base64/URI 转换为 Clash YAML，自动生成 `节点选择`、`自动选择`、`故障转移`、14 个国旗地区 `url-test` 分组以及 `GLOBAL`，并以 `.orig` 保留原始订阅备份。
4. **真实叶子节点判定（`isRealLeafProxy`）**：过滤掉策略组类型、链式代理中间跳节点（`ChainProxyManager.isIntermediateHopNodeName`）以及 `DIRECT`、`REJECT`、`REJECT-DROP`、`PASS`、`PASS-RULE`、`COMPATIBLE`、`DNS`、`GLOBAL`、`PROXY` 等内置虚拟适配器。

### 3.2 出站模式与策略组切换

- 顶部工具栏内嵌三态切换条 `[ 规则 | 全局 | 直连 ]`：
  - `global` 模式：仅展示 `GLOBAL` 策略组（若原配置缺失则在 UI 侧动态构造包含全部叶子节点与分组的 `GLOBAL` 组）。
  - `rule` / `direct` 模式：过滤掉 `GLOBAL`，展示其余业务/地区策略组；处于 `direct` 模式时顶部额外显示琥珀色提醒横幅，提供一键切回 `rule` 模式按钮。
- 点击非手动组（如 `URLTest` / `Fallback` / `LoadBalance`）内的节点时，`_selectNode()` 会弹出 SnackBar 提示该组为自动调度类型（`autoGroupTip`）而拒绝手动覆写。

---

## 4. 节点地区识别引擎（`NodeRegionHelper`）

`NodeRegionHelper` 负责将杂乱的机场节点命名归一化为标准地区与国旗展示：

### 4.1 四级优先级识别管道

```mermaid
flowchart LR
    Input["原始节点名 nodeName"] --> Cache{"命中 _regionCache (上限 8000)?"}
    Cache -->|"是"| Hit["直接返回 NodeRegion"]
    Cache -->|"否"| Special["1. 特殊系统组匹配: 自动/AUTO/URL-TEST -> ⚡, 故障/FALLBACK -> 🛡️, 直连/DIRECT -> 🎯, 拒绝/REJECT -> 🚫"]
    Special -->|"未命中"| LongKW["2. 遍历 25 个 knownRegions: 非 ASCII 中文关键词 或 >=4 字符拉丁全称 (如 HONG KONG, TOKYO)"]
    LongKW -->|"未命中"| ShortCode["3. 严格词边界正则匹配 2/3 位国家代码与机场三字码 (如 HK, HKG, NRT, LAX, SJC)"]
    ShortCode -->|"未命中"| Other["4. 兜底返回 NodeRegion.other (🌐)"]
```

- **防误匹配正则**：`_getCodeRegex(code)` 使用 `(^|[^a-zA-Z0-9])CODE([^a-zA-Z0-9]|$)`（不区分大小写），避免像 `US` 误命中 `PLUS` / `CUSTOM`、或 `IN` 误命中 `SINGAPORE` 等子串问题。
- **长关键词优先于短代码**：先匹配中文城市/国家及长英文全称，再匹配短代码（例如 `"日本东京"`、`"Singapore"` 先于短码命中）。
- **重复国旗剥离**：`getDisplayNameWithoutFlag(nodeName)` 检测节点名是否以 `getFlag(nodeName)` 返回的国旗开头，若存在则剥离前置国旗并保留后续倍率、编号等全部信息（防止 UI 上国旗图标与节点名内自带国旗重复显示）。
- **地区统计栏**：`extractAvailableRegions(leafNodes)` 按 `knownRegions` 预定义顺序输出数量大于 0 的地区摘要 `RegionNodeSummary`，并在首项插入 `ALL`，末项追加 `OTHER`。

---

## 5. 排序、过滤与并发延迟测速

### 5.1 过滤与排序链路（`_getNodesForGroup`）

对每个策略组内的成员列表按固定 4 步流水线处理：
1. **地区过滤（`_selectedRegionCode != "ALL"`）**：仅保留属于选定地区码的真实叶子节点。
2. **隐藏超时节点（`_hideTimeoutNodes`）**：过滤 `delay != null && delay < 0`（测速失败/超时）的节点。
3. **搜索与正则匹配（`_searchKeyword`）**：若输入包含 `|`、`.*`、`^`、`$`、`\d`、`[`、`(` 等正则特征字符，则自动编译大小写不敏感 `RegExp`；同时匹配节点名、地区中英文名、地区码及协议类型（`n.type`）。
4. **7 种排序模式（`_sortMode`）**：
   - `default`：保持订阅原始顺序。
   - `delay_asc` / `delay_desc`：按延迟升/降序；升序时 `delay < 0`（超时）赋予惩罚分 `9999999`，`delay == null` 或 `0`（未测速）赋予 `999999`，确保有效低延迟节点排在最前。
   - `name_asc` / `name_desc`：按节点名称字典序。
   - `region`：按识别出的地区中文名分组排序后按名称次级排序。
   - `multiplier`：通过 `ProxyBoardScreen.extractMultiplier`（正则 `(\d+(?:\.\d+)?)\s*[xX倍]`）提取流量倍率并升序排列，缺省视为 `1.0`。

### 5.2 局部延迟状态与并发测速

- **粒度化刷新（`NodeLatencyState`）**：每个节点通过 `_nodeLatencyNotifiers[nodeName]`（`ValueNotifier<NodeLatencyState>`）驱动 `_buildNodeLatencyBadge`，单节点测速中仅重绘对应徽章的 `CircularProgressIndicator` 与延迟数值，不触发整页列表重建。
- **未连接自动拉起核心**：在未连接 VPN 时点击单节点、分组或全节点测速，会自动调用 `VpnActionHandler.vpnConnect?.call("proxy_test", false)` 并轮询等待最多 `15 × 300ms = 4.5s` 直至核心就绪。
- **分组与全局并发策略**：
  - `_testGroupDelay(group)`：优先调用内核原生批量接口 `ClashHttpApi.getGroupDelay(group.name)`；若失败则回退至上限 `16` 个并发 worker 的单节点队列测速。
  - `_testAllDelay()`：去重收集全部策略组及游离叶子节点，启动上限 `20` 个并发 worker 执行测试。
  - `_testTimeoutNodesDelay()`：仅针对 `delay == null || delay <= 0` 的节点发起重测，最多 `16` 个并发 worker；测试结束后统一调用 `_recalculateGroupDelays()` 重算所有父策略组延迟并同步桌面小组件。
- **延迟颜色分段**：`< 300ms` 亮绿（`kColorGreenBright`）、`< 800ms` 浅绿（`Colors.lightGreen`）、`< 1200ms` 琥珀（`Colors.amber`）、`>= 1200ms` 橙色（`Colors.orange`）、`< 0` 显示红色 `"Error"`。

---

## 6. 跨平台注意点与验证命令

### 常见坑点
1. **Windows 国旗 Emoji 字体回退**：Windows 原生渲染部分 Emoji 时需要显式指定 `fontFamily: Platform.isWindows ? 'Emoji' : null` 或 `fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null`，否则国旗会退化为两字母代码方块。
2. **桌面端横向地区栏滚轮滑动**：Flutter 默认的水平 `ListView` 不响应鼠标垂直滚轮事件。`_buildRegionFilterBar` 外层包裹 `Listener(onPointerSignal: ...)` 将 `PointerScrollEvent.scrollDelta.dy` 转发至 `_regionScrollController.position.pointerScroll(delta)`，并通过 `ScrollConfiguration` 放开 `PointerDeviceKind.mouse` 与 `trackpad` 拖拽（参见 `test/region_scroll_test.dart`）。
3. **Windows 原子写文件锁**：`ProxyNodeLoader._atomicWrite` 在 Windows 上遇到目标文件存在时不能直接 `rename` 覆盖，需先将原文件重命名为 `.old_<timestamp>`，再将 `.tmp_<timestamp>` 重命名为目标路径后清理旧备份。

### 调试与验证命令

```bash
# 节点地区识别、机场三字码、重复国旗剥离与测速预设测试
flutter test test/node_region_helper_test.dart

# ProxyNodeLoader YAML/Base64 解析与策略组类型识别测试
flutter test test/proxy_group_test.dart

# 桌面端水平地区栏鼠标滚轮与拖拽滚动行为测试
flutter test test/region_scroll_test.dart

# 链式代理管理与节点过滤集成测试
flutter test test/chain_proxy_manager_test.dart test/chain_proxy_test.dart
```
