# Mihomo Controller API 与配置模型（Clash API & Config）

本文档深入剖析 Wmimo 与 Mihomo 核心交互的两大基础模块：REST/Streaming 控制客户端 `ClashHttpApi`（[lib/app/clash/clash_http_api.dart](../../../lib/app/clash/clash_http_api.dart)）与强类型核心配置模型 `RawConfig`（[lib/app/clash/clash_config.dart](../../../lib/app/clash/clash_config.dart)），并结合配置管理器 `ClashSettingManager`（[lib/app/modules/clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart)）说明它们在运行期的协同机制。

## 1. 模块定位与职责边界

- **`clash_http_api.dart`（运行时控制面与数据模型）**：封装本地回环地址 `http://127.0.0.1:<controlPort>` 上的 Mihomo External Controller REST API 及长连接流接口，负责运行期状态查询（配置、连接、规则、节点）、节点切换、测速、热重载与 DNS 缓存清理，并提供 `ClashConfigs`、`ClashTraffic`、`ClashConnections`、`ClashLog`、`ClashProxies` 等响应解析模型。
- **`clash_config.dart`（静态配置 Schema 与覆写清理器）**：基于 `json_annotation` 定义完整的 Mihomo 配置对象树（根对象 `RawConfig` 及 `RawDNS`、`RawTun`、`RawSniffer`、`RawExtension` 等），并提供核心清理器 `MapHelper.removeNullOrEmpty`，决定哪些设置项会作为最终补丁写入 `service_core_patch_final.json`。

```mermaid
flowchart LR
    subgraph StaticConfig["静态配置与补丁生成"]
        CSM["ClashSettingManager"]
        RC["RawConfig (clash_config.dart)"]
        MH["MapHelper.removeNullOrEmpty()"]
        PatchFile["service_core_patch_final.json"]
    end

    subgraph RuntimeAPI["运行时控制面 (clash_http_api.dart)"]
        API["ClashHttpApi (127.0.0.1:controlPort)"]
        Models["ClashConfigs / ClashProxies / ClashConnections / ClashLog"]
    end

    Core["Mihomo Core (External Controller)"]

    CSM -- "持有 _setting" --> RC
    CSM -- "init() 绑定回调" --> API
    RC -- "toJson()" --> MH
    MH -- "剔除 null 与未启用 overwrite 字段" --> PatchFile
    API -- "HTTP GET/PUT/PATCH/DELETE + Bearer Secret" --> Core
    Core -- "JSON / NDJSON 流" --> Models
```

---

## 2. 核心源码文件映射表

| 模块 / 类 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| Controller 客户端与运行期模型 | [lib/app/clash/clash_http_api.dart](../../../lib/app/clash/clash_http_api.dart) | `ClashHttpApi`、`ClashConfigs`、`ClashTraffic`、`ClashConnections`、`ClashConnectionsTrack`、`ClashLog`、`ClashProxiesNode`、`ClashProxies` |
| 核心配置 Schema 与清理器 | [lib/app/clash/clash_config.dart](../../../lib/app/clash/clash_config.dart) | `RawConfig`、`RawDNS`、`RawTun`、`RawExtension` 等模型、协议/模式枚举、`MapHelper` |
| 生成代码（JSON 序列化） | [lib/app/clash/clash_config.g.dart](../../../lib/app/clash/clash_config.g.dart) | `json_serializable` 生成的 `fromJson` / `toJson` 实现 |
| 配置生命周期管理（协同调用方） | [lib/app/modules/clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart) | `ClashSettingManager` 持久化 `service_core_setting.json`、生成 `service_core_patch_final.json` 与绑定控制器端口/密钥 |

---

## 3. `ClashHttpApi` 接口与数据模型详解

### 3.1 动态凭证绑定与请求封装

