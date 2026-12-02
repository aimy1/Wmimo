# ChainProxyManager（多跳链式代理）深度解析

## 1. 模块定位与职责边界

`ChainProxyManager` 是 Wmimo 的多跳链式代理（中转/前置代理）管理引擎，允许用户将当前订阅中的节点（以及入口跳可选的策略组）自由串联成 2 到 5 跳的链路（`[入口节点, ...中转节点, 落地出口节点]`），并自动转换为 Mihomo 原生支持的 `dialer-proxy` 配置注入到当前配置文件中。

其核心边界如下：
- **配置持久化与注入解耦**：链式代理条目独立保存在用户数据根目录的 `chain_proxies.json`，不污染原始订阅元数据（`profiles.json`）；注入到订阅 `.yaml` 时使用可逆标记块，支持幂等重生成与一键剥离。
- **与 `ProfileManager` / `VPNService` 协作**：`ProfileManager.prepare` 与 `ProfileManager.update` 会主动调用 `ChainProxyManager.applyToProfile` 重新注入链式节点；而在用户编辑/启停链式代理时，`ChainProxyManager.applyToCurrentAndReload` 会原地更新当前激活的订阅文件，清除 `ProxyNodeLoader` 缓存，并在内核运行中时执行平滑热重载（`VPNService.reload(..., smooth: true)`）。
- **UI 边界**：配置列表与延迟测试、一键启用由 `ChainProxyScreen` 承担；链路编辑、拓扑预览、合法性校验与多跳节点选择器由 `ChainProxyEditDialog`（含 `_ChainNodePickerSheet`）承担；`proxy_board_screen.dart` 仅负责展示链式入口状态角标并过滤内部中转辅助跳节点。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 链式代理核心管理器 | [chain_proxy_manager.dart](../../../lib/app/modules/chain_proxy_manager.dart) | `ChainProxyItem` 模型、多跳校验 `validateItem`、`dialer-proxy` 生成与可逆 YAML 注入、主策略组激活/回退 |
| 链式代理管理页 | [chain_proxy_screen.dart](../../../lib/screens/chain_proxy_screen.dart) | 链路列表卡片、启用开关、实时延迟测速、“立即使用/使用中”切换 |
| 链路编辑弹窗与选择器 | [chain_proxy_edit_dialog.dart](../../../lib/screens/chain_proxy_edit_dialog.dart) | 最多 5 跳可视化拓扑编排、中转跳增删交换、节点/组筛选防呆 |
| 节点面板集成 | [proxy_board_screen.dart](../../../lib/screens/proxy_board_screen.dart) | 过滤中转辅助跳节点、顶部链式代理状态 Banner 与跳数角标展示 |
| 单元测试 | [chain_proxy_test.dart](../../../test/chain_proxy_test.dart) | YAML `dialer-proxy` 注入、零缩进格式兼容、幂等清理与辅助命名识别测试 |
| 集成测试 | [chain_proxy_manager_test.dart](../../../test/chain_proxy_manager_test.dart) | `addOrUpdate`、`applyToProfile`、`removeInjectedBlock` 与 `delete` 生命周期测试 |

---

## 3. 多跳 `dialer-proxy` 注入与热重载流程

Mihomo 的链式代理通过后一跳代理配置中的 `dialer-proxy` 字段指向前一跳节点实现。对于多于 2 跳的链路 `[H1, H2, H3]`，`ChainProxyManager` 会生成中间辅助跳节点 `⛓️ <chainName> · Hop 2`（指向 `H1`）和最终出口节点 `<chainName>`（指向 `⛓️ <chainName> · Hop 2`）：

```mermaid
flowchart LR
    Local["本地流量"] --> H1["Hop 1 入口节点或策略组 (hop1)"]
    H1 -->|"dialer-proxy = hop1"| H2["中转跳辅助节点 (⛓️ Chain · Hop 2, 克隆 H2)"]
    H2 -->|"dialer-proxy = ⛓️ Chain · Hop 2"| H3["最终落地链式节点 (chain.name, 克隆 H3)"]
    H3 --> Internet["目标互联网"]
```

当用户在 UI 中保存或启用一条链式代理时，完整状态流转如下：

