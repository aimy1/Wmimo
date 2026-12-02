# 第 7 步：接入 Slang 10 语言国际化、本地存储与 WebDAV / iCloud / ZIP 备份同步

## 1. 模块定位与架构边界

本教程介绍如何在 Wmimo 中从零搭建 **类型安全多语言（i18n）、崩溃安全配置持久化与跨设备备份同步体系**：

- **Slang 10 语言国际化**：基于 `slang` + `slang_flutter`（`4.18.0`）的默认约定扫描 `lib/i18n/*.i18n.json`，生成按需延迟加载（`deferred as`）的强类型翻译树 `lib/i18n/strings.g.dart`，完整覆盖 `zh-CN`、`zh-TW`、`en`、`ja`、`ko`、`ru`、`es`、`de`、`fa`、`ar` 共 10 种语言（每语种 998 个 key，总计 9,980 条文案）。配套 `AssetsUtils` 按语言加载本地化用户协议与隐私政策文本并内置英文兜底。
- **双层本地持久化（`LocalStorage` + `SettingManager`）**：
  - `LocalStorage`：轻量 KV 存储（`storage.json`），记录首次引导完成状态与测速历史等简单键值；
  - `SettingManager`：强结构化配置管理器（`setting.json`），采用 **`.tmp` 写入 -> `.bak` 镜像 -> 原子 `rename` 替换** 及多级兜底恢复策略，同时支持 Windows 注册表（`AppRegistryUtils`）主题同步与系统关机同步落盘（`saveSync`）。
- **跨设备备份与恢复（ZIP / WebDAV / iCloud）**：由 `BackupAndSyncUtils` 定义核心配置与可选文件清单及 Zip-Slip 路径安全校验，`ZipUtils` 负责归档与防穿越解压，`BackupHelper` 实现「沙盒临时预解压验证 -> 停止 VPN -> 清理并覆写配置 -> 全部 Manager 热重载（`reload`）」事务流，上层接入 `BackupAndSyncWebdavScreen`（支持直连与代理端口自动探测、密码加密存储）与 `BackupAndSyncIcloudScreen`（Apple iCloud 容器同步）。

> **说明**：当前仓库根目录未放置自定义 `slang.yaml`，Slang 直接使用默认目录扫描策略（输入 `lib/i18n/*.i18n.json`，输出 `lib/i18n/strings.g.dart` 与 `strings_<locale>.g.dart`）。如需修改基线语言或输出命名空间，可在根目录新增 `slang.yaml`。

---

## 2. 核心源码文件映射表

| 模块职责 | 源码路径 | 核心类型 / 符号 |
| :--- | :--- | :--- |
| Slang 依赖声明 | [pubspec.yaml](../../pubspec.yaml) | `slang: 4.18.0`、`slang_flutter: 4.18.0` |
| 10 语言 JSON 源与生成代码 | [lib/i18n/strings.g.dart](../../lib/i18n/strings.g.dart) | `AppLocale`、`LocaleSettings`、`Translations`、`TranslationProvider` |
| 多语言协议/隐私文本加载 | [lib/app/utils/assets_utils.dart](../../lib/app/utils/assets_utils.dart) | `AssetsUtils`（`userAgreementPath`、`privacyPolicyPath`） |
| 轻量键值持久化 | [lib/app/utils/local_storage.dart](../../lib/app/utils/local_storage.dart) | `LocalStorage` |
| 跨平台路径与便携模式解析 | [lib/app/utils/path_utils.dart](../../lib/app/utils/path_utils.dart) | `PathUtils` |
| 应用配置与原子持久化管理器 | [lib/app/modules/setting_manager.dart](../../lib/app/modules/setting_manager.dart) | `SettingManager`、`SettingConfig`、`SettingConfigItemUI`、`SettingConfigItemWebDev` |
| Windows 注册表读写辅助 | [lib/app/utils/app_registry_utils.dart](../../lib/app/utils/app_registry_utils.dart) | `AppRegistryUtils` |
| 备份文件清单与安全校验 | [lib/app/utils/backup_and_sync_utils.dart](../../lib/app/utils/backup_and_sync_utils.dart) | `BackupAndSyncUtils` |
| ZIP 压缩与防穿越解压 | [lib/app/utils/zip_utils.dart](../../lib/app/utils/zip_utils.dart) | `ZipUtils` |
| 备份还原事务编排 | [lib/screens/backup_helper.dart](../../lib/screens/backup_helper.dart) | `BackupHelper` |
| WebDAV 客户端与页面 | [lib/app/utils/webdav_client_utils.dart](../../lib/app/utils/webdav_client_utils.dart)、[lib/screens/backup_and_sync_webdav_screen.dart](../../lib/screens/backup_and_sync_webdav_screen.dart) | `WebdavClientUtils`、`BackupAndSyncWebdavScreen` |
| iCloud 客户端与页面 | [lib/app/utils/icloud_utils.dart](../../lib/app/utils/icloud_utils.dart)、[lib/screens/backup_and_sync_icloud_screen.dart](../../lib/screens/backup_and_sync_icloud_screen.dart) | `ICloudUtils`、`BackupAndSyncIcloudScreen` |