[lib/app/clash/clash_http_api.dart](../../../lib/app/clash/clash_http_api.dart#L455-L470) 不直接依赖全局单例状态，而是通过两个静态函数指针解耦控制器地址与鉴权信息：

```dart
class ClashHttpApi {
  static String host = "http://127.0.0.1";
  static String wshost = "ws://127.0.0.1";
  static const int timeoutSeconds = 5;
  static int Function()? getControlPort;
  static String Function()? getSecret;
```

在 `ClashSettingManager.init()` 中完成绑定（`getControlPort` 从 `ExternalController` 解析端口，`getSecret` 读取 `_setting.Secret`）。所有请求均通过 `getHeaders(secret)` 注入 `Authorization: Bearer $secret`（非空时）与 `Content-Type: application/json; charset=UTF-8`，并统一返回 `ReturnResult<T>` 或 `ReturnResultError?`。

### 3.2 REST 与流式端点全景表

| 方法名 | HTTP 方法与路径 | 超时 | 关键行为与返回值 |
| :--- | :--- | :--- | :--- |
| `getConfigs()` | `GET /configs` | 5s | 解析为 `ClashConfigs`（含 `mixed-port`、`tun`、`mode`、`find-process-mode` 等） |
| `setConfigsMode(mode)` | `PATCH /configs` | 2s | Body `{"mode": mode}`，实时切换 `rule` / `global` / `direct` |
| `patchConfigs(patch)` | `PATCH /configs` | 3s | 动态修补任意核心运行参数 |
| `reloadConfigs({force, path})` | `PUT /configs?force=$force` | 5s | Body `{"path": path, "payload": ""}`，热重载核心配置文件 |
| `getProxies()` | `GET /proxies` + `GET /providers/proxies` | 5s | 合并内置节点与 Proxy Provider 节点，返回 `List<ClashProxiesNode>` |
| `setProxiesNode(group, node)` | `PUT /proxies/$encodeGroup` | 5s | Body `{"name": node}`，切换策略组当前选中节点 |
| `getDelay(node, {url, timeout})` | `GET /proxies/$encodeNode/delay` | `timeout + 2s` | `checkStatuscode: false`；提取 `delay > 0` 或错误 `message` |
| `getGroupDelay(group, {url, timeout})` | `GET /group/$encodeGroup/delay` | `timeout + 3s` | 批量测速策略组，将 `<= 0` 的超时/不可达项标准化为 `-1` |
| `getConnections()` | `GET /connections` | 5s | 解析为 `ClashConnections`（含 `uploadTotal`、`downloadTotal`、`memory` 与 `connections` 列表） |
| `closeConnection(id)` / `closeAllConnections()` | `DELETE /connections/$id` / `DELETE /connections` | 5s | 关闭单个或全部活跃连接 |
| `getRules()` | `GET /rules` | 5s | 提取 `rules` 数组为 `List<Map<String, dynamic>>` |
| `getLogsStream({level})` | `GET /logs?level=$level` | 连接超时 4s | `HttpClient` 长连接流，按行解码 JSON 并 `yield ClashLog` |
| `dnsQuery(domain, {queryType})` | `GET /dns/query?name=$domain&type=$queryType` | 5s | 从响应 `Answer` 数组中提取解析 IP 列表 |
| `getProvidersRules()` | `GET /providers/rules` | 5s | 返回 `providers` 映射表 |
| `updateRuleProvider(name)` / `updateProxyProvider(name)` | `PUT /providers/rules/$name` / `PUT /providers/proxies/$name` | 30s | 触发核心远程更新对应规则集或代理集 |
| `flushDnsCache()` | `POST /cache/dns/flush` + `POST /cache/fakeip/flush` | 3s | 清空常规 DNS 缓存与 Fake-IP 映射表 |

### 3.3 代理拓扑解析与选路算法（`ClashProxies`）

[lib/app/clash/clash_http_api.dart](../../../lib/app/clash/clash_http_api.dart#L348-L453) 与 `getNowProxy()` / `findPrimaryRuleGroup()` 实现了代理策略组的解析、排序与链式追踪：

1. **过滤与按 `GLOBAL` 排序（`fromJsonProxies`）**：
   - 过滤掉 `type.toLowerCase() == "dns"` 的内部 DNS 伪节点，并从所有策略组的 `all` 列表中剔除这些名字。
   - 若存在名为 `GLOBAL` 的策略组，按 `GLOBAL.all` 中的顺序将对应节点/策略组重排至列表头部。
2. **递归计算策略组延迟（`updateGroupDelay`）**：
   - 对策略组类型（`ClashProtocolType.isGroupType`：`selector`/`select`/`urltest`/`fallback`/`loadbalance`/`relay`），沿着 `node.now` 向下递归查找叶子节点的 `delay`；通过 `Set<String> visited` 防止策略组互相引用导致的死循环。
3. **主策略组识别与链路追踪（`findPrimaryRuleGroup` & `getNowChain`）**：
   - 当 `mode == "direct"` 时返回 `Direct` 节点；当 `mode == "global"` 时从 `GLOBAL` 出发追踪；当 `mode == "rule"` 时，优先从非 `GLOBAL` 策略组中按 `preferredNames`（`proxies`、`proxy`、`节点选择`、`代理`、`默认代理`、`手动选择` 等）匹配主策略组，再递归构造从底层出站节点到顶层策略组的完整链条。

### 3.4 混合日志格式解析（`ClashLog.fromLogLine`）

除 `/logs` 接口的 JSON 流外，`ClashLog.fromLogLine(String rawLine)` 还负责解析落盘日志 `service_core.log` 中的纯文本日志：
- 优先使用正则 `^time="([^"]+)"\s+level=(\w+)\s+msg=(.*)$` 提取时间戳（转为本地时间）、日志级别与去转义后的消息体。
- 对非标准格式或原始 stderr 输出（如 `fatal:`、`[error]`、`level=warning`、`[debug]`）执行启发式关键词归类，保证日志查看器稳定展示。

---

## 4. `clash_config.dart` 配置 Schema 与覆写清理机制

### 4.1 枚举与平台约束

[lib/app/clash/clash_config.dart](../../../lib/app/clash/clash_config.dart#L90-L353) 定义了 UI 与配置生成器共用的强类型枚举：
- `ClashConfigsMode`：`rule`、`global`、`direct`
- `ClashProtocolType`：`URLTest`、`Selector`、`LoadBalance`、`Fallback`、`Relay`、`Direct`、`Compatible`、`Pass`、`Reject`、`RejectDrop`（并提供 `isGroupType` 统一识别大小写/连字符变体）
- `ClashDnsEnhancedMode`：`fake-ip`、`redir-host`、`normal`
- `ClashTunStack`：`mixed`、`gvisor`、`system`、`mips` —— 注意在 Apple 平台（`Platform.isIOS || Platform.isMacOS`）下，`ClashTunStack.toList()` 与 `ClashSettingManager.getPatchContent()` 均强制收敛为仅支持 `gvisor`

### 4.2 `RawConfig` 与 Wmimo 专属扩展字段（`RawExtension`）

`RawConfig`（[lib/app/clash/clash_config.dart](../../../lib/app/clash/clash_config.dart#L1199-L1483)）完整映射了 Mihomo 配置顶层结构，同时通过 `extension` 字段（`RawExtension`）承载客户端专有元数据，供配置预处理与底层平台使用：

- `RawExtension.Ruleset`（`RawExtensionGeoRuleset`）：`geosite_url`、`geoip_url`、`asn_url`、`update-interval`、`enable-proxy`
- `RawExtension.Tun`（`RawExtensionTun`）：
  - `http_proxy`（`RawExtensionTunHttpProxy`）：TUN 内置 HTTP 代理开关与绕过/匹配域名
  - `per_app`（`RawExtensionTunPerApp`）：Android 分应用代理 `enable`、`white_list`、`package_ids`
  - Apple NetworkExtension 精细开关：`include_all_networks`、`exclude_local_networks`、`exclude_cellular_services`、`exclude_apns`、`exclude_device_communication`、`enforce_routes`、`auto_route_use_sub_ranges_by_default`
- `RawExtension.AppendRules`、`ProfileStoreSelectedPrefix`、`RuntimeProfileSavePath`、`PprofAddr`

### 4.3 `MapHelper.removeNullOrEmpty` 覆写剪枝逻辑

[lib/app/clash/clash_config.dart](../../../lib/app/clash/clash_config.dart#L11-L57) 是 Wmimo 区分“持久化的完整设置（`service_core_setting.json`）”与“生效给内核的补丁文件（`service_core_patch_final.json`）”的核心机制：

```dart
static Map<String, dynamic> removeNullOrEmpty(
  Map<String, dynamic> object,
  bool removeOverWriteField,
  bool removeNotOverWrite,
)
```

其剪枝规则如下：
1. 移除所有值为 `null` 的键。
2. 当遇到键 `"overwrite"` 时：
   - 若 `removeOverWriteField == true`，移除 `"overwrite"` 字段本身（最终发给内核的配置不需要该标记位）。
   - 若 `removeNotOverWrite == true` 且 `"overwrite" != true`，同样清除；若在子 `Map` 中 `value["overwrite"] == false && removeNotOverWrite`，则直接将该子 `Map` 置空 `{}` 并从父对象中连带删除。
3. 当遇到 `"overwrite-<key>"` 前缀键（如 `overwrite-rules`、`overwrite-proxy-groups`、`overwrite-hosts`、`overwrite-nameserver-policy`）时：
   - 始终移除 `"overwrite-<key>"` 本身；且若其值 `!= true`，连同对应的 `<key>`（如 `rules`）一并移除。
4. 递归清理所有嵌套 `Map<String, dynamic>`，若子 `Map` 清理后为空则删除该键。

**双模式调用差异**（见 `ClashSettingManager`）：
- `ClashSettingManager.save()` 调用 `removeNullOrEmpty(map, false, false)`：保留 `overwrite` 标记，持久化到 `service_core_setting.json`。
- `ClashSettingManager.getPatchContent()` / `getPatchFinalContent()` 调用 `removeNullOrEmpty(map, true, true)`：剥离所有标记位与未开启覆写的模块，生成纯净的 `service_core_patch_final.json`。

---

## 5. 跨平台注意点与常见坑点

1. **未绑定端口时的空指针保护**：`ClashHttpApi.getControlPort` 若尚未被 `ClashSettingManager.init()` 绑定，或 `ExternalController` 格式非法返回 `0`，会构造出 `"http://127.0.0.1:0/..."` 的无效 URL。`flushDnsCache()` 已显式检查 `port == null || port == 0`，其他调用方需确保在 `ClashSettingManager.init()` 与核心就绪后调用。
2. **代码生成同步要求**：修改 [lib/app/clash/clash_config.dart](../../../lib/app/clash/clash_config.dart) 中任何 `@JsonSerializable` 类的字段或 `@JsonKey` 后，必须重新生成 [lib/app/clash/clash_config.g.dart](../../../lib/app/clash/clash_config.g.dart)，否则新增字段不会被序列化。
3. **已知字段命名拼写（`RawFallbackFilter`）**：[lib/app/clash/clash_config.dart#L678](../../../lib/app/clash/clash_config.dart#L678) 中 `RawFallbackFilter.GeoSite` 的注解为 `@JsonKey(name: 'domageositein')`（历史拼写），修改或映射 Clash `dns.fallback-filter.geosite` 时需注意该键名。
4. **日志流长连接的生命周期**：`ClashHttpApi.getLogsStream()` 内部新建独立 `HttpClient`，必须在订阅方（如 `LogsScreen`）取消流订阅时触发 `finally { client.close(force: true); }`，避免泄漏本地 socket 句柄。

---

## 6. 调试与验证命令

```bash
# 静态分析 Clash API 与配置模型
flutter analyze lib/app/clash/clash_http_api.dart lib/app/clash/clash_config.dart lib/app/modules/clash_setting_manager.dart

# 若修改了 @JsonSerializable 模型，重新生成 clash_config.g.dart
dart run build_runner build --delete-conflicting-outputs

# 运行配置解析吞吐基准测试与代理组/TUN 栈测试
flutter test test/benchmark_profile_scale_test.dart test/proxy_group_test.dart test/tun_stack_mips_test.dart

# 使用 curl 手动验证 Mihomo Controller API（替换 <port> 与 <secret>）
curl -s -H "Authorization: Bearer <secret>" http://127.0.0.1:<port>/version
curl -s -H "Authorization: Bearer <secret>" http://127.0.0.1:<port>/configs
```
