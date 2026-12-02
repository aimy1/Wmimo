# ProfileManager 与订阅解析引擎深度解析

## 1. 模块定位与职责边界

`ProfileManager` 是 Wmimo 的订阅与本地配置文件中枢，负责配置元数据持久化（`profiles.json`）、远程订阅下载与解密、多格式订阅（Base64 / 裸节点 URI / Clash YAML）向标准 Clash YAML 的归一化转换、定期轮询更新，以及启动核心前的配置预检（`prepare`）。

其与其他引擎模块的职责边界如下：

- **上下游关系**：`Biz.init` 启动时初始化 `ProfileManager`；`VPNService._prepareConfig` 在启动或重载 Mihomo 内核前调用 `ProfileManager.prepare(profile)` 确保文件就绪、代理组完整且链式代理节点已注入。
- **解析与转换拆分**：纯字符串/协议转换逻辑下沉至无状态工具类 `SubscriptionConverter`；大文件块提取、节点计数、缺少 `proxy-groups` 时的后台自动补全与内存缓存由 `ProxyNodeLoader` 借助 `Isolate.run` 完成，避免阻塞 UI 主线程。
- **加解密拆分**：订阅正文 AES-128-CBC 解密由 `ProfileDecryptUtils` 独立承担，密码字段在 `profiles.json` 中通过 `Crypto.encrypt` / `Crypto.decrypt` 混淆存储。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 订阅配置管理器 | [profile_manager.dart](../../../lib/app/modules/profile_manager.dart) | `ProfileSetting` / `ProfileConfig` 模型、增删改查、远程拉取、智能命名、定时轮询 |
| 订阅格式转换器 | [subscription_converter.dart](../../../lib/app/utils/subscription_converter.dart) | Base64 安全解码、`isClashYaml` 快速判定、8 种节点 URI 解析与标准 Clash YAML 合成 |
| 节点加载与 Isolate 引擎 | [proxy_node_loader.dart](../../../lib/app/utils/proxy_node_loader.dart) | `Isolate.run` 后台解析/计数、`ensureProfileHasProxyGroups`、文件 stat 缓存与原子写 |
| 订阅解密工具 | [profile_decrypt_utils.dart](../../../lib/app/utils/profile_decrypt_utils.dart) | 基于 `MD5(password)` 与首 16 字节 IV 的 AES-128-CBC/PKCS7 订阅解密 |
| 路径常量定义 | [path_utils.dart](../../../lib/app/utils/path_utils.dart) | 定义 `profiles.json` 与 `profiles/` 目录路径 |
| 相关单测 | [proxy_group_test.dart](../../../test/proxy_group_test.dart) | 覆盖 `ProfileManager.extractSmartRemark` 与代理组合成逻辑测试 |

---

## 3. 架构设计与全链路数据流

从用户输入订阅链接或原始节点内容，到生成 Mihomo 可直接消费的 `.yaml` 配置文件，整个流水线分为下载/解密、格式归一、代理组合成、链式代理注入与事件广播五个阶段：

```mermaid
sequenceDiagram
    autonumber
    participant UI as "UI / Scheme 入口"
    participant PM as "ProfileManager"
    participant DL as "DownloadUtils"
    participant DEC as "ProfileDecryptUtils"
    participant SC as "SubscriptionConverter"
    participant PNL as "ProxyNodeLoader (Isolate.run)"
    participant CPM as "ChainProxyManager"

    UI->>PM: "addRemote(url) / addContent(raw)"
    alt "远程订阅 (addRemote)"
        PM->>DL: "按 VPNService.getPortsByPrefer(true) 遍历端口下载"
        DL-->>PM: "返回文件 + HttpHeaders"
        opt "失败且支持 unbanSubscription"
            PM->>PM: "downloadByProviderProxy 回源拉取"
        end
        PM->>DEC: "检查 subscription-encryption 响应头并 AES-128-CBC 解密"
        PM->>PM: "解析 profile-update-interval / profile-title 与流量头"
    end
    PM->>PNL: "ensureProfileHasProxyGroups(filePath)"
    PNL->>SC: "convertToClashYaml (若非标准 Clash YAML)"
    SC-->>PNL: "合成 proxies + 区域 url-test 组 + 节点选择"
    PNL->>PNL: "在 Isolate.run 中原子写入 .yaml (并备份 .orig)"
    PM->>PM: "validFileContentFormat 校验格式并追加 #url: 注释"
    opt "prepare() / update() 阶段"
        PM->>CPM: "applyToProfile 注入 dialer-proxy 链式节点"
    end
    PM->>PM: "save() 持久化 profiles.json 并广播 onEventAdd / onEventUpdate"
```

---

## 4. 关键数据结构与核心实现解析

### 4.1 元数据模型：`ProfileSetting` 与 `ProfileConfig`