---

## 3. 备份还原与配置同步流程图

```mermaid
sequenceDiagram
    participant UI as "WebDAV / iCloud / 本地导入页面"
    participant Helper as "BackupHelper"
    participant Sync as "BackupAndSyncUtils & ZipUtils"
    participant Core as "VPNService & Managers"

    Note over UI,Helper: 备份流程 (Backup)
    UI->>Helper: backupToZip(context, zipPath)
    Helper->>Sync: getZipFileNameList() (区分必需与可选文件)
    Helper->>Sync: ZipUtils.zip(zipFileList, zipPath)
    UI->>UI: 上传至 WebDAV (/wmimo/) 或 iCloud 容器

    Note over UI,Core: 还原流程 (Restore - 先验后写)
    UI->>Helper: backupRestoreFromZip(context, zipPath)
    Helper->>Sync: validZip(zipPath) (防 Zip-Slip 与兼容性校验)
    Helper->>Sync: ZipUtils.unzip(zipPath, stagingDir) (临时沙盒预解压验证)
    Helper->>Core: VPNService.stop() + removeAllProfile()
    Helper->>Sync: ZipUtils.unzip(zipPath, PathUtils.profileDir())
    Helper->>Core: SettingManager / ClashSettingManager / ProfileManager / ChainProxyManager.reload()
    Helper-->>UI: 弹窗提示 importSuccess
```

---

## 4. 从零搭建步骤

### 第 1 步：接入 Slang 10 语言国际化与协议资源

1. **配置依赖并准备 JSON 语言包**：
   - 在 [pubspec.yaml](../../pubspec.yaml) 中引入 `slang: 4.18.0` 与 `slang_flutter: 4.18.0`，同时在 `flutter_localizations` 中提供 Material 原生本地化代理。
   - 在 `lib/i18n/` 下维护 10 份 JSON：`ar.i18n.json`、`de.i18n.json`、`en.i18n.json`、`es.i18n.json`、`fa.i18n.json`、`ja.i18n.json`、`ko.i18n.json`、`ru.i18n.json`、`zh-CN.i18n.json`、`zh-TW.i18n.json`。
   - 每次增删文案 key 后运行代码生成：

```bash
dart run slang
```

   生成的 [lib/i18n/strings.g.dart](../../lib/i18n/strings.g.dart) 会对非英语语种启用 `deferred as` 延迟加载，减少冷启动包体解析开销。

2. **挂载根节点与多源语言解析**：
   - 在 [lib/main.dart](../../lib/main.dart) 中：
     - 启动阶段调用 `await LocaleSettings.useDeviceLocale()` 与 `await SettingManager.init()`；
     - `SettingManager.parseConfig()` 会按优先级解析语言：已保存的 `languageTag` -> Windows 注册表 `HKCU\Software\Wmimo\LanguageTag` -> 安装包同目录 `installer_language.txt` -> 系统语言 `AppLocaleUtils.findDeviceLocale()`；
     - Android 平台通过 `MethodChannel('com.wmimo.app/native_helper')` 的 `setAppLocale` 同步原生层语言；
     - 使用 `TranslationProvider(child: const MyApp())` 包裹根组件，并将 `TranslationProvider.of(context).flutterLocale` 传给 `MaterialApp.locale`。

