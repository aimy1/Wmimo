# 第 4 步 — 实现 YAML 订阅解析（Isolate）、配置覆写与分流/链式代理引擎

> 本文是 Wmimo「从零搭建教程」系列的第 4 篇，深入剖析 Wmimo 如何处理从数个到 5,000+ 节点的机场订阅：包括多格式转换与加密解密、基于 `Isolate.run` 与区块裁剪的高吞吐 YAML 解析、YAML/JS 双模式配置覆写、自定义分流规则引擎以及基于 Mihomo `dialer-proxy` 的多跳链式代理注入器。

## 1. 模块定位与边界

订阅与配置引擎位于 UI 展示与底层核心运行文件之间，负责把“外部来源不可控的原始订阅文本”加工成“结构完整、支持用户自定义分流与多跳中转、且不阻塞主线程 UI 帧率”的标准 Clash/Mihomo 配置：

- **订阅生命周期管理（`ProfileManager`）**：[lib/app/modules/profile_manager.dart](../../lib/app/modules/profile_manager.dart) 负责本地/远程/剪贴板导入、流量信息（`subscription-userinfo`）解析、加密订阅解密、智能命名以及定时自动更新（PC 端每 30 分钟 Ticker 检查）。
- **高性能节点加载器（`ProxyNodeLoader`）**：[lib/app/utils/proxy_node_loader.dart](../../lib/app/utils/proxy_node_loader.dart) 使用文件 `stat` 缓存 + `Isolate.run` + 顶层块切片（`extractBlock`）实现零卡顿节点解析与策略组自动补全。
- **配置覆写引擎（`ProfilePatchManager`）**：[lib/app/modules/profile_patch_manager.dart](../../lib/app/modules/profile_patch_manager.dart) 支持内置覆写模式、YAML Patch 与 `flutter_js` JavaScript 脚本动态改写配置。
- **分流模板引擎（`DiversionTemplateManager`）**：[lib/app/modules/diversion_template_manager.dart](../../lib/app/modules/diversion_template_manager.dart) 管理可复用的 `RuleProvider`（`.mrs`）、`RuleTemplate` 与 `ProxyGroupTemplate`，供 `ClashSettingManager.saveCorePatchFinal()` 编译为最终分流规则。
- **链式代理引擎（`ChainProxyManager`）**：[lib/app/modules/chain_proxy_manager.dart](../../lib/app/modules/chain_proxy_manager.dart) 校验多跳拓扑并向订阅 YAML 幂等注入带 `dialer-proxy` 的级联代理节点。

---

## 2. 核心源码文件映射表

| 模块 / 文件 | 职责定位 | 源码路径 |
| :--- | :--- | :--- |
| 订阅管理器 | 管理 `ProfileSetting`、远程拉取、`subscription-userinfo` 解析、解密与定时更新 | [lib/app/modules/profile_manager.dart](../../lib/app/modules/profile_manager.dart) |
| Isolate YAML 解析与缓存 | 实现 `Isolate.run` 解析、`extractBlock` 块提取、文件 `stat` 缓存与空组合成 | [lib/app/utils/proxy_node_loader.dart](../../lib/app/utils/proxy_node_loader.dart) |
| 订阅格式转换器 | 将 Base64 / 节点 URI（`vmess://`、`vless://`、`ss://`、`trojan://`、`hy2://` 等）转为 Clash YAML | [lib/app/utils/subscription_converter.dart](../../lib/app/utils/subscription_converter.dart) |
| 配置覆写（Patch）引擎 | 支持内置模式与外部 YAML / JS（`flutter_js` `main(config)`）脚本覆写 | [lib/app/modules/profile_patch_manager.dart](../../lib/app/modules/profile_patch_manager.dart) |
| 分流模板管理器 | 维护 `RuleProvider`、`RuleTemplate`、`ProxyGroupTemplate` 数据结构与持久化 | [lib/app/modules/diversion_template_manager.dart](../../lib/app/modules/diversion_template_manager.dart) |
| 链式代理引擎 | 验证多跳链并在 `proxies:` 与 `proxy-groups:` 中幂等注入 `dialer-proxy` 节点 | [lib/app/modules/chain_proxy_manager.dart](../../lib/app/modules/chain_proxy_manager.dart) |
| 订阅解析性能基准测试 | 验证大规模节点在 Isolate 下的解析吞吐耗时 | [test/benchmark_profile_scale_test.dart](../../test/benchmark_profile_scale_test.dart) |