```mermaid
sequenceDiagram
    autonumber
    participant UI as "ChainProxyScreen / EditDialog"
    participant CPM as "ChainProxyManager"
    participant File as "当前激活订阅 .yaml"
    participant PNL as "ProxyNodeLoader"
    participant VPN as "VPNService & ClashHttpApi"

    UI->>CPM: "addOrUpdate(item) / toggle(id, enabled)"
    CPM->>CPM: "save() 原子写入 chain_proxies.json"
    CPM->>CPM: "applyToCurrentAndReload()"
    CPM->>File: "removeInjectedBlock() 清除历史注入块"
    CPM->>CPM: "validateItem() & 构建多跳 dialer-proxy JSON 行"
    CPM->>File: "_injectIntoProxiesSection() + _injectIntoSelectorGroups()"
    CPM->>PNL: "clearCache(current.id)"
    alt "VPN 正在运行"
        CPM->>VPN: "VPNService.reload(3s, smooth: true)"
    end
    opt "用户点击 使用"
        UI->>CPM: "activateChainInPrimaryGroup(item.name)"
        CPM->>VPN: "ClashHttpApi.setProxiesNode(primaryGroup, item.name)"
    end
```

---

## 4. 关键数据结构与核心实现解析

### 4.1 `ChainProxyItem`：向后兼容的数据模型