3. **通过 `AssetsUtils` 加载本地化协议文本**：
   - [lib/app/utils/assets_utils.dart](../../lib/app/utils/assets_utils.dart) 将 `AppLocale` 精确映射到 `assets/txts/user_agreement_*.txt` 与 `assets/txts/privacy_policy_*.txt`；
   - 通过 `_loadWithFallback` 优先加载目标语言文本，失败时自动降级到 `assets/txts/user_agreement_en.txt` / `privacy_policy_en.txt`。

---

### 第 2 步：构建崩溃安全配置存储（`PathUtils` + `SettingManager` + `LocalStorage`）

1. **路径与便携模式解析（`PathUtils`）**：
   - 在 [lib/app/utils/path_utils.dart](../../lib/app/utils/path_utils.dart) 的 `profileDir()` 中：
     - Windows 下若可执行文件同级存在可写的 `portable/` 目录，则自动切换为便携模式（`_portableMode = true`），所有配置与订阅直接写入该目录；
     - iOS / macOS 下优先通过 `FlutterVpnService.getAppGroupDirectory(AppUtils.getGroupId())` 获取 App Group 共享目录（供主应用、Packet Tunnel 扩展与桌面小组件互通）；
     - 其余平台回退至 `getApplicationSupportDirectory()/wmimo`。

2. **原子写入与损坏自愈（`SettingManager`）**：
   - `SettingManager.save()` 使用 `_saving` + `_hasPendingSave` 串行合并不重叠的并发写请求，避免多线程竞态覆盖。
   - `writeConfigFileAtomic` 与同步版本 `writeConfigFileAtomicSync`（供桌面端 `onWindowDeviceShutdown` 关机钩子使用）按以下顺序落盘：

```dart
// lib/app/modules/setting_manager.dart 原子落盘核心逻辑
final tmpPath = '$filePath.tmp';
final bakPath = '$filePath.bak';
final tmpFile = File(tmpPath);
await tmpFile.writeAsString(content, flush: true);
await File(bakPath).writeAsString(content, flush: true);
await tmpFile.rename(filePath); // 异常断电时由 readConfigMapWithFallback 依次从主文件/.bak/.tmp 恢复
```

   - WebDAV 密码在 `SettingConfigItemWebDev` 中通过 `Crypto.encrypt(password)` / `Crypto.decrypt(...)` 加密落盘，避免明文暴露在 `setting.json` 中。

3. **轻量键值存储（`LocalStorage`）**：
   - [lib/app/utils/local_storage.dart](../../lib/app/utils/local_storage.dart) 懒加载 `storage.json`，写入后通过 `FileUtils.validJsonFile` 二次校验 JSON 完整性，适用于引导标记与测速记录等数据。

---

### 第 3 步：实现 ZIP 安全归档与事务式还原（`BackupAndSyncUtils` + `ZipUtils` + `BackupHelper`）

1. **声明备份清单（区分必需与可选文件）**：
   - 在 [lib/app/utils/backup_and_sync_utils.dart](../../lib/app/utils/backup_and_sync_utils.dart) 中，`getZipFileNameList()` 返回 `List<Tuple2<String, bool>>`（`item2` 标识是否必需）：
     - 必需文件：`setting.json`、`profiles.json`、`profiles/`（非空时加入）；
     - 可选文件：核心配置、`profile_patchs.json`、`diversion_template.json`、`providers.json`、`board_sessions.json`、`chain_proxies.json`、`profilePatchs/`（确保新装用户即使尚未创建链式代理或分流模板也能正常完成备份）。