---

## 3. 从零搭建配置处理流水线

当用户导入一条远程订阅、配置好分流与链式代理并启动连接时，配置数据依次经过如下加工管线：

```mermaid
flowchart LR
    A["远程 URL / Base64 / URI / 本地 YAML"] --> B["ProfileManager.addRemote / validFileContentFormat"]
    B -- "可选解密" --> C["ProfileDecryptUtils 解密 & SubscriptionConverter 标准化为 Clash YAML"]
    C --> D["ProxyNodeLoader.ensureProfileHasProxyGroups (Isolate.run)"]
    D -- "缺少 proxy-groups 时" --> E["保留 .orig 备份并按地区生成策略组"]
    D --> F["ChainProxyManager.applyToProfile (幂等注入 dialer-proxy)"]
    F --> G{"ProfilePatchManager 选择的 Patch 类型"}
    G -- "JS 脚本" --> H["flutter_js 执行 main(config) -> service_core_patch.yaml"]
    G -- "YAML / 内置覆写" --> I["ClashSettingManager.saveCorePatchFinal() 合并 DiversionTemplate -> service_core_patch_final.json"]
    H --> I
    I --> J["FlutterVpnService._resolveConfigFile() 合成 runtime_active_config.yaml"]
```

---

## 4. 关键实现细节解析

### 第 1 步：订阅下载、智能命名与流量元数据解析（`ProfileManager`）

1. **多链路回退下载**：`ProfileManager.addRemote()` 与 `update()` 会先调用 `VPNService.getPortsByPrefer(true)`，优先尝试通过本地已启动的代理端口下载订阅，失败后再直连；若配置了支持 `unbanSubscription` 的面板提供商（`BoardProviderManager`），则继续尝试 `downloadByProviderProxy` 代理中转拉取。
2. **原子替换与 URL 尾注**：更新订阅时先写入 `<id>.tmp`，先后完成 `decryptProfile`（校验响应头 `subscription-encryption: true`）和 `validFileContentFormat` 校验后，再重试最多 3 次重命名为正式文件，并在文件末尾追加 `#url:<原始订阅地址>` 以便扫描重建索引。
3. **响应头提取**：`ProfileSetting.updateSubscriptionTraffic(headers)` 解析 `subscription-userinfo: upload=...; download=...; total=...; expire=...`；若用户未填备注，`extractSmartRemark()` 按 **Scheme 参数 → URL `#fragment` → Query 参数 → 域名去前缀 → 单节点名 → 日期兜底** 的优先级自动命名。

### 第 2 步：不卡顿的 Isolate YAML 解析与“块切片”优化（`ProxyNodeLoader`）

直接对一个包含上万行 `rules:` 的订阅文件在 UI 线程调用 `loadYaml(content)` 会造成严重掉帧。`ProxyNodeLoader`（[lib/app/utils/proxy_node_loader.dart](../../lib/app/utils/proxy_node_loader.dart)）通过四项优化解决了这个问题：

1. **文件元数据（`stat`）缓存**：`_nodesCache` 与 `_nodeCountCache` 以 `(modified, size)` 作为精确指纹，文件未变动时直接 O(1) 返回内存结果；同时用 `_loadingFutures` 合并对同一 `profileId` 的并发读取请求。
2. **`extractBlock` 顶层切片跳过规则区**：解析节点与策略组时，并不解析整棵 YAML AST，而是按行扫描顶层键（无前导空格/Tab），只截取 `proxies:` 与 `proxy-groups:` 两段文本再交给 `loadYaml`，彻底跳过动辄数万行的 `rules:`。
3. **`Isolate.run` 后台解析**：
   ```dart
   final nodes = await Isolate.run(() => parseProfileContent(content));
   final count = await Isolate.run(() => _fastCountFileNodes(filePath));
   ```
   根据项目基准测试记录（见 `dev-docs/BENCHMARKS.md`），5,000 节点规模下的 Isolate 解析耗时约为 `~163 ms` 且完全不阻塞主线程 UI 渲染。