[profile_manager.dart](../../../lib/app/modules/profile_manager.dart#L67-L351) 定义了配置元数据与全局索引结构：

```dart
class ProfileSetting {
  String id = "";          // 配置文件名，如 "${url.hashCode}.yaml" 或 "${rawContent.hashCode.abs()}.yaml"
  String remark = "";      // 展示备注（上限 kRemarkMaxLength = 32）
  String patch = "";       // 绑定的 ProfilePatch ID（空串表示跟随全局当前补丁）
  Duration? updateInterval;             // 用户设置的更新周期
  Duration? updateIntervalByProfile;    // 服务端响应头 profile-update-interval 建议周期（最小 3600s）
  bool updateIntervalPreferByProfile = false;
  DateTime? update;        // 上次更新成功时间
  DateTime? updateFailed;  // 上次更新失败时间（用于节流重试）
  String url;              // 订阅地址；为空时判定为 Local 配置
  String userAgent;        // 独立 UA（为空时回退至 SettingConfig.userAgent()）
  bool xhwid = false;      // 是否携带硬件指纹请求头
  String decryptPassword = ""; // 内存明文，持久化时经 Crypto.encrypt 加密
  num upload = 0, download = 0, total = 0; // subscription-userinfo 流量统计
  String expire = "";
  String boardProviderId = "";
  bool overwriteProxyGroups = false;
  bool overwriteRules = false;
  Map<String, ProfileSettingProxyGroup> proxyGroups = {};
  Map<String, String> rules = {};
  Map<String, String> rulesForProxyGroups = {};
  bool appendApplePushRules = false;
}
```

**关键设计细节**：
1. **磁盘与索引自愈**：`_loadInternal` 在读取 `profiles.json` 后会扫描 `profiles/` 下的 `.yaml` / `.yml` 文件，读取末行 `#url:` 注释（`urlComment = "#url:"`）。若存在孤儿本地文件会自动纳入列表；若某条 `Local` 记录对应的物理文件已丢失则自动剔除（远程配置保留以便后续按需下载）。
2. **并发加载保护**：`ProfileManager.load()` 通过静态 `_loadingFuture` 合并并发调用，避免初始化竞争；`save()` 通过 `_saving` 标志防止并发写乱序。
3. **已知代码边界**：`duplicateProfile`（[profile_manager.dart](../../../lib/app/modules/profile_manager.dart#L1395-L1424)）目前存在静态占位实现（`newId = '.yaml'` 与 `cloned.remark = ' (Copy)'`），如启用复制功能需补全时间戳/哈希 ID 生成与原名拼接。

### 4.2 订阅智能命名：`extractSmartRemark`

[profile_manager.dart](../../../lib/app/modules/profile_manager.dart#L588-L711) 按 4 级优先级提取默认备注，并截断至 `kRemarkMaxLength`（32 字符）：

1. **Scheme URL 解析**：识别 `clash://`、`clashmeta://`、`wmimo://`、`sing-box://`，优先读取 query 中的 `name` / `title` / `remark`；若无则解包 `url` 参数进入下一步。
2. **HTTP/HTTPS URL 解析**：依次检查 Fragment（`#...`）、Query 参数（`name` / `title` / `remark` / `tag` / `profile` / `config`），最后提取域名并自动剥离常见子域前缀（`sub`、`subscribe`、`api`、`client`、`app`、`node`、`link`、`vip`）。
3. **节点 URI 解析**：按行调用 `SubscriptionConverter.parseNodeUri(trimmed)` 提取首个有效节点的 `name`。
4. **日期兜底**：生成 `Sub-MMDD` 格式字符串。

对于 `addRemote`，还会额外检查服务端响应头 `profile-title`（支持 `base64:` 前缀 UTF-8 解码与 URI 解码）以及 `HttpUtils.httpGetTitle`。

### 4.3 订阅格式转换与协议解析：`SubscriptionConverter`

[subscription_converter.dart](../../../lib/app/utils/subscription_converter.dart) 实现了零外部依赖的纯 Dart 订阅归一转换：

1. **快路径判定 `isClashYaml`**：先排除 HTML 错误页（`<!DOCTYPE` / `<html`），通过字符串与正则 `RegExp(r'^(?:proxies|proxy-providers)\s*:', multiLine: true)` 在不构建完整 YAML DOM 树的前提下秒级放行标准 Clash 配置；仅当正则未命中时才回退到 `loadYaml`。
2. **多格式识别链 `convertToClashYaml`**：
   - 若已是标准 Clash YAML，原样返回；
   - 否则尝试按行解析裸节点 URI（`parseAllNodes`，并对重名节点自动追加 ` ($count)` 后缀）；
   - 若直接解析为空，调用 `safeBase64Decode`（兼容 URL-Safe `-`/`_` 替换与自动补齐 `=` padding，先 UTF-8 后 Latin1 解码），再二次尝试 Clash YAML 判定或逐行 URI 解析。
3. **支持的节点协议**：`vmess://`（JSON Base64，含 `ws`/`httpupgrade`/`grpc`/`h2`/`http`）、`vless://`（含 `reality-opts` 与 `client-fingerprint`）、`ss://`（兼容 SIP002 与 Legacy Base64）、`trojan://`、`hysteria2://` / `hy2://`、`hysteria://`、`tuic://`、`snell://`。
4. **合成标准配置结构**：自动提取香港、日本、新加坡、台湾、美国、韩国 6 个区域 `url-test` 组（在 `ProxyNodeLoader._synthesizeProfileProxyGroupsSync` 中进一步扩展至 14 个地区及 `rules:` 引用的自定义目标组），并构建 `节点选择`（`select`）、`自动选择`（`url-test`）、`故障转移`（`fallback`）与 `GLOBAL`，配合 `GEOIP,LAN,DIRECT,no-resolve`、`GEOIP,CN,DIRECT` 与 `MATCH,节点选择`。

### 4.4 Isolate 异步解析与零拷贝分块扫描：`ProxyNodeLoader`

大型订阅文件常包含数千行 `rules:` 与数百个节点，若在主 Isolate 直接调用 `loadYaml` 全量构建 AST 会引发明显掉帧。[proxy_node_loader.dart](../../../lib/app/utils/proxy_node_loader.dart) 采用三层优化：

- **文件指纹内存缓存**：`_nodesCache` 与 `_nodeCountCache` 以 `(modified, size)` 作为校验键，文件未变更时直接命中内存结果；并通过 `_loadingFutures` 合并对同一 `profileId` 的并发加载请求。
- **块级扫描 `extractBlock`**：逐行扫描顶层键（无缩进且匹配 `^[a-zA-Z0-9_-]+\s*:`），仅截取 `proxies:` 或 `proxy-groups:` 子串送入 `loadYaml`，彻底跳过海量 `rules:` / `rule-providers:` 段。
- **后台 Isolate 执行**：
  - `loadNodesFromProfile`：通过 `Isolate.run(() => parseProfileContent(content))` 在工作 Isolate 完成解析，同时过滤 `DIRECT`、`REJECT`、`REJECT-DROP`、`PASS`、`COMPATIBLE` 等内置虚拟适配器后按需补全占位节点。
  - `countNodesInProfile`：通过 `Isolate.run(() => _fastCountFileNodes(filePath))` 统计 `proxies:` 块中 `- ` / `-{` 行数，供订阅列表卡片快速展示节点数而不重写磁盘。
  - `ensureProfileHasProxyGroups`：在重写缺少 `proxy-groups` 的订阅前，先将原始文本备份至 `$filePath.orig`，再在 `Isolate.run` 中执行 `_synthesizeProfileProxyGroupsSync`，最后经 `_atomicWrite` 原子替换。

### 4.5 定时自动更新与节流状态机

`ProfileManager` 在三个时机触发 `updateByTicker()`（由 `_tickerUpdating` 互斥）：
- 应用初始化 30 秒后；
- VPN 状态变为 `FlutterVpnServiceState.connected` 延迟 3 秒后；
- 应用从后台切回前台（`AppLifecycleStateNofity.onStateResumed`）延迟 3 秒后；
- PC 端额外挂载 30 分钟周期 `Timer.periodic`。

周期计算逻辑：当 `updateIntervalPreferByProfile == true` 时优先采纳 `updateIntervalByProfile`，否则使用 `updateInterval`；只有当距上次成功更新（`update`）与上次失败重试（`updateFailed`）的间隔均大于等于该周期时才会发起网络请求。

---

## 5. 跨平台注意点、常见坑点与调试验证

### 跨平台与并发注意点
- **Windows 原子写重命名限制**：在 [proxy_node_loader.dart](../../../lib/app/utils/proxy_node_loader.dart#L372-L401) 的 `_atomicWrite` 中，Windows 不允许 `tempFile.rename(targetFile.path)` 直接覆盖已存在目标，因此必须先将原文件重命名为 `.old_<timestamp>`，再重命名临时文件并删除旧备份，异常时回退直接覆盖写。
- **远端更新文件替换重试**：`ProfileManager.update` 在校验通过 `.tmp` 文件后，执行最多 3 次（每次间隔 1 秒）的 `rename` 重试，避免 Windows 下内核或杀毒软件短暂占用文件句柄导致更新失败。
- **加密订阅与错误页拦截**：若机场返回登录 HTML 页或未提供解密密码却返回 `subscription-encryption: true`，`validFileContentFormat` 与 `decryptProfile` 会拦截并清理临时文件，防止污染现有可用配置。
- **代理组丢失导致的内核启动失败**：部分机场仅下发裸节点列表，调用 `VPNService._prepareConfig` 前务必经过 `ProfileManager.prepare` -> `ProxyNodeLoader.ensureProfileHasProxyGroups`，否则 Mihomo 规则或面板无可选策略组。

### 调试与验证命令
```bash
# 运行订阅智能命名与代理组单元测试
flutter test test/proxy_group_test.dart

# 运行大规模订阅解析性能基准测试
flutter test test/benchmark_profile_scale_test.dart

# 运行订阅搜索与界面集成测试
flutter test test/profiles_search_test.dart
```