2. **防 Zip-Slip 路径穿越校验**：
   - `BackupAndSyncUtils.validZip(zipPath)` 校验压缩包非空、拒绝包含 `..`、`/` 开头、`\` 开头或 `:` 盘符的危险条目，并检查条目顶层名与期望文件列表交集非空。
   - `ZipUtils.unzip()` 在写入每个条目之前再次用 `path.canonicalize` 校验目标路径必须严格位于目标目录内（`destinationPath.startsWith(canonicalDir + path.separator)`）。

3. **两阶段预验证还原（`BackupHelper.reloadFromZip`）**：
   - 在 [lib/screens/backup_helper.dart](../../lib/screens/backup_helper.dart) 中，还原前先在 `cacheDir/restore_stage_<timestamp>` 目录执行完整预解压测试；只有预解压完全成功，才会执行 `VPNService.stop()`、清空旧配置并覆盖解压到 `PathUtils.profileDir()`，最后依次触发 `SettingManager`、`ClashSettingManager`、`ProfileManager`、`ProfilePatchManager`、`DiversionTemplateManager` 与 `ChainProxyManager` 热重载。

---

### 第 4 步：接入 WebDAV 与 iCloud 远端同步页面

1. **WebDAV 智能端口探测（`BackupAndSyncWebdavScreen` + `WebdavClientUtils`）**：
   - 在 [lib/app/utils/webdav_client_utils.dart](../../lib/app/utils/webdav_client_utils.dart) 中：
     - 对 URL 自动执行 `uri.punyEncoded` 国际化域名编码；
     - 远端工作目录固定为 `_prefix = "/wmimo/"`，连接成功时先 `client.ping()` 再 `client.mkdir(_prefix)`，`list()` 仅过滤返回 `.zip` 备份包。
   - 在 [lib/screens/backup_and_sync_webdav_screen.dart](../../lib/screens/backup_and_sync_webdav_screen.dart) 的 `reconnect()` 中，调用 `VPNService.getPortsByPrefer(false)` 获取可用代理端口并插入 `null`（直连）作为首选项，依次尝试直连与本地代理端口，确保无论 WebDAV 服务器位于局域网还是公网都能无缝连通。

2. **Apple iCloud 容器同步（`BackupAndSyncIcloudScreen` + `ICloudUtils`）**：
   - 在 [lib/app/utils/icloud_utils.dart](../../lib/app/utils/icloud_utils.dart) 中绑定 `AppUtils.getICloudContainerId()`，封装 `ICloudStorage.gather`、`upload`、`download`（通过 `Completer` 将进度流转为 `Future<ReturnResultError?>`）与 `delete`。
   - [lib/screens/backup_and_sync_icloud_screen.dart](../../lib/screens/backup_and_sync_icloud_screen.dart) 复用与 WebDAV 一致的备份列表、上传、`BackupHelper.backupRestoreFromZip` 恢复与确认删除交互。

---

## 5. 跨平台注意点与常见坑点

1. **10 语种与校验脚本的差异**：`lib/i18n/` 中共包含 10 种语言（含 `de.i18n.json`），而当前 [test/i18n_integrity_test.dart](../../test/i18n_integrity_test.dart) 与 [tool/verify_i18n.dart](../../tool/verify_i18n.dart) 中的硬编码列表校验了除 `de` 外的 9 个语种；新增 key 时务必同时更新全部 10 份 JSON 并运行 `dart run slang`。
2. **Slang 延迟加载与同步访问冲突**：由于 `strings.g.dart` 对除 `en` 外的语言采用 `deferred as` 加载，在初始化代码中切换语言必须 `await LocaleSettings.setLocale(...)` 完成库加载，避免 `buildSync` 触发未加载延迟库异常。
3. **Windows 便携模式与注册表隔离**：当处于便携模式（`PathUtils.portableMode() == true`）时，`AppRegistryUtils` 会跳过 `did` 与 `installDate` 的注册表写入，避免把便携版状态污染到宿主系统注册表。
4. **还原中断风险规避**：`BackupHelper.reloadFromZip` 在清理本地 `ProfileManager` 之前增加了缓存沙盒预解压验证，防止下载损坏或不完整压缩包导致原有订阅和设置被误清空。

---

## 6. 调试与验证命令

```bash
# 1. 重新生成 Slang 多语言 Dart 代码（修改 lib/i18n/*.i18n.json 后必跑）
dart run slang

# 2. 运行多语言完整性测试（零缺失 key & 占位符一致性）与控制台覆盖率报告
flutter test test/i18n_integrity_test.dart
dart run tool/verify_i18n.dart

# 3. 验证备份清单可选标记、Zip-Slip 拦截与兼容性校验
flutter test test/backup_and_sync_test.dart

# 4. 静态分析国际化、存储与备份相关模块
flutter analyze lib/app/utils/assets_utils.dart lib/app/modules/setting_manager.dart lib/app/utils/backup_and_sync_utils.dart lib/screens/backup_helper.dart lib/screens/backup_and_sync_webdav_screen.dart
```

<!-- tutorial-nav -->

---

← 上一篇：[06 · 仪表盘、测速与网络诊断](06-proxy-dashboard-and-tools.md) · [教程目录](README.md) · 下一篇：[08 · 测试、CI/CD 与 F-Droid 打包](08-testing-ci-and-release.md) →