4. **轻量节点计数（`_fastCountFileNodes`）与自动补组**：列表页统计节点数时不构造 YAML DOM，仅在 `proxies:` 块内统计 `- ` / `-{` 行数；对于仅含纯节点的裸订阅，在 `Isolate.run` 中执行 `_synthesizeProfileProxyGroupsSync`，备份原始文件为 `.orig`，并按香港/日本/新加坡/台湾/美国/韩国等 14 个区域关键词自动生成 `url-test` 与 `节点选择` / `自动选择` / `故障转移` / `GLOBAL` 策略组。

### 第 3 步：配置覆写引擎（YAML 与 JS 脚本）

[lib/app/modules/profile_patch_manager.dart](../../lib/app/modules/profile_patch_manager.dart) 将覆写分为三类：

- **内置覆写（`kProfilePatchBuildinOverwrite` / `kProfilePatchBuildinNoOverwrite`）**：决定是否由 `ClashSettingManager` 接管 DNS、Sniffer、GeoX 等全局配置（`overwriteFinal` 标志）。
- **外部 YAML Patch**：直接传入补丁文件给核心配置链路。
- **JavaScript 覆写（`ProfilePatchFileType.js`）**：`getProfilePatchScriptPath(corePath, id)` 演示了如何安全地在 Dart 中嵌入 JS 运行时改写 YAML：
  ```dart
  final result = EmojiUtils.unemojify(fileCoreContent); // 先转义 Emoji 防止 yaml 包解析崩溃
  var doc = loadYaml(result.item1);
  var fileCoreContentArg = json.encode(doc);
  if (result.item2) {
    fileCoreContentArg = EmojiUtils.emojify(fileCoreContentArg);
  }
  final res = await flutterJs.evaluateAsync('''
    $fileScriptContent
    main($fileCoreContentArg)
  ''');
  ```
  执行完用户脚本的 `main(config)` 后，将返回的 `Map` 或 `String` 通过 `YamlWriter(allowUnquotedStrings: true)` 序列化到 `PathUtils.serviceCorePatchPath()`（`service_core_patch.yaml`）。

### 第 4 步：自定义分流模板编译（`DiversionTemplateManager`）

[lib/app/modules/diversion_template_manager.dart](../../lib/app/modules/diversion_template_manager.dart) 维护三张全局模板表（持久化至 `diversion_template.json`）：
- `RuleProvider`：定义远程规则集（`type: "http"`、`format: "mrs"`、`behavior: "domain" | "ipcidr"`、`interval`）。
- `RuleTemplate`：定义一组不带目标策略组的规则前缀（支持 `RULE-SET`、`GEOSITE`、`GEOIP`、`IP-ASN`、`DOMAIN*`、`IP-CIDR*`、`PROCESS-NAME*`、`AND`/`OR`/`NOT`、`MATCH`），通过 `getProviders()` 自动收集其引用的 `RULE-SET` 名称。
- `ProxyGroupTemplate`：定义策略组模板（`select`、`url-test`、`load-balance`、`fallback`、`relay`）。

当每个 `ProfileSetting` 开启 `overwriteRules`（以及可选的 `overwriteProxyGroups`）后，`ClashSettingManager.getPatchContent()` 会将用户为各个 `RuleTemplate` 绑定的出站目标（`target`）拼接上去——若规则末尾带 `,NO-RESOLVE`，则自动插在 `,NO-RESOLVE` 之前（变为 `<rule>,<target>,NO-RESOLVE`），并自动收集所有被引用到的 `RuleProvider` 写入 `service_core_patch_final.json`。

### 第 5 步：多跳链式代理引擎（`ChainProxyManager`）

[lib/app/modules/chain_proxy_manager.dart](../../lib/app/modules/chain_proxy_manager.dart) 允许用户把多个普通节点串联成任意多跳链路（`hops: [entry, ...transits, exit]`，长度 `>= 2`），其核心设计如下：

1. **拓扑合法性校验（`validateItem`）**：
   - 检查名称非空、至少 2 跳、无重复跳点、所有跳点真实存在。
   - **关键约束（`groupInNonEntryHop`）**：只允许第 1 跳（`i == 0`，入口落地节点）引用策略组名称；第 2 跳及之后的每一跳必须是具体的代理节点（因为 Mihomo 的 `dialer-proxy` 依赖具体节点或受限策略，将中转/出口克隆为实体代理时需要基础节点的服务器参数）。