[chain_proxy_manager.dart](../../../lib/app/modules/chain_proxy_manager.dart#L16-L83) 支持从 2 跳到 N 跳（UI 限制 `_kMaxHops = 5`），同时保留旧版 `hop1`/`hop2` 字段序列化兼容：

```dart
class ChainProxyItem {
  String id;
  String name;
  List<String> hops; // 有序列表: [entry, ...transits, exit]，长度 >= 2
  bool enabled;
  int? delay;        // 仅内存测速结果缓存或序列化显示

  String get hop1 => hops.isNotEmpty ? hops.first : '';
  String get hop2 => hops.length >= 2 ? hops.last : '';
}
```
在 `ChainProxyItem.fromJson` 中：若存在 `hops` 列表则直接解析并过滤空字符串；若来自旧版本配置（仅有 `hop1` 与 `hop2`），自动降级组装为 `[hop1, hop2]`。

### 4.2 多跳合法性校验：`validateItem`

[chain_proxy_manager.dart](../../../lib/app/modules/chain_proxy_manager.dart#L281-L338) 定义了严格的前置校验枚举 `ChainValidationIssue`：

- `emptyName`：链路名称为空。
- `insufficientHops`：跳数少于 2。
- `emptyHop`：任意一跳为空。
- `duplicateHops`：同一链路出现重复节点名（防止 `dialer-proxy` 自环死锁）。
- `missingHop`：目标节点在当前激活订阅中不存在（例如切换订阅后旧节点失效）。
- `groupInNonEntryHop`：**关键限制**——第 0 跳（Entry）允许选择策略组（如 `自动选择`）或实体节点，但第 `1..n-1` 跳（中转跳与落地跳）**必须**是实体代理节点（`proxyNames.contains(hop)`）。原因在于 `ChainProxyManager` 需要从 `proxyConfigMap[hopKey]` 克隆真实的服务器/端口/密码/传输协议配置并注入 `dialer-proxy`，而策略组无法作为落地协议节点被克隆。

### 4.3 幂等、可逆的 YAML 注入机制

为了避免破坏原始订阅的 YAML 注释、缩进或导致全量重解析重写丢失格式，[chain_proxy_manager.dart](../../../lib/app/modules/chain_proxy_manager.dart#L360-L700) 采用了基于标记的文本行级注入策略：

1. **先剥离再注入**：`applyToProfileContent` 首先执行 `removeInjectedBlock(rawContent)`：
   - 使用正则移除 `# BEGIN WMIMO CHAIN PROXIES` 到 `# END WMIMO CHAIN PROXIES` 之间的整个块；
   - 使用正则移除所有行尾带有 `# WMIMO_CHAIN_PROXY_ITEM` 注释的策略组成员行。
2. **名称冲突防护**：构建 `reservedNames` 集合（包含已有 `proxies`、`proxy-groups` 及 `DIRECT`/`REJECT`/`REJECT-DROP`/`PASS`）。若 `chain.name` 与现有节点重名则跳过该条目；中间辅助跳名称 `⛓️ ${effectiveFinalName} · Hop ${i + 1}` 若冲突则自动追加 `($suffix)`。
3. **注入 `proxies:` 段（`_injectIntoProxiesSection`）**：
   - 自动探测原文件 `proxies:` 下列表项的缩进（兼容零缩进 `- name: ...` 与常见 2 空格缩进，以及空数组 `proxies: []` 自动展开为 `proxies:`）；
   - 将每个生成的 `dialer-proxy` 节点 Map 经 `jsonEncode` 序列化为单行流式映射（Flow Mapping，合法 YAML 1.2 子集）插入首行之后，避免多行 YAML 缩进错位问题。
4. **注入 `proxy-groups:` 段（`_injectIntoSelectorGroups`）**：
   - 自底向上（逆序遍历 `groupStarts`）处理每个策略组，防止插入行导致前序行号偏移；
   - 仅向类型为 `select` / `selector`（且非 `DIRECT`/`REJECT`）的策略组末尾注入 `finalChainNames`（不插入中间辅助跳）；
   - 若原策略组的 `proxies:` 为单行 Flow List（如 `proxies: [A, B]`），自动展开为多行 Block List 再附加带 `# WMIMO_CHAIN_PROXY_ITEM` 标记的行。

### 4.4 一键启用与安全回退

[chain_proxy_manager.dart](../../../lib/app/modules/chain_proxy_manager.dart#L723-L798) 提供了双向切换接口：
- **`activateChainInPrimaryGroup(chainName)`**：通过 `ClashHttpApi.getProxies()` 获取实时组列表，优先在 `ClashHttpApi.findPrimaryRuleGroup(selectorGroups)` 找到的主规则策略组中切换选中 `chainName`；若主组未包含则回退到首个包含它的 `Selector` 组。
- **`deactivateChainInPrimaryGroup(chainName)`**：当用户取消“使用中”状态时，筛选当前组内第一个既不是自身、也不是生成链节点（`isGeneratedChainNodeName`）、也不是机场信息占位节点（`isInformationalDummyNodeName`，如 `剩余流量`、`套餐到期`）且非 `REJECT`/`REJECT-DROP` 的候选节点进行回退。

### 4.5 UI 层联动细节

- **`ChainProxyScreen`**（[chain_proxy_screen.dart](../../../lib/screens/chain_proxy_screen.dart)）：加载节点时主动过滤掉 `DIRECT`、`REJECT`、`GLOBAL`、`PASS` 及 `isGeneratedChainNodeName(n.name)` 节点，防止链式节点套娃污染候选池；支持并发测速全部已启用链路（`_testAllEnabledLatencies`）。
- **`ChainProxyEditDialog`**（[chain_proxy_edit_dialog.dart](../../../lib/screens/chain_proxy_edit_dialog.dart)）：新建链路时智能跳过机场信息节点预选默认起终点，自动生成 `"🔗 <旗帜 入口> ➔ <旗帜 出口>"` 名称，实时计算所有跳已知延迟之和作为预估总延迟 `~$estimatedDelay ms`，支持最多 5 跳与相邻跳顺序互换（`_swapHops`）。
- **`ProxyBoardScreen`**（[proxy_board_screen.dart](../../../lib/screens/proxy_board_screen.dart#L319)）：在节点列表展示中隐藏中间跳 `isIntermediateHopNodeName(n.name)`，仅保留最终落地链式节点并为其渲染跳数角标。

---

## 5. 跨平台注意点、常见坑点与调试验证

### 常见坑点与注意事项
1. **切换订阅后的失效链路**：由于 `chain_proxies.json` 是全局存储的，切换到节点名称完全不同的新订阅后，旧链路会出现 `ChainValidationIssue.missingHop`，此时 `applyToProfileContent` 会自动跳过无效链路（不会写入非法 `dialer-proxy` 导致 Mihomo 启动崩溃），UI 卡片也会标红失效跳并提示用户重新编辑。
2. **禁用中间跳策略组限制**：在编辑中转或落地跳时，选择器只展示 `_concreteNodes`（非组类型）。即使强行在 JSON 中写入策略组作为第 2 跳，`validateItem` 也会返回 `groupInNonEntryHop` 并拒绝注入。
3. **跨平台换行符与 Emoji 字体回退**：`applyToProfileContent` 会检测原订阅文件的 `\r\n` vs `\n` 换行风格并在输出时保持一致；UI 在 Windows 上为链式名称与节点名称显式指定了 `fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null` 以保证国旗与 `🔗` / `⛓️` 正常渲染。
4. **Windows 原子写兜底**：`ChainProxyManager._atomicWrite` 与 `save()` 均对 Windows 覆盖写做了先重命名旧文件再替换的兼容处理。

### 调试与验证命令
```bash
# 运行链式代理 YAML 注入、清理与辅助判断测试
flutter test test/chain_proxy_test.dart

# 运行 ChainProxyManager 持久化与订阅文件集成测试
flutter test test/chain_proxy_manager_test.dart
```
