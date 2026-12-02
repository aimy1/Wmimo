# SettingManager 与配置备份/同步（WebDAV / iCloud / URL / ZIP）深度解析

## 1. 模块定位与职责边界

本组模块负责 Wmimo 的**应用级全局配置管理**与**跨设备/跨版本配置迁移备份**：

- **`SettingManager`**：管理应用非代理内核类的全局设置（语言、主题、TV 模式、Home 卡片排序、桌面窗口位置、全局热键、自动更新通道、WebDAV 凭据、分应用/开机启动开关等），持久化于 `setting.json`，并通过 Windows 注册表实现桌面端首屏主题预读与设备指纹持久化。
- **`BackupAndSyncUtils` & `BackupHelper`**：定义备份包清单（`getZipFileNameList()`）、ZIP 安全校验（防 Zip Slip 路径穿越）、Staging 预解压验证以及“停核 -> 清空旧配置 -> 解压 -> 全管理器热重载”的完整还原事务。
- **远端与本地通道**：
  - **WebDAV 同步**：`WebdavClientUtils` + `BackupAndSyncWebdavScreen`（支持通过当前本地代理端口或直连访问 WebDAV `/wmimo/` 目录）；
  - **iCloud 同步**：`ICloudUtils` + `BackupAndSyncIcloudScreen`（仅 iOS / macOS，基于 App Group / iCloud Container）；
  - **本地文件与 URL 导入导出**：`GroupHelper.onTapImport`、`onTapExport`、`onTapImportFromUrl`（可用于从局域网 HTTP 静态服务器或远端链接下载 `.zip` 备份包并恢复；注：本仓库**未内置**独立局域网 HTTP 服务端，`allow-lan` 局域网代理共享由 `ClashSettingManager` 控制）。

---

## 2. 核心源码文件映射表