2. **基于 `dialer-proxy` 的级联生成（`applyToProfileContent`）**：
   - 假设链为 `[A, B, C]`，最终链名为 `🔗 链式代理`：
     - 克隆 `B` 的节点配置 Map，注入 `dialer-proxy: A`，命名为内部中间节点 `⛓️ 🔗 链式代理 · Hop 2`。
     - 克隆 `C` 的节点配置 Map，注入 `dialer-proxy: "⛓️ 🔗 链式代理 · Hop 2"`，命名为最终节点 `🔗 链式代理`。
   - 这种倒序接力让 Mihomo 自动完成 `本机 -> A -> B -> C -> 目标站点` 的多层隧道封装。
3. **注释标记实现完全幂等注入**：
   - 在 `proxies:` 段落内使用 `# BEGIN WMIMO CHAIN PROXIES` 与 `# END WMIMO CHAIN PROXIES` 包裹生成的单行 JSON-in-YAML 节点。
   - 在 `proxy-groups:` 中所有 `select`/`selector` 策略组（排除 `DIRECT`/`REJECT`）末尾追加该链式节点名，并附带行尾标记 `# WMIMO_CHAIN_PROXY_ITEM`（若策略组原本是单行 flow list `proxies: [A, B]`，会自动展开为 block list 再插入）。
   - 每次重新应用或关闭链式代理时，先调用 `removeInjectedBlock()` 清除旧标记块与标记行，保证订阅源文件无论编辑多少次都不会污染原始节点。
4. **原子写入与一键激活**：通过临时文件 + `rename`（Windows 上先将旧文件重命名为 `.old_*` 再替换）确保写入原子性；在开启核心的情况下，`applyToCurrentAndReload()` 会自动触发 `VPNService.reload(smooth: true)`，并可通过 `activateChainInPrimaryGroup` 立即切到该链式节点。

---

## 5. 跨平台注意点与调试验证命令

### 跨平台注意点

1. **YAML 中的 Emoji 解析兼容性**：Dart 的 `yaml` 包在处理含 4 字节 Emoji（如国旗 🇭🇰🇺🇸）的节点名或注释时，某些锚点/流式语法下可能抛出编码异常，因此在 `ProfilePatchManager` 执行 JS 覆写前会先经过 `EmojiUtils.unemojify` 转义、`json.encode` 后再 `emojify` 还原。
2. **Windows 文件原子替换限制**：Windows 不允许 `File.rename` 直接覆盖已存在且可能被占用的目标文件，因此 `ProxyNodeLoader._atomicWrite` 与 `ChainProxyManager._atomicWrite` 均针对 `Platform.isWindows` 实现了“先将目标文件重命名为 `.old_<ts>`，再把 `.tmp_<ts>` 改名为目标文件，最后删除 `.old`”的三步替换与直接覆写兜底。
3. **F-Droid 开源风味中的 JS 覆写**：在 F-Droid 纯源码构建中，`flutter_js` 会被 `third_party/flutter_js_fdroid_stub` 替代，以符合无预编译二进制的审核要求（详见 [dev-docs/FDROID_SUBMISSION.md](../FDROID_SUBMISSION.md)）。

### 调试与验证命令

```bash
# 1. 运行订阅解析规模性能基准测试（验证 5,000 节点 Isolate 解析耗时）
flutter test test/benchmark_profile_scale_test.dart

# 2. 运行链式代理校验与 YAML 幂等注入测试
flutter test test/chain_proxy_test.dart test/chain_proxy_manager_test.dart

# 3. 运行订阅搜索测试
flutter test test/profiles_search_test.dart

# 4. 静态分析相关模块
flutter analyze lib/app/modules/ lib/app/utils/proxy_node_loader.dart lib/app/utils/subscription_converter.dart
```

<!-- tutorial-nav -->

---

← 上一篇：[03 · 打通 VPN / TUN 与系统代理](03-vpn-tun-tunnel.md) · [教程目录](README.md) · 下一篇：[05 · 主题体系、双端壳层与引导流](05-ui-shell-and-navigation.md) →
