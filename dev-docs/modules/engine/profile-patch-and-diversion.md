# ProfilePatch 与分流模板引擎深度解析

## 1. 模块定位与职责边界

在 Wmimo 中，用户订阅本身通常自带规则与代理组，但高级用户或特定场景需要对订阅进行“无侵入覆写”或“全量模板接管”。这一能力由 `ProfilePatchManager` 与 `DiversionTemplateManager` 协同提供：

- **`ProfilePatchManager`**：管理配置覆写补丁（内置覆写模式、内置不覆写模式、远端/本地 `.yaml` 补丁、以及基于 QuickJS 的 `.js` 脚本覆写），并负责在启动内核前执行 JS 脚本预处理、管理 Apple Push 兜底规则与远端补丁的定时拉取。
- **`DiversionTemplateManager`**：管理用户可复用的**分流模板三件套**——`RuleProvider`（远程 `.mrs` 规则集）、`RuleTemplate`（规则编排模板）与 `ProxyGroupTemplate`（策略组结构模板），持久化于 `diversion_template.json`。
- **与 `ClashSettingManager` 的边界**：`DiversionTemplateManager` 只存储“模板定义”，不直接生成内核配置；当用户在单个 `ProfileSetting` 中开启 `overwriteRules` / `overwriteProxyGroups` 时，由 `ClashSettingManager.getPatchContent` 读取 `DiversionTemplateManager` 中的模板并与订阅的绑定关系（`rules` / `rulesForProxyGroups` / `proxyGroups`）拼装后输出至 `service_core_patch_final.json`。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 覆写补丁管理器 | [profile_patch_manager.dart](../../../lib/app/modules/profile_patch_manager.dart) | 补丁元数据管理（`profile_patchs.json`）、YAML/JS 补丁下载、QuickJS 脚本执行、`appendRulesApplePush` |
| 分流模板管理器 | [diversion_template_manager.dart](../../../lib/app/modules/diversion_template_manager.dart) | `RuleProvider` / `RuleTemplate` / `ProxyGroupTemplate` 数据模型与 CRUD（`diversion_template.json`） |
| 补丁汇总与内核参数输出 | [clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart#L358-L529) | `getPatchContent` / `saveCorePatchFinal` 汇总分流模板并生成 `service_core_patch_final.json` |
| 内核启动调度 | [vpn_service.dart](../../../lib/app/local_services/vpn_service.dart#L224-L285) | 根据 `profile.patch` 与 `patch.type` 决定传递 `core_path_patch` 或先执行 JS 脚本 |
| F-Droid JS 桩实现 | [flutter_js.dart](../../../third_party/flutter_js_fdroid_stub/lib/flutter_js.dart) | F-Droid 纯源码风味下替代 `flutter_js`，调用 JS 补丁时抛出明确的 `UnsupportedError` |

---

## 3. 覆写决策流与运行时执行链路

`VPNService._prepareConfig` 在准备 Mihomo 启动参数时，会根据当前配置绑定的 `profile.patch` 以及 `ProfilePatchSetting.type` 走不同的覆写路径：

```mermaid
flowchart TD
    A["ProfileSetting.patch"] --> B["ProfilePatchManager.getProfilePatch(profile.patch)"]
    B --> C{"判断补丁 ID 与 appendPatchBuildin"}
    C -->|"空 / overwrite / append=overwrite"| D["overwriteFinal = true"]
    C -->|"no_overwrite / 自定义补丁且无 append=overwrite"| E["overwriteFinal = false"]

    D --> F["ClashSettingManager.saveCorePatchFinal(...)"]
    E --> F
    F --> G{"profile.overwriteRules?"}
    G -->|"是"| H["读取 DiversionTemplateManager 模板并注入 RuleProviders / Rules / ProxyGroups"]
    G -->|"否"| I["仅保留基础核心覆写或无覆写结构"]

    H --> J["写入 service_core_patch_final.json"]
    I --> J

    B --> K{"判断 patch.type"}
    K -->|"ProfilePatchFileType.yaml"| L["core_path 为原始订阅路径; core_path_patch 为补丁 YAML 路径"]
    K -->|"ProfilePatchFileType.js"| M["getProfilePatchScriptPath(corePath, id)"]
    M --> N["EmojiUtils.unemojify -> loadYaml -> jsonEncode -> emojify"]
    N --> O["flutterJs.evaluateAsync: 执行 main(configObj)"]
    O --> P["YamlWriter 写回 service_core_patch.yaml 作为 config.core_path"]
```

---

## 4. 关键类与核心实现细节

### 4.1 `ProfilePatchManager`：内置模式与 YAML/JS 双轨补丁

[profile_patch_manager.dart](../../../lib/app/modules/profile_patch_manager.dart#L26-L188) 定义了两种内置常量与补丁文件类型：

- `kProfilePatchBuildinOverwrite`（`"profile_patch_buildin_overwrite"`）：内置覆写模式（默认），将 `ClashSettingManager` 的 DNS、TUN、分流模板覆写项完整生效。
- `kProfilePatchBuildinNoOverwrite`（`"profile_patch_buildin_no_overwrite"`）：内置不覆写模式，仅保留 `defaultConfigNoOverwrite()` 中的端口、模式、TUN 与扩展参数，DNS/NTP/Sniffer/TLS 置空以完全尊重原订阅。
- `ProfilePatchSetting.appendPatchBuildin`：允许自定义 YAML/JS 补丁额外声明是否叠加上层内置覆写（合法值仅限空串、`kProfilePatchBuildinNoOverwrite` 或 `kProfilePatchBuildinOverwrite`）。

#### JavaScript 脚本补丁执行机制（`getProfilePatchScriptPath`）

在 [profile_patch_manager.dart](../../../lib/app/modules/profile_patch_manager.dart#L844-L930) 中，JS 补丁的入口约定为 `function main(config) { ... return config; }`（兼容 Clash Verge / Mihomo Party 常见脚本签名）。其执行管道非常关键：

1. **Emoji 转义保护**：部分 YAML 解析器对含 Emoji 的键或节点名容易出现位置偏移或异常，因此先通过 `EmojiUtils.unemojify(fileCoreContent)` 将文本转为纯 ASCII 短码，再调用 `loadYaml` 解析，最后经 `json.encode(doc)` 与 `EmojiUtils.emojify` 还原 Emoji。
2. **跨引擎序列化**：调用 `getJavascriptRuntime().evaluateAsync('$fileScriptContent\nmain($fileCoreContentArg)')`。
3. **返回值适配**：
   - `String`：直接作为新 YAML 文本；
   - `Map`：使用 `YamlWriter(allowUnquotedStrings: true).write(...)` 序列化；
   - `ffi.Pointer`（桌面端 QuickJS FFI 指针）：通过 `flutterJs.convertValue<Map<String, dynamic>>(res)` 转换后再写回 YAML；
   - 最终产出写入 `PathUtils.serviceCorePatchPath()`（即 `service_core_patch.yaml`）并作为新的 `config.core_path`。

#### iOS Apple Push 兜底规则

[profile_patch_manager.dart](../../../lib/app/modules/profile_patch_manager.dart#L217-L232) 提供 `appendRulesApplePush()`，返回 12 条针对 `push.apple.com`、`akadns.net`、`apple.com.edgekey.net` 及苹果 `17.x.x.x` / IPv6 `2620:149:a44::/48` 等 APNs 网段的 `{PROXY}` 占位规则，仅在 `Platform.isIOS && profile.appendApplePushRules` 时注入 `Extension.AppendRules`。

### 4.2 `DiversionTemplateManager`：三层分流模板模型

[diversion_template_manager.dart](../../../lib/app/modules/diversion_template_manager.dart) 维护了三个互相关联的配置实体（存储在 `diversion_template.json`）：

```dart
class RuleProvider {
  String name; // 规则集名称，被 RuleTemplate 中的 RULE-SET,<name> 引用
  String type; // 目前仅 ["http"]
  RuleProviderHttp? http; // format 目前固定 ["mrs"]，behavior 支持 ["domain", "ipcidr"]，默认 interval 12h（最小 10 分钟）
}

class RuleTemplate {
  String name;
  List<String> rules; // 不含目标策略的规则前缀，例如 "RULE-SET,geosite-cn" 或 "DOMAIN-SUFFIX,google.com,NO-RESOLVE"
}

class ProxyGroupTemplate {
  String name;
  String icon;
  String type; // 支持 ["select", "url-test", "load-balance", "fallback", "relay"]
  List<String> proxies; // 模板默认占位或节点列表，实际覆写时会与 ProfileSetting.proxyGroups[name] 结合
}
```

#### 规则拼接与 `NO-RESOLVE` 位置修正

注意 `RuleTemplate` 保存的是**未绑定出站目标**的规则。当用户在 `ProfileSetting` 中为模板指定目标策略（`overwriteRule[template.name] = target`）时，`ClashSettingManager.getPatchContent`（[clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart#L427-L439)）会严格把 `target` 插在 `NO-RESOLVE` 之前：

```dart
if (rule.endsWith(",NO-RESOLVE")) {
  ruleWithTarget =
      "${rule.substring(0, rule.length - ",NO-RESOLVE".length)},$target,NO-RESOLVE";
} else {
  ruleWithTarget = "$rule,$target";
}
```

同时会自动扫描 `template.getProviders()`，仅将当前激活规则模板实际引用的 `RULE-SET` 对应的 `RuleProvider` 写入 `RuleProviders` 字典，避免下载未使用的 `.mrs` 规则集。

#### `RuleProviderHttp` 的本地缓存路径规则

`RuleProviderHttp.toJson()` 会自动根据 `url` 的 basename 生成 Mihomo 本地缓存路径 `./rules/<basename>`（若 URI 无 path 则回退 `./rules/${url.hashCode}`），并将序列化后的配置通过 `toJsonNoName()` 写入 `rule-providers` Map 中。

---

## 5. 跨平台注意点、常见坑点与调试验证

### 跨平台与兼容性坑点
1. **F-Droid 构建禁用 JS 补丁**：在 F-Droid 纯源码编译变体中，`pubspec.yaml` 会将 `flutter_js` 覆写为 [third_party/flutter_js_fdroid_stub](../../../third_party/flutter_js_fdroid_stub/lib/flutter_js.dart)（剔除含预编译 QuickJS `.so` 的 JitPack 依赖）。当在 F-Droid 版本中选择 `.js` 补丁时，`evaluateAsync` 会直接抛出 `UnsupportedError`；应引导用户使用纯 YAML 补丁或内置分流模板。
2. **JS 脚本返还结构与 QuickJS FFI 差异**：桌面平台（Windows/Linux/macOS）上 `flutter_js` 的 `res.rawResult` 可能是 `ffi.Pointer` 而非 Dart `Map`，[profile_patch_manager.dart](../../../lib/app/modules/profile_patch_manager.dart#L914-L916) 已专门通过 `convertValue<Map<String, dynamic>>` 兜底；编写自定义 JS 补丁时若在 `main(config)` 末尾返回 `JSON.stringify` 字符串或纯对象均可兼容，但切忌返回数组或 `undefined`。
3. **空 ProxyGroupTemplate 校验阻断**：当 `profile.overwriteProxyGroups == true` 时，`ClashSettingManager.getPatchContent` 要求 `DiversionTemplateManager.getProxyGroupTemplates()` 中的**每一个**策略组模板在 `profile.proxyGroups` 中都存在且成员非空，否则直接返回 `ReturnResultError` 并中止内核启动。
4. **移除补丁联动**：删除某个补丁后 UI 层需注意 `ProfileManager.removePatch(id)` 清理绑定引用；而在 `ProfilePatchManager.remove(id)` 中若删除了当前选中的全局补丁，会自动回退到 `kProfilePatchBuildinOverwrite` 或列表首项。

### 调试与验证要点
- **检查最终生效的补丁产物**：启动 VPN 后可在应用数据目录（`PathUtils.profileDir()`）下直接检查：
  - `service_core_patch_final.json`：验证 `OverWriteRules`、`RuleProviders`、`Rules`、`ProxyGroups` 是否按预期合并；
  - `service_core_patch.yaml`：若使用 JS 补丁，检查 QuickJS 变换后的完整 YAML 输出是否语法正确。
- **运行相关测试**：
```bash
# 验证架构模块与规则模板序列化相关逻辑
flutter test test/architectural_refactoring_test.dart test/proxy_group_test.dart
```