| 模块/角色 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 应用设置管理器 | [setting_manager.dart](../../../lib/app/modules/setting_manager.dart) | `SettingConfig` 全字段模型、`.bak`/`.tmp` 原子读写与故障恢复、Windows 注册表/安装语言同步 |
| 备份清单与安全校验 | [backup_and_sync_utils.dart](../../../lib/app/utils/backup_and_sync_utils.dart) | 备份文件名生成、必选/可选文件清单、`validZip` 路径穿越与兼容性校验 |
| ZIP 编解码工具 | [zip_utils.dart](../../../lib/app/utils/zip_utils.dart) | `archive` 流式打包、路径规范化防 Zip Slip 解压、条目列表 |
| 备份恢复事务编排 | [backup_helper.dart](../../../lib/screens/backup_helper.dart) | `backupToZip`、`reloadFromZip`（Staging 预校验 + 全管理器 `reload`）、`restoreBackupFromUrl` |
| WebDAV 客户端封装 | [webdav_client_utils.dart](../../../lib/app/utils/webdav_client_utils.dart) | Punycode URL 处理、本地代理适配器注入、`ping`/`mkdir('/wmimo/')`/上传/下载/删除 |
| iCloud 存储封装 | [icloud_utils.dart](../../../lib/app/utils/icloud_utils.dart) | `ICloudStorage` 异步上传/下载/列举/删除封装 |
| WebDAV / iCloud / 导入导出 UI | [backup_and_sync_webdav_screen.dart](../../../lib/screens/backup_and_sync_webdav_screen.dart) / [backup_and_sync_icloud_screen.dart](../../../lib/screens/backup_and_sync_icloud_screen.dart) / [group_helper.dart](../../../lib/screens/group_helper.dart#L100-L422) | 用户交互入口、系统分享、便携模式迁移 |
| 加密与注册表辅助 | [crypto.dart](../../../third_party/board_service/lib/crypto.dart) / [app_registry_utils.dart](../../../lib/app/utils/app_registry_utils.dart) | `WMIMO_ENC_V1:` 对称混淆加密、Windows `HKCU\Software\Wmimo` 注册表读写 |
| 单元测试 | [theme_test.dart](../../../test/theme_test.dart) / [backup_and_sync_test.dart](../../../test/backup_and_sync_test.dart) | 原子写/损坏恢复回退测试、备份清单与校验测试 |

---

## 3. 备份打包与安全恢复生命周期

`BackupHelper.reloadFromZip` 采用了“先静态安全扫描 -> 临时目录预解压验证 -> 停止 VPN 内核 -> 清理现有配置 -> 解压覆写 -> 全量重加载”的防御式恢复流水线，避免坏包导致现有配置被清空：

```mermaid
sequenceDiagram
    autonumber
    participant UI as "WebDAV / iCloud / 文件导入 UI"
    participant BH as "BackupHelper"
    participant BSU as "BackupAndSyncUtils"
    participant ZU as "ZipUtils"
    participant VPN as "VPNService"
    participant MGR as "6 大核心 Managers"

    UI->>BH: "backupRestoreFromZip(context, zipPath)"
    BH->>BSU: "validZip(zipPath)"
    BSU->>ZU: "list(zipPath) 检查是否为空"
    BSU->>BSU: "拦截 .. / 前导斜杠 / 冒号 路径穿越，校验预期文件交集"
    BH->>ZU: "unzip(zipPath, cache/restore_stage_xxx) 预解压测试"
    alt "预解压失败"
        BH->>BH: "清理 stagingDir 并报错返回（原配置完好无损）"
    else "预解压成功"
        BH->>BH: "清理 stagingDir"
        BH->>VPN: "VPNService.stop()"
        BH->>MGR: "ProfileManager.removeAllProfile() & ProfilePatchManager.removeAllProfile()"
        BH->>ZU: "unzip(zipPath, PathUtils.profileDir())"
        BH->>MGR: "依次 reload(): Setting / ClashSetting / Profile / ProfilePatch / DiversionTemplate / ChainProxy"
    end
```

---

## 4. 关键实现细节解析

### 4.1 `SettingManager` 的防断电原子持久化与降级恢复

在 PC 端异常关机或系统重启时，直接覆写 `setting.json` 极易产生 0 字节或半截 JSON 文件。[setting_manager.dart](../../../lib/app/modules/setting_manager.dart#L570-L710) 实现了一套完整的原子写入与双备份恢复机制：

1. **三层回退读取 `readConfigMapWithFallback(filePath)`**：
   - 按顺序尝试读取 `[filePath, '$filePath.bak', '$filePath.tmp']`；
   - 忽略空文件或 JSON 解析失败的损坏文件，一旦从 `.bak` 或 `.tmp` 成功恢复 `Map<String, dynamic>` 即记录警告日志并无缝启动。
2. **原子写入 `writeConfigFileAtomic` / `writeConfigFileAtomicSync`**：
   - 先写 `$filePath.tmp`（`flush: true`）；
   - 同步刷新一份副本到 `$filePath.bak`；
   - 通过 `tmpFile.rename(filePath)` 原子替换主文件（若跨分区或占用导致 `rename` 异常则回退直接写入主文件并清理 `.tmp`）；
   - 提供同步版本 `saveSync()` 供操作系统关机钩子（OS shutdown hooks）在进程退出前同步落盘。
3. **并发写合并**：`save()` 内部通过 `_saving` 与 `_hasPendingSave` 实现轻量级写队列合并，连续高频修改 UI 设置只会串行落盘最新快照而不会丢写。
4. **敏感凭据存储**：`SettingConfigItemWebDev.password` 在序列化到 `setting.json` 时通过 `Crypto.encrypt(password)` 加密为 `"WMIMO_ENC_V1:<base64Url>"` 格式（见 [crypto.dart](../../../third_party/board_service/lib/crypto.dart)），反序列化时自动兼容明文旧配置。

### 4.2 多平台初始化细节（Android TV / Windows 注册表 / 便携模式）

- **Android TV 自动探测**：`SettingManager.init` 会通过 `MethodChannel('com.wmimo.app/native_helper')` 调用 `isAndroidTv`（结合 `SettingConfigItemUI.maybeTv()` 对单 ABI `armeabi`/`x86` 的推断），若用户未显式设置过 `tv_mode`（`hasExplicitTvMode == false`）则自动开启 TV 模式并同步 `TextFieldEx.setPopupEdit(true)`。
- **Windows 注册表语言与主题同步**：
  - 语言初始化（`parseConfig`）：若 `languageTag` 为空，优先读取注册表 `HKCU\Software\Wmimo\LanguageTag` 以及程序同级目录的 `installer_language.txt`（由安装包写入）；
  - 主题同步（`load`）：普通启动优先从注册表同步 `Theme`（供原生窗口初始化消除白屏闪烁）；但当 `fromBackupRestore == true` 时（即刚从备份恢复），反向以备份中的 `_config.ui.theme` 覆盖写入注册表。
- **Windows 便携模式（Portable Mode）**：[path_utils.dart](../../../lib/app/utils/path_utils.dart#L50-L96) 在 Windows 启动时检测 `<exeDir>/portable` 是否存在且可写；[group_helper.dart](../../../lib/screens/group_helper.dart#L287-L350) 的 `onTapPortableModeOn` 可将现有数据目录（跳过 `.log`、`cache`、`webviewCache`）整体迁入 `portable` 目录并重启应用。

### 4.3 备份清单（`BackupAndSyncUtils.getZipFileNameList`）

[backup_and_sync_utils.dart](../../../lib/app/utils/backup_and_sync_utils.dart#L33-L54) 使用 `Tuple2<String, bool>` 定义备份文件及是否为“必需文件（`item2 == true`）”：

| 条目名称 | 是否必需 | 说明 |
| :--- | :--- | :--- |
| `service_core_setting.json` | 否 | Mihomo 核心设置（DNS / TUN / Sniffer 等） |
| `setting.json` | **是** | 应用全局设置（含加密的 WebDAV 凭据） |
| `profiles.json` | **是** | 订阅列表与当前选中配置索引 |
| `profile_patchs.json` | 否 | 补丁索引配置 |
| `diversion_template.json` | 否 | 分流规则集、规则模板与策略组模板 |
| `providers.json` | 否 | 机场面板/Provider 信息 |
| `board_sessions.json` | 否 | 面板会话记录 |
| `chain_proxies.json` | 否 | 多跳链式代理配置 |
| `profiles/` 目录 | 当 `profiles.isNotEmpty` 时为 **是** | 所有已下载/导入的 `.yaml` 配置文件 |
| `profilePatchs/` 目录 | 当 `profilePatchs.isNotEmpty` 时为否 | 用户自定义 YAML/JS 补丁文件 |

> 注：`BackupHelper.backupToZip` 仅检查必需文件是否存在；同时打包的压缩包命名格式为 `<appName>_<version>_<os>_<timestamp>.backup.zip`（存放于 `cache/` 临时目录并在上传后自动清理）。

### 4.4 Zip Slip 防护与兼容性校验

- **前置检查 `BackupAndSyncUtils.validZip`**：拒绝任何包含 `..`、以 `/` 或 `\` 开头、或含 `:`（Windows 盘符注入）的条目，并要求压缩包顶层条目与预期清单的交集非空。
- **解压过程再次校验 `ZipUtils.unzip`**：逐条计算 `path.canonicalize(path.join(canonicalDir, file.name))`，强制校验目标路径必须位于 `canonicalDir + path.separator` 之内，彻底阻断路径穿越攻击。

### 4.5 WebDAV、iCloud 与 URL（含局域网 HTTP）同步机制

- **WebDAV（`WebdavClientUtils` + `BackupAndSyncWebdavScreen`）**：
  - 使用 `punycode_converter` 对国际化域名进行 Punycode 编码，使用 `BasicAuth` 认证，固定在服务端 `/wmimo/` 目录下读写 `.zip` 文件；
  - 连接时 `BackupAndSyncWebdavScreen.reconnect()` 遍历 `[null, ...VPNService.getPortsByPrefer(false)]`，优先直连（因为多数用户 WebDAV 如坚果云/NAS 位于国内或局域网），直连失败再自动尝试本地代理端口（通过自定义 `IOHttpClientAdapter` 注入 `PROXY 127.0.0.1:$proxyPort`）。
- **iCloud（`ICloudUtils`）**：仅在 `Platform.isIOS || Platform.isMacOS` 展示入口，通过 `AppUtils.getICloudContainerId()` 指定的 iCloud 容器执行 `gather`、`upload`、`download`、`delete`。
- **URL 导入（`BackupHelper.restoreBackupFromUrl`）**：支持输入任意 `http://` / `https://` 地址下载 `.zip` 备份包（例如同一局域网内由 PC 临时起的 HTTP 文件共享链接），下载完成即调用 `backupRestoreFromZip` 并清理临时文件。

---

## 5. 跨平台注意点、常见坑点与调试验证

### 跨平台与常见坑点
1. **跨平台还原的残留路径/平台字段**：虽然 ZIP 备份可在 Windows/macOS/Linux/Android/iOS 间互相导入，但部分平台专属参数（如 Linux 的 `Tun.AutoRedirect`、iOS 的 `FindProcessMode`）会在 `ClashSettingManager.reload()` -> `_initFixed()` 时自动按当前宿主机重算修正。
2. **恢复失败导致旧配置丢失的风险防控**：`reloadFromZip` 刻意先在 `cache/restore_stage_*` 执行完整 `ZipUtils.unzip` 验证压缩包未损坏，再调用 `removeAllProfile()` 清空旧配置，防止下载残缺的 ZIP 包把本地配置清零。
3. **WebDAV 自签名或特殊字符密码**：URL 和用户名/密码都会经过 `.trim()` 处理，且统一附加 `accept-charset: utf-8` 请求头；部分 WebDAV 服务端不支持自动创建嵌套目录，确保服务端根目录有权限创建 `/wmimo/`。
4. **注意**：当前代码中 WebDAV 凭据与桌面窗口状态均在 `setting.json` 内一并备份，在多设备（如手机与桌面）间恢复时不会覆盖独立生成的设备 ID（`Did` 存储在 `SecureStorageUtils` / 注册表）。

### 调试与验证命令
```bash
# 运行 setting.json 原子写与损坏回退恢复测试
flutter test test/theme_test.dart

# 运行备份清单与 ZIP 校验相关测试
flutter test test/backup_and_sync_test.dart
```
