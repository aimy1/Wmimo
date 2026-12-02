# ClashSettingManager 与 DNS / Fake-IP / Sniffer / TUN / GEO 离线库深度解析

## 1. 模块定位与职责边界

`ClashSettingManager` 是 Wmimo 控制 Mihomo（Clash Meta）核心运行时行为的配置中心，持久化文件为 `service_core_setting.json`，并在每次启动或重载核心前输出最终生效的覆写文件 `service_core_patch_final.json`。

它与相关模块的边界如下：
- **与 `SettingManager` 的区别**：`SettingManager` 负责 Flutter 应用自身偏好（主题、语言、热键、WebDAV 凭据、开机自启等），存储在 `setting.json`；`ClashSettingManager` 专职管理代理内核协议栈参数（入站端口、运行模式、DNS、Fake-IP、TUN、Sniffer、TLS、NTP、GEO 数据库 URL 与分应用代理）。
- **与 `GeoAssetManager` 的协作**：`ClashSettingManager.initGeo()` 负责将安装包 `assets/datas/` 下的离线基础库（`geosite.zip`、`geoip.zip`、非 iOS 平台含 `ASN.mmdb`）释放到用户数据根目录（7 天内不重复覆盖），并异步触发 `GeoAssetManager.ensureCoreGeoFiles()` 补齐运行时所需的 `.dat` 与 `country.mmdb`。
- **与 `DnsHelper` 的协作**：`ClashSettingManager.defaultDNS()` 定义了内核启动的基线 DNS 与 Fake-IP 策略；`DnsHelper` 为 UI（`DnsSettingsScreen`）提供“国内极速 / 安全防污染 / 广告拦截”一键方案与实时诊断能力。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 内核配置管理器 | [clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart) | `RawConfig` 持久化、默认 DNS/TUN/Sniffer/GEO 配置生成、`saveCorePatchFinal` 输出 |
| 内核数据结构模型 | [clash_config.dart](../../../lib/app/clash/clash_config.dart) | `RawConfig`、`RawDNS`、`RawTun`、`RawSniffer`、`RawGeoXUrl`、`RawExtension` JSON 映射 |
| GEO 离线资源管理器 | [geo_asset_manager.dart](../../../lib/app/utils/geo_asset_manager.dart) | `geosite.dat` / `geoip.dat` / `country.mmdb` / `ASN.mmdb` 多 CDN 下载、校验与状态查询 |
| DNS 预设与诊断助手 | [dns_helper.dart](../../../lib/app/utils/dns_helper.dart) | DoH/DoT/DoQ 预设列表、`applyScheme` 快速场景切换与 Fake-IP 过滤器默认集 |
| 设置 UI 入口 | [group_helper.dart](../../../lib/screens/group_helper.dart#L1574-L2223) | TUN、Sniffer、Hosts、NTP、TLS、GEO RuleSet 等设置分组页面 |
| DNS 与 GEO 管理界面 | [dns_settings_screen.dart](../../../lib/screens/dns_settings_screen.dart) / [geo_assets_screen.dart](../../../lib/screens/geo_assets_screen.dart) | DNS 方案编辑、GEO 数据库手动更新与源切换界面 |
| 相关测试 | [tun_stack_mips_test.dart](../../../test/tun_stack_mips_test.dart) / [phase2_features_test.dart](../../../test/phase2_features_test.dart) / [platform_features_test.dart](../../../test/platform_features_test.dart) | TUN 默认栈、DNS 方案应用及 GEO URL / Fake-IP 范围测试 |

---

## 3. 配置加载、平台修正与补丁输出流程

`ClashSettingManager` 在初始化与启动内核前，会经过配置反序列化、旧 URL 迁移、平台强制约束修正（`_initFixed` / `getPatchContent`）以及覆写/不覆写分支裁剪：

```mermaid
flowchart TD
    A["ClashSettingManager.init()"] --> B["注入 ClashHttpApi 控制端口与 Secret 回调"]
    B --> C["load(): 读取 service_core_setting.json"]
    C --> D{"是否存在旧版无效 GEO URL?"}
    D -->|"是 (_normalizeGeoFileUrl)"| E["重置为 jsDelivr meta-rules-dat@release 并 save()"]
    D -->|"否"| F["_initFixed() 注入平台固定约束"]
    E --> F
    F --> G["initGeo(): 解压/写入 assets/datas/ (7天节流)"]
    G --> H["unawaited(GeoAssetManager.ensureCoreGeoFiles())"]

    I["VPNService._prepareConfig()"] --> J["saveCorePatchFinal(profileId, overwrite, ...)"]
    J --> K["getPatchContent(): 修正 IPv6/TUN/FakeIP/PerApp"]
    K --> L{"overwrite == true?"}
    L -->|"是 (Overwrite 模式)"| M["导出完整 _setting 并注入 RuleProviders/Rules/ProxyGroups"]
    L -->|"否 (NoOverwrite 模式)"| N["defaultConfigNoOverwrite(): 清空 DNS/NTP/Sniffer/TLS"]
    M --> O["MapHelper.removeNullOrEmpty(map, true, true) 后写入 service_core_patch_final.json"]
    N --> O
```

---

## 4. 核心子系统实现解析

### 4.1 DNS 与 Fake-IP 机制（`defaultDNS` 与 `DnsHelper`）

[clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart#L97-L225) 中的 `defaultDNS()` 构建了开箱即用的双栈抗污染配置：

- **Fake-IP 参数**：
  - `EnhancedMode`: `ClashDnsEnhancedMode.fakeIp.name`（`"fake-ip"`）
  - `FakeIPRange`: 常量 `fakeIpRange = "198.18.0.1/16"`（注意：`getPatchContent` 会在运行时检测并自动修复历史遗留的 `"172.19.0.1/16"`，避免与 TUN 虚拟网卡网段 `172.19.0.1/30` 冲突）
  - `FakeIPFilterMode`: `ClashFakeIPFilterMode.blacklist.name`
  - `FakeIPFilter`: 内置 46 条常见局域网、NTP 时间服务器（`time.*.com`、`*.pool.ntp.org`）、STUN 穿透（`+.stun.*.*`）、Apple Push（`+.push.apple.com`）、主机连接检测（`*.msftncsi.com`）与国内视频 CDN（`*.mcdn.bilivideo.cn`）跳过规则，确保其解析真实 IP。
- **多层级 Upstream 分流**：
  - `DefaultNameserver`：纯 IP DNS（`223.5.5.5`、`119.29.29.29`、`8.8.8.8`、`1.1.1.1`、`system`），用于引导解析 DoH/DoT/DoQ 域名；
  - `NameServer`：混合 UDP、DoT（`tls://`）、DoH3（`https://dns.alidns.com/dns-query#h3=true`、`https://mozilla.cloudflare-dns.com/dns-query#DNS&h3=true`）与 DoQ（`quic://dns.adguard.com:784`）；
  - `ProxyServerNameserver`：专门用于解析代理服务器域名；
  - `DirectNameServer`：专门用于解析 `DIRECT` 直连流量域名；
  - `PreferH3: true`、`CacheAlgorithm: "arc"`、`UseHosts: true`、`UseSystemHosts: true`、`RespectRules: false`。

在 `getPatchContent` 中，`DNS.IPv6` 会强制与全局 `_setting.IPv6` 保持同步；当使用“不覆写模式”（`defaultConfigNoOverwrite()`）时，`DNS` 字段会被置为 `null`，交由订阅原配置自行接管。

### 4.2 TUN 虚拟网卡与平台约束（`defaultTun` & `_initFixed`）

[clash_setting_manager.dart](../../../lib/app/modules/clash_setting_manager.dart#L26-L95) 定义了 TUN 关键默认值与多平台差异：

- **默认地址与核心参数**：
  - `Inet4Address`: `["172.19.0.1/30"]`（`iNet4Address`）
  - `Inet6Address`: `["fdfe:dcbe:9876::1/126"]`（`iNet6Address`，仅当 `_setting.IPv6 == true` 时保留，否则在 `getPatchContent` 置为 `null`）
  - `DNSHijack`: `["0.0.0.0:53"]`（`dnsHijack`）
  - `Stack`: `ClashTunStack.gvisor.name`（`"gvisor"`），`MTU`: `1280`，`DisableICMPForwarding`: `true`
  - `Enable`: `!Platform.isWindows`（非 Windows 默认开启 TUN，Windows 默认采用系统代理，用户可手动开启）
- **平台强制覆盖（`_initFixed` & `getPatchContent`）**：
  - `Tun.Device`: 统一为 `AppUtils.getName()`（`"Wmimo"`）；
  - `Tun.AutoRedirect`: 仅 `Platform.isLinux` 为 `true`；
  - `Tun.AutoRoute`: `!Platform.isAndroid`（Android 由 `VpnService` 接管路由）；
  - `Tun.AutoDetectInterface`: 仅 `Platform.isWindows || Platform.isLinux` 为 `true`；
  - `Tun.Stack`: 在 `Platform.isIOS || Platform.isMacOS` 上强制锁定为 `ClashTunStack.gvisor.name`；
  - `FindProcessMode`: iOS 强制 `off`，其余平台默认 `always`。
- **扩展参数（`RawExtensionTun`）**：
  - Android/iOS 的 HTTP 代理附加与绕过域名列表（Android 默认附加 `zhihu.com`、`jd.com`、`xfyun.cn` 等直连域名）；
  - Android 分应用代理（`perApp`）：`getPatchContent` 根据 `perApp.WhiteList` 将 `perApp.PackageIds` 分别映射到 `Tun.IncludePackage` 或 `Tun.ExcludePackage`，并在 `_load` 时自动剔除应用自身包名 `AppUtils.getId()` 防止回环。

### 4.3 Sniffer 协议嗅探与辅助模块（NTP / TLS）

[clash_config.dart](../../../lib/app/clash/clash_config.dart#L1098-L1196) 定义了完整的 `RawSniffer` 结构，包含 `OverWrite`、`Enable`、`OverrideDest`（`override-destination`）、`Sniffing`、`ForceDomain`、`SkipDomain`、`SkipSrcAddress`、`SkipDstAddress`、`Ports`、`ForceDnsMapping`、`ParsePureIp` 与细粒度 `Sniff` Map。
在 `ClashSettingManager.defaultSniffer()` 中，默认关闭（`OverWrite: false, Enable: false`），以免在无必要时对所有连接强制嗅探；用户可在 `showClashSettingsSniffer` 中开启覆写与 `override-destination`。`defaultNTP()` 与 `defaultTLS()` 同样默认 `OverWrite: false`。

### 4.4 GEO 离线库预置与在线更新（`initGeo` & `GeoAssetManager`）

Wmimo 采用“内置压缩兜底 + 后台静默补全 + 多 CDN 手动更新”的双层策略：

1. **应用内置预置（`ClashSettingManager.initGeo`）**：
   - 遍历 `["geosite.zip", "geoip.zip"]`（非 iOS 平台额外包含 `"ASN.mmdb"`）；
   - 若目标文件已存在且修改时间距今小于 **7 天**，跳过覆盖；否则从 Flutter Asset `assets/datas/$fileName` 写入 `PathUtils.profileDir()`；
   - 随后通过 `unawaited(GeoAssetManager.ensureCoreGeoFiles())` 后台检查运行期必需的 `geoip.dat`、`geosite.dat`、`country.mmdb` 是否缺失或为空文件，若缺失则自动触发 `downloadAsset(fileName, sourceId: "jsdelivr")`。
2. **多源 CDN 容灾下载（`GeoAssetManager`）**：
   - `managedFiles`: `["geosite.dat", "geoip.dat", "country.mmdb", "ASN.mmdb"]`。
   - 支持 3 套源（`cdnSources`）：`jsdelivr`（`testingcf.jsdelivr.net`，并自动追加 `fastly.jsdelivr.net` 作为同源备选）、`fastgit`（`ghfast.top` 反代）、`github`（MetaCubeX 官方 Release）。
   - **代理优先级探测**：`downloadAsset` 先探测 VPN 是否已启动及 `ClashSettingManager.getMixedPort()`，构造 `[if (vpnStarted && mixedPort > 0) mixedPort, null]` 优先走本地混合代理端口，失败则回退直连（`DIRECT`）；下载到 `.tmp` 后校验载荷必须大于 `1024` 字节再原子替换目标文件，防止 CDN 返回错误短文本覆盖本地库。
   - **历史 URL 自动迁移**：`_normalizeGeoFileUrl` 会将旧版以 `/geo/geoip`、`/geo/geosite`、`/geo/asn`、`/meta/asn` 结尾的失效路径自动重置为 `kDefaultGeoIpUrl` / `kDefaultGeoSiteUrl` / `kDefaultAsnUrl`。

---

## 5. 跨平台注意点、常见坑点与调试验证

### 跨平台与常见坑点
1. **Fake-IP 与 TUN 网段冲突**：历史版本曾出现 `FakeIPRange` 被误设为 `172.19.0.1/16` 与 TUN `172.19.0.1/30` 重叠的问题，`getPatchContent` 已在每次生成补丁前强制将其纠正为 `198.18.0.1/16`。
2. **iOS 内存与权限限制**：iOS NetworkExtension 内存限制极严，因此 `initGeo` 在 `Platform.isIOS` 下故意跳过了体积较大的 `ASN.mmdb`（同时在 F-Droid 构建中也支持 `--strip-asn`），并将 `FindProcessMode` 强制置为 `off`、TUN `Stack` 锁定为 `gvisor`。
3. **Android 分应用防环回**：在 `_load` 阶段必须移除 `AppUtils.getId()`，否则一旦用户在白名单/黑名单操作失误，核心自身流量会再次被 TUN 捕获造成环回死锁。
4. **控制端口与密钥自动派生**：若 `ExternalController` 端口配置异常或 `Secret` 为空，`_initFixed()` 会通过 `Did.getDid().substring(8, 24)` 生成稳定密钥并注册到 `ClashHttpApi`。

### 调试与验证命令
```bash
# 验证 TUN 默认栈与平台参数约束
flutter test test/tun_stack_mips_test.dart

# 验证 DnsHelper 预设方案与 ClashSettingManager 状态联动
flutter test test/phase2_features_test.dart

# 验证 GeoXUrl 默认地址与 FakeIPRange 校验
flutter test test/platform_features_test.dart
```
