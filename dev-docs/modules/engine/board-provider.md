# 机场面板对接模块（Board Provider / Session / Notice）深度实现指南

## 1. 模块定位与职责边界

机场面板对接模块负责打通代理客户端与机场面板服务（`v2board` / `xboard` / `sspanel`）之间的服务发现、认证会话、订阅下发与公告推送全链路，是连接用户登录入口与 `ProfileManager` 订阅引擎的桥梁。

整体由三层管理器与一个独立服务包协同构成：

- **服务商元数据层（`BoardProviderManager`）**：管理 `BoardProviderConfig` 列表与 `providers.json` 持久化，支持通过机场识别码（`BoardProviderPrivate.getBycodeUrlAndBody`）或面板 URL 自动探测面板类型（`getProviderTypeById` / `getProviderByUri`），并将 `overwrite`、`xhwid`、`unbanSubscription`、`highlightPin` 等策略下发给订阅与 UI 层。
- **会话与持久化层（`BoardSessionPersistentManager`）**：实现 `third_party/board_service` 定义的 `BoardSessionPersistent` 接口，维护多账号 `BoardSession` 实例及其底层 `V2BoardClient` / `XboardClient` / `SSPanelUimClient`，将 `authData` 加密后持久化到 `board_sessions.json`，并随 VPN 启停动态切换代理端口与 Bot 防护 Cookie/Header。
- **公告拉取与提醒层（`BoardProviderNoticeManager`）**：按当前活跃配置关联的 `boardProviderId` 定时拉取服务端定向公告（`provider_notice.json`），经 `NoticeUtils.parseNotice` 按平台/渠道/地区/版本过滤后入库，驱动首页与面板菜单未读红点刷新。
- **协议客户端与加解密底座（`third_party/board_service`）**：提供面板客户端抽象接口、统一响应/用户模型与 `Crypto` 本地会话混淆工具。

> [!NOTE]
> **开源仓实现边界说明**：当前开源仓库中的 `lib/app/private/board_provider_private.dart`（`BoardProviderPrivate`）以及 `third_party/board_service/lib/*/*_client.dart` 为 clean-room 接口桩实现（分别返回空 URL/Body 的 `Tuple3("", "", "")` 与默认 `200 OK` 响应），用于保证开源构建可编译运行；完整私有接口地址与真实面板协议请求逻辑在私有构建配置中替换注入。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 服务商配置管理器 | [board_provider_manager.dart](../../../lib/app/modules/board_provider_manager.dart) | `BoardProviderType`、`BoardProviderConfig` 模型、面板探测、识别码拉取与 `providers.json` 持久化 |
| 会话持久化管理器 | [board_session_persistent_manager.dart](../../../lib/app/modules/board_session_persistent_manager.dart) | `BoardSession` 管理、`BoardSessionPersistent` 实现、VPN 代理注入与 `board_sessions.json` 读写 |
| 公告拉取管理器 | [board_provider_notice_manager.dart](../../../lib/app/modules/board_provider_notice_manager.dart) | `BoardProviderNoticeLoadAndCheck` 定时轮询、30 天/过期清理、`provider_notice.json` 读写与事件通知 |
| 私有接口桩定义 | [board_provider_private.dart](../../../lib/app/private/board_provider_private.dart) | 提供 `getBycodeUrlAndBody`、`getNotifyIntegrationUrlAndBody`、`getNoticePushUrlAndBody` 签名 |
| 公告过滤解析工具 | [notice_utils.dart](../../../lib/app/utils/notice_utils.dart) | `RawNoticeItem` 与 `NoticeUtils.parseNotice`（OS、渠道、地区、版本正则、过期时间校验） |
| 面板服务包接口与加密 | [board_session_persistent.dart](../../../third_party/board_service/lib/board_session_persistent.dart) | 定义 `BoardSessionPersistent` 抽象持久化契约 |
| 会话凭证加密工具 | [crypto.dart](../../../third_party/board_service/lib/crypto.dart) | `Crypto.encrypt` / `Crypto.decrypt`（`WMIMO_ENC_V1:` 密钥派生流加密及明文向后兼容） |
| V2Board 客户端与模型 | [v2board_client.dart](../../../third_party/board_service/lib/v2board/v2board_client.dart) | `V2boardClient`（`typedef V2BoardClient`）、`V2boardUserInfo`、`V2boardUserNotice` 及模型导出 |
| Xboard 客户端与模型 | [xboard_client.dart](../../../third_party/board_service/lib/xboard/xboard_client.dart) | `XboardClient`、`LoginRequest`、`BoardResponse`、`SubscribeData`、`XBoardUserInfo` 等 |
| SSPanel-UIM 客户端 | [sspanel_uim_client.dart](../../../third_party/board_service/lib/sspanel_uim/sspanel_uim_client.dart) | `SspanelUimClient`（`typedef SSPanelUimClient`）、`SSPanelResponse`、`getUserProfileUrlAndToken` |
| 登录入口：服务商选择 | [login_step_provider_screen.dart](../../../lib/screens/login_step_provider_screen.dart) | 解析识别码或 `https://` 域名、校验 `panelLogin` 与类型支持、分流 WebView 或原生登录 |
| 登录入口：账号密码 | [login_step_account_screen.dart](../../../lib/screens/login_step_account_screen.dart) | 邮箱与密码长度校验，调度三类面板登录器并上报集成通知 |
| 面板登录适配器 | [v2board_login.dart](../../../lib/screens/v2board/v2board_login.dart) | `V2boardLogin.login` / `getSubscribe` / `logout` 与 `ProfileManager.addRemote` 对接（同构：`xboard_login.dart`、`sspanel_login.dart`） |
| WebView JS 桥接助手 | [webview_isp_helper.dart](../../../lib/screens/webview_isp_helper.dart) | 注册 `ispInstallConfig` 与 `ispInfo` JS Handler 供 `bind.js` 调用 |
| 面板快捷菜单与公告弹窗 | [group_helper.dart](../../../lib/screens/group_helper.dart#L2231-L2360) | `showVpnProvider` 与 `onTapNotice` 展示面板主页、客服、公告列表及已读回写 |
| 启动与路径集成 | [main.dart](../../../lib/main.dart#L76-L77) | 启动阶段依次执行 `BoardSessionPersistentManager.init()` 与 `BoardProviderManager.init()` |
| 业务生命周期集成 | [biz.dart](../../../lib/app/modules/biz.dart#L47-L51) | `Biz.init` 启动 `BoardProviderNoticeManager.init()`，`Biz.uninit` 释放监听 |
| 路径常量定义 | [path_utils.dart](../../../lib/app/utils/path_utils.dart#L359-L403) | 定义 `provider_notice.json`、`providers.json`、`board_sessions.json` 存储路径 |

---

## 3. 架构设计与登录全链路数据流

### 3.1 模块分层与持久化关系

```mermaid
flowchart TD
    subgraph UI["UI 与登录层"]
        LSP["LoginStepProviderScreen"]
        LSA["LoginStepAccountScreen"]
        WVI["InAppWebViewScreen + WebviewISPHelper"]
        VXS["V2boardLogin / XboardLogin / SSPanelLogin"]
    end

    subgraph Engine["面板引擎管理层 (lib/app/modules)"]
        BPM["BoardProviderManager (providers.json)"]
        BSP["BoardSessionPersistentManager (board_sessions.json)"]
        BPN["BoardProviderNoticeManager (provider_notice.json)"]
        PM["ProfileManager (profiles.json)"]
    end

    subgraph Service["协议与工具层"]
        BS["third_party/board_service (V2BoardClient / XboardClient / SSPanelUimClient + Crypto)"]
        BPP["BoardProviderPrivate + NoticeUtils"]
    end

    LSP -->|"识别码 / URL 探测"| BPM
    LSP -->|"provider.web == true"| WVI
    LSP -->|"provider.web == false"| LSA
    LSA --> VXS
    VXS -->|"getOrCreate"| BSP
    BSP -->|"封装并持久化凭证"| BS
    VXS -->|"addRemote(boardProviderId)"| PM
    WVI -->|"ispInstallConfig"| PM
    BPM -->|"updateProviders / getAllNames"| BSP
    BPM -->|"HTTP 配置与集成上报"| BPP
    BPN -->|"读取当前 profile.boardProviderId"| PM
    BPN -->|"查询 provider 与拉取公告"| BPM
    BPN -->|"getNoticePushUrlAndBody + parseNotice"| BPP
```

### 3.2 服务商识别与双模登录时序

```mermaid
sequenceDiagram
    autonumber
    participant User as "用户 / LoginStepProviderScreen"
    participant BPM as "BoardProviderManager"
    participant LSA as "LoginStepAccountScreen / *Login"
    participant BSP as "BoardSessionPersistentManager"
    participant Client as "V2Board / Xboard / SSPanel Client"
    participant PM as "ProfileManager"

    User->>BPM: "输入识别码或 https:// 域名"
    alt "以 https:// 开头"
        BPM->>BPM: "getProviderByUri(uri) -> getProviderTypeById(uri)"
        Note over BPM: "先请求 /auth/login 识别 SSPanel-UIM，再请求 /#/login 区分 Xboard/V2Board，分配 000_i ID"
    else "输入机场识别码"
        BPM->>BPM: "getProvider(name) 检查 1h 缓存或请求 BoardProviderPrivate"
    end
    BPM-->>User: "返回 BoardProviderConfig"
    User->>User: "校验 provider.panelLogin == true"

    alt "provider.web == true (非 Linux)"
        User->>User: "打开 InAppWebViewScreen 注入 bindJs 与 WebviewISPHelper"
        User->>PM: "JS 调用 ispInstallConfig -> addRemote(urlOrContent, boardProviderId)"
    else "provider.web == false (原生面板登录)"
        User->>LSA: "进入 LoginStepAccountScreen"
        LSA->>BSP: "getOrCreate(provider, email)"
        BSP-->>LSA: "返回已绑定代理与 UA 的 BoardSession"
        LSA->>Client: "login() -> getSubscribe() / getUserProfileUrlAndToken()"
        Client-->>LSA: "返回订阅 URL (并通过 persistent 回调保存 authData)"
        LSA->>PM: "addRemote(subscribeUrl, boardProviderId: provider.id)"
        LSA->>BPM: "notifyProviderIntegration(id, domain, type)"
    end
```

---

## 4. 关键数据结构与核心实现解析

### 4.1 服务商配置与探测：`BoardProviderManager`

[board_provider_manager.dart](../../../lib/app/modules/board_provider_manager.dart#L40-L219) 中的 `BoardProviderConfig` 承载了机场面板的全量能力配置与下发开关：

1. **基础与网络字段**：
   - `type`（`BoardProviderType`：`v2board` / `xboard` / `sspanel`）、`id`（`fromJson` 兼容 `id` 与 `pid`）、`name` 与 `names`（`fromJson` 兼容 `names` 与 `nicknames`，并确保 `name` 始终被纳入 `names` 列表）。
   - `domain` / `domains`、`userAgent`、`urltestUrl`、`version`（用于 `V2BoardClient.setVersion`）、`botCookie`（如 Cloudflare `cf_clearance` 键名）。
   - `overwrite` / `overwriteDns` / `outboundDns`（`fromJson` 兼容逗号分隔字符串与 `List<String>`）与 `xhwid`（控制订阅请求是否携带硬件指纹头）。
2. **登录与门户链接字段**：
   - `web`（`bool`，决定走 WebView 注入登录还是原生账号密码登录）、`loginUrl`、`bindJs`（为空时在 `LoginStepProviderScreen._loginByWeb` 回退到 `https://tools.wmimo.buzz/assets/bind.js?v=<timestamp>`）、`registerUrl`、`forgotPasswordUrl`、`homeUrl`、`clientServiceUrl`、`faqUrl`（JSON 键名为 `faq`）、`subscriptionChannelUrl`、`planUrl`、`appIconUrl`。
3. **权益/特性开关（Benefits）**：
   - `panelLogin`（总开关，为 `false` 时在 [login_step_provider_screen.dart](../../../lib/screens/login_step_provider_screen.dart#L265-L275) 拦截并提示未激活）、`highlightPin`（[profile_manager.dart](../../../lib/app/modules/profile_manager.dart#L1008-L1018) 中决定是否将该订阅置顶插入 index 0）、`unbanSubscription`（控制订阅拉取失败时是否调用 `downloadByProviderProxy` 回源兜底）、`logoBranding`、`renewalReminder`、`hideRecommendMenu`、`hideNodeDetails`、`partialPanelRenewal`、`customSpell`、`notificationPush`。

**两条服务商获取路径**：
- **识别码路径 `getProvider(String name)`**：[board_provider_manager.dart](../../../lib/app/modules/board_provider_manager.dart#L390-L519) 先检索本地 `_providers` 中 `names.contains(name)` 且 `lastUpdated` 在 1 小时内的缓存；超时或未命中则向 `BoardProviderPrivate.getBycodeUrlAndBody` 的主备两个 URL（`item1` 失败且 `item2.isNotEmpty` 时重试 `item2`）发起 `POST` 请求。若网络异常但本地已有同 `name` 缓存则降级返回旧配置；若服务端明确返回非 `200`（如 `410` 表示不支持）或业务 `error.code != 0`，会从本地 `_providers` 中移除该记录并落盘。
- **直连域名路径 `getProviderByUri(Uri uri)`**：[board_provider_manager.dart](../../../lib/app/modules/board_provider_manager.dart#L254-L388) 先通过 `getProviderTypeById(uri)` 探测面板类型（结果缓存于 `_providerTypeCache[uri.host]`）：
  1. 请求 `https://${uri.host}/auth/login`，若状态码 `200` 且响应体包含 `"SSPanel-UIM"` 则判定为 `sspanel`；若 `error == null` 但非 `SSPanel-UIM` 直接返回 `unsupportedProvider` 错误。
  2. 否则请求 `https://${uri.host}/#/login`，状态码 `200` 时：包含 `"/Xboard/"` 判定为 `xboard`；包含 `"/auth/login"` 视为不匹配的 `sspanel` 报错；其余默认判定为 `v2board`。
  3. 构造 `web: false` 的临时 `BoardProviderConfig`，并按 `"000_0"`、`"000_1"` 规则分配以 `unknownProviderIdPrefix`（`"000_"`）开头的本地 ID。

### 4.2 会话模型与持久化：`BoardSessionPersistentManager`

[board_session_persistent_manager.dart](../../../lib/app/modules/board_session_persistent_manager.dart#L24-L578) 维护 `BoardSessionConfig`（包含 `sessions` 与 `headersAndCookies` 两部分）并持久化至 `board_sessions.json`：

1. **初始化与客户端重建**：
   - `main.dart` 先调用 `BoardSessionPersistentManager.init()` 再调用 `BoardProviderManager.init()`。
   - `_load()` 读取 `board_sessions.json` 后，对每条 `BoardSession` 调用 `_updateProvider(session, session.provider)` 实例化对应的 `V2BoardClient` / `XboardClient` / `SSPanelUimClient`，并注入 `proxyUrl`、`userAgent`、`account`、`authData`；若 `provider.botCookie` 非空且 `headersAndCookies` 中存在对应缓存，则通过 `setHeadersAndCookiesForBot` 写入。
   - `BoardProviderManager.init()` 随后加载 `providers.json`，调用 `updateSessionProviders()` 同步更新会话中保存的 `provider` 对象，再遍历 `getAllNames()` 在后台异步触发 `getProvider(name)` 刷新配置（跳过 `000_` 前缀的自定义域名服务商）。
2. **动态代理感知与会话排序**：
   - `getOrCreate(provider, account)` 与 `_handleVpnStateChanged` 均通过 `VPNService` 状态与 `ClashSettingManager.getMixedPort()` 动态设置/清空各客户端的 `proxyUrl`（`"127.0.0.1:<mixedPort>"`）。
   - `getOrCreate` 会将命中的会话或新建会话插入 `_config.sessions` 首位（index 0），因此 `current()` 始终返回最近使用的会话。
3. **跨层持久化契约 `BoardSessionPersistent`**：
   - `third_party/board_service` 通过抽象接口 `BoardSessionPersistent`（[board_session_persistent.dart](../../../third_party/board_service/lib/board_session_persistent.dart)）回调宿主：
     - `updateLoginAuthData(id, account, authData)`：更新登录凭证并清空 `data` 缓存。
     - `logout(id, account)`：清空 `authData`、`subscribeUrl` 与 `_data`。
     - `update(id, account, api, data)` / `get(id, account, api)`：按接口名缓存面板 API 响应。
     - `updateSubscribeUrl(id, account, subscribeUrl)`：持久化订阅链接（供 `getBySubscribeUrl` 在登出时反查会话）。
4. **凭证加密（`Crypto`）**：
   - `BoardSession.toJson()` 使用 `Crypto.encrypt(account, authData)` 加密 `auth_data`，`fromJson()` 使用 `Crypto.decrypt(account, ...)` 解密。
   - [crypto.dart](../../../third_party/board_service/lib/crypto.dart#L4-L58) 通过 `"$account:wmimo_board_session_key_v1"` 派生 32 字节密钥进行流式 XOR + `base64Url` 编码，并附带 `WMIMO_ENC_V1:` 前缀；遇到无前缀的旧版明文数据时直接原样返回，保证平滑迁移。

### 4.3 定向公告轮询与过滤：`BoardProviderNoticeManager`

[board_provider_notice_manager.dart](../../../lib/app/modules/board_provider_notice_manager.dart#L23-L382) 采用“单容器按 `providerId` 聚合”的设计，全部公告存储在 `provider_notice.json`：

1. **触发时机**：
   - `Biz.init` 异步触发 `BoardProviderNoticeManager.init()`，延迟 3 秒执行首次 `check()`。
   - 监听 `VPNService.onEventStateChanged`（变为 `connected` 后延迟 3 秒检查）、`AppLifecycleStateNofity.onStateResumed`（切回前台后延迟 3 秒检查）、`ProfileManager.onEventCurrentChanged`（切换配置立即检查），以及 PC 端 `Timer.periodic(Duration(minutes: 30))`。
2. **退避节流与校验链路**：
   - 正常轮询间隔 `_checkDuration` 为 **3 小时**；若 `check()` 中 HTTP 请求出错则退避为 **10 分钟**；若 `NoticeUtils.parseNotice` 抛异常或返回 `null` 则退避为 **1 小时**；成功后恢复 3 小时，并在 `check()` 末尾通过 `Future.delayed(_duration, ...)` 链式调度下一次检查。
   - [notice_utils.dart](../../../lib/app/utils/notice_utils.dart#L37-L78) 按顺序校验 5 个维度：非空（`content` 与 `url` 不可同时为空）、`platform == Platform.operatingSystem`、`channel` 匹配安装渠道（`InstallReferrerUtils.getString()` 或 `*`）、`region_code` 匹配系统地区码（或为空/`*`）、`version_regex` 匹配内置版本号（或为空/`*`）以及未过 `expire_time`。
   - 仅当 `getByUpdateTime(providerId, gnotice.updateTime)` 未命中时才插入新公告（`readed = false`）并触发 `onEventCheck` 回调通知 UI（如 [home_screen_widgets.dart](../../../lib/screens/home_screen_widgets.dart#L148-L149)）。
3. **自动清理与安全写入**：
   - `BoardProviderNotice.fromJson` 加载时自动剔除 `providerId` 为空、已过 `expireTime` 或 `updateTime` 距今超过 30 天的条目，并按 `updateTime` 降序排序。
   - `BoardProviderNoticeLoadAndCheck.save()` 写盘后会使用 `FileUtils.validJsonFile(filePath)` 校验 JSON 完整性，校验失败则覆写重试，异常时调用 `ErrorReporterUtils.tryReportNoSpace` 上报磁盘空间不足。

### 4.4 登录分流与 `ProfileManager` 联动

- **服务商校验与分流（[login_step_provider_screen.dart](../../../lib/screens/login_step_provider_screen.dart#L235-L361)）**：
  - `provider.web == true` 时进入 `InAppWebViewScreen`（Linux 平台明确提示不支持 Web 登录并拦截），通过 `WebviewISPHelper` 暴露 `ispInfo` 与 `ispInstallConfig` 给前端 `bind.js` 脚本直接导入配置。
  - `provider.web == false` 时先检查 `BoardProviderType.support(provider.type.name)`，再跳转 `LoginStepAccountScreen`，按面板类型调用各自客户端的 `validateEmail` 与 `getPasswordMinLen()`，然后进入 `V2boardLogin` / `XboardLogin` / `SSPanelLogin`。
- **订阅导入与 `unknownProviderId` 清洗**：
  - 原生登录成功后，调用 `ProfileManager.addRemote(..., boardProviderId: provider.id, patch: provider.overwrite ? kProfilePatchBuildinOverwrite : kProfilePatchBuildinNoOverwrite)`。
  - 需要注意：[profile_manager.dart](../../../lib/app/modules/profile_manager.dart#L1000-L1002) 中，仅当传入 `boardProviderId == BoardProviderManager.unknownProviderId`（即 `"000"`，来自手动添加 URL 界面 `add_profile_by_url_screen.dart` 开启代理回源开关时）才会洗成 `""` 落盘，但在此之前会先参与 `downloadByProviderProxy` 兜底下载；而来自 `getProviderByUri` 的 `"000_0"`、`000_1` 等前缀 ID 会保留在 `ProfileSetting.boardProviderId` 中。
- **面板快捷菜单与未读状态同步（[group_helper.dart](../../../lib/screens/group_helper.dart#L2231-L2360)）**：
  - `GroupHelper.showVpnProvider` 展示面板主页（调用 `WebviewHelper.loadUrl` 时会透传 `session?.headers()`、`session?.cookies()`、`session?.localStorage()` 实现免密直达）、在线客服、订阅频道与公告入口（通过 `getFirstUnread(provider.id)` 控制红点）。
  - 用户点击某条公告后，置 `item.readed = true`，调用 `BoardProviderNoticeManager.setReaded()` 与 `save()` 同步刷新状态。

---

## 5. 常见坑点与排查清单

1. **`lastUpdated` 未持久化导致冷启动必触发全量服务商刷新**：
   - 在 [board_provider_manager.dart](../../../lib/app/modules/board_provider_manager.dart#L158-L217) 中，`BoardProviderConfig.toJson()` 和 `fromJson()` 的 `last_updated` 字段已被注释掉。因此每次应用重启加载 `providers.json` 时 `lastUpdated` 均为 `null`，`BoardProviderManager._load()` 末尾循环调用 `getProvider(name)` 会绕过 1 小时缓存重新发起请求。调试离线场景时若发现重启后尝试联网刷新配置，属于预期行为（网络失败时会静默回退到本地缓存）。
2. **`updateSessionProviders()` 会清理 `"000_"` 前缀会话**：
   - 在 [board_session_persistent_manager.dart](../../../lib/app/modules/board_session_persistent_manager.dart#L412-L430) 中，`updateProviders` 在构建 `updatedProviderIds` 映射时显式跳过了 `provider.id.startsWith("000_")` 的条目，紧接着执行 `_config.sessions.removeWhere((session) => !updatedProviderIds.containsKey(session.provider.id))`。这意味着一旦调用 `BoardProviderManager.updateSessionProviders()`，通过直连 URL 探测创建（ID 为 `000_0` 等）的会话会从 `board_sessions.json` 中被剔除（而 `BoardProviderManager._load()` 每次初始化都会调用 `updateSessionProviders()`）。如果后续需要保留直连 URL 面板的持久化会话，必须在 `updateProviders` 中放行 `000_` 前缀或改用固定持久化 ID。
3. **`getOrCreate` 新建会话未调用 `setAccount` / `setAuthToken` 与部分字段差异**：
   - `_updateProvider`（启动加载时调用）会依次设置 `proxyUrl`、`baseUrl`、`userAgent`、`setAccount`、`setAuthToken`（`v2board` 还会设置 `setVersion`）；而 `getOrCreate` 仅在新建 `BoardSession` 时调用 `v2board.setVersion`，并在命中已有会话时仅更新 `proxyUrl` 与 `session.provider`。如果未来复用会话时切换了账号凭证或域名，需注意同步刷新底层客户端的 `baseUrl`、`userAgent` 与 token。
4. **`BoardProviderNoticeLoadAndCheck.check()` 递归定时器叠加风险**：
   - `check()` 末尾固定通过 `Future.delayed(_duration, () async { await check(); })` 调度下一次轮询，同时 `BoardProviderNoticeManager.init()` 还绑定了 VPN 连接、前后台切换、Profile 变更及 PC 端 30 分钟定时器。虽然开头有 `dur.inSeconds < _duration.inSeconds` 时间戳拦截和 `_checking` 互斥标志防止并发请求，但需要注意：`if (result.error != null)` / `parseNotice == null` / `item != null` 这几条早退分支均直接 `return`，不会注册末尾的 `Future.delayed`，此时依赖外层事件或 PC 30 分钟定时器重新唤醒；反之若多次进入正常末尾路径，可能存在多个休眠的 `Future.delayed` 回调（依靠 `latestCheck` 节流去重）。
5. **跨端登录与加密兼容性**：
   - `LoginStepProviderScreen._loginByWeb` 显式拦截 `Platform.isLinux`，因为桌面端 Linux 暂未启用 `InAppWebViewScreen` 的 Web 登录流程；仅 `web: false` 的原生面板账号密码登录全平台可用。
   - `Crypto.encrypt` / `Crypto.decrypt` 依赖 `account` 作为密钥盐的一部分；若在外部直接修改 `board_sessions.json` 中的 `account` 而不重算 `auth_data`，会导致解密结果乱码。
