# Android 原生实现深度解析

## 1. 模块定位与边界

Android 原生层位于 Flutter 应用与 Android 操作系统网络/组件体系之间，负责完成 Dart 无法直接触达的系统级能力：

- **核心进程宿主与 VPN 通道建立**：在 Android 10+ (API 29+) 强制 W^X / `noexec` 限制下，将 Go 编写的 Mihomo 内核伪装打包为 `jniLibs/<abi>/libwmimoService.so`，利用 `extractNativeLibs="true"` 与 `useLegacyPackaging = true` 释放到 `applicationInfo.nativeLibraryDir`，并由 `WmimoVpnService`（继承 `android.net.VpnService`）建立系统级 TUN 虚拟网卡与 HTTP 代理路由。
- **双通道原生交互**：通过 `com.wmimo.app/native_helper` 与 `com.wmimo.app/widget` 两个 `MethodChannel`，连接 Dart UI/服务层与 `MainActivity`、`WmimoVpnService`、`WmimoWidgetUpdater`。
- **桌面微件、快捷设置磁贴与自动化广播**：通过 `TileService`（Quick Settings）、三个 `AppWidgetProvider` 子类以及 `AutomationCommandReceiver`，支持在 Flutter 引擎未启动时通过 `WmimoVpnService.ACTION_START_SILENT` **静默拉起 Mihomo 子进程并建立 VPN 隧道**。
- **分应用代理（Per-App Proxy）与 ROM 权限适配**：支持黑白名单动态热更新，并针对 MIUI / HyperOS 等国产 ROM 的 `com.android.permission.GET_INSTALLED_APPS` 权限与多路径应用列表查询做了三段式回退。
- **双风味分发隔离**：通过 Gradle `distribution` 维度的 `standard` 与 `fdroid` 两个 `productFlavors`，隔离自签名发布与 F-Droid 纯源码可复现构建。

> **边界说明**：代理规则生成、节点调度与订阅解析位于 Dart 侧（`lib/app/`）及 Mihomo 核心内部；Android 原生层仅负责进程拉起、VPN `ParcelFileDescriptor` 生命周期、系统权限/设置跳转、广播/磁贴/小组件渲染及离线状态双向同步。

---

## 2. 架构与核心交互流程

```mermaid
flowchart TD
    DartUI["Flutter Dart 层 (HomeWidgetService / VPNService / PerAppAndroidScreen)"]
    ChHelper["MethodChannel: com.wmimo.app/native_helper"]
    ChWidget["MethodChannel: com.wmimo.app/widget"]
    MainAct["MainActivity (FlutterActivity)"]
    VpnSvc["WmimoVpnService (VpnService + ForegroundService)"]
    CoreProc["libwmimoService.so (nativeLibraryDir 子进程)"]
    Tile["TileService (Quick Settings 磁贴)"]
    Widgets["WmimoStatus / Traffic / QuickSwitchWidgetProvider"]
    Updater["WmimoWidgetUpdater (SharedPreferences + HttpURLConnection)"]
    AutoRx["AutomationCommandReceiver (signature 级广播)"]

    DartUI <--> ChHelper --> MainAct
    DartUI <--> ChWidget --> MainAct
    MainAct -->|"startForegroundService (START/STOP/UPDATE)"| VpnSvc
    MainAct -->|"同步 snapshot / native_start_config"| Updater
    Tile -->|"canStartSilently -> ACTION_START_SILENT"| VpnSvc
    AutoRx -->|"CONNECT / DISCONNECT / RECONNECT"| VpnSvc
    Widgets -->|"goAsync() -> handleBroadcastActionAsync"| Updater
    Updater -->|"静默启停 / 模式切换 / 节点切换"| VpnSvc
    Updater <-->|"HTTP 127.0.0.1:controlPort (/configs, /proxies, /traffic)"| CoreProc
    VpnSvc -->|"ProcessBuilder 启动/看门狗守护"| CoreProc
    VpnSvc -->|"ACTION_NATIVE_WIDGET_SYNC"| MainAct
```

### 静默启动与状态反哺时序（Widget / Tile 独立于 Flutter UI）

```mermaid
sequenceDiagram
    participant User as 用户 (桌面微件 / 快捷磁贴)
    participant TileOrWidget as TileService / WmimoWidgetUpdater
    participant VpnSvc as WmimoVpnService
    participant Core as libwmimoService.so
    participant Prefs as SharedPreferences (wmimo_widget_prefs)
    participant Flutter as HomeWidgetService (Dart)

    User->>TileOrWidget: 点击连接 / 切换模式 / 切换节点
    TileOrWidget->>Prefs: 校验 widget_action_token 并读取 native_start_config
    alt 已授权且本地配置有效 (canStartSilently)
        TileOrWidget->>VpnSvc: startForegroundService(ACTION_START_SILENT)
        VpnSvc->>VpnSvc: startForegroundCompat(SPECIAL_USE)
        VpnSvc->>Core: ProcessBuilder("-d", workDir, "-f", configPath)
        loop 最长 15s 轮询
            VpnSvc->>Core: GET http://127.0.0.1:controlPort/version
        end
        VpnSvc->>Core: 应用离线 override_mode / override_node
        VpnSvc->>VpnSvc: Builder.establish() 建立 TUN 接口并启动看门狗
        VpnSvc->>Prefs: 更新 widget_snapshot & 广播 ACTION_NATIVE_WIDGET_SYNC
    else 未完成 VpnService 授权或无配置
        TileOrWidget->>Flutter: 拉起 MainActivity (wmimo://widget?action=connect&token=...)
    end
    Note over Flutter,Prefs: 当 Flutter UI 恢复或收到广播时
    Flutter->>Prefs: consumeNativeOverrides() 消费离线变更并刷新 UI
```

---

## 3. 核心源码文件映射表

| 文件路径 | 职责与模块说明 |
| :--- | :--- |
| [android/app/build.gradle.kts](../../../android/app/build.gradle.kts) | Gradle 构建配置：`compileSdk 35`、`minSdk 26`、`targetSdk 35`、`standard`/`fdroid` 风味、ABI split、SO 打包与签名配置 |
| [android/app/src/main/AndroidManifest.xml](../../../android/app/src/main/AndroidManifest.xml) | 权限声明、Android TV Leanback 特性、`wmimo://` / `clash://` Deep Link、`WmimoVpnService`、`TileService`、广播接收器与微件 Provider 注册 |
| [android/app/src/fdroid/AndroidManifest.xml](../../../android/app/src/fdroid/AndroidManifest.xml) | `fdroid` 风味叠加清单，使用 `tools:node="remove"` 移除 `REQUEST_INSTALL_PACKAGES` |
| [Application.kt](../../../android/app/src/main/kotlin/com/wmimo/app/Application.kt) | `MyApplication` 全局应用入口与单例持有 |
| [MainActivity.kt](../../../android/app/src/main/kotlin/com/wmimo/app/MainActivity.kt) | 注册 `com.wmimo.app/native_helper` 与 `com.wmimo.app/widget` 通道、权限请求、MIUI 权限页跳转、应用列表查询与图标提取、Deep Link 接管 |
| [WmimoVpnService.kt](../../../android/app/src/main/kotlin/com/wmimo/app/WmimoVpnService.kt) | 核心 `VpnService` 实现：前景通知管理、静默子进程启停、分应用白/黑名单构建、端口存活看门狗、`onRevoke` 清理 |
| [TileService.kt](../../../android/app/src/main/kotlin/com/wmimo/app/TileService.kt) | Android 7.0+ (`@RequiresApi(24)`) 快捷设置磁贴状态机（`ACTIVE`/`CONNECTING`/`INACTIVE`/`UNAVAILABLE`）与点击处理 |
| [AutomationCommandReceiver.kt](../../../android/app/src/main/kotlin/com/wmimo/app/AutomationCommandReceiver.kt) | 受 `signature` 权限保护的自动化广播接收器（`CONNECT`/`DISCONNECT`/`RECONNECT`） |
| [WmimoWidgetProviders.kt](../../../android/app/src/main/kotlin/com/wmimo/app/WmimoWidgetProviders.kt) | 3 个桌面微件入口：`WmimoStatusWidgetProvider`、`WmimoTrafficWidgetProvider`、`WmimoQuickSwitchWidgetProvider` |
| [WmimoWidgetUpdater.kt](../../../android/app/src/main/kotlin/com/wmimo/app/WmimoWidgetUpdater.kt) | 微件 `RemoteViews` 渲染、Token 校验、离线 Override 存储、直连 Mihomo REST API 与孤儿核心清理 |
| [home_widget_service.dart](../../../lib/app/utils/home_widget_service.dart) | Dart 侧微件协调服务：`HomeWidgetService`、快照序列化、节流推送、URI 校验与离线状态合并 |
| [perapp_android_screen.dart](../../../lib/screens/perapp_android_screen.dart) | 分应用代理 UI（`PerAppAndroidScreen`）：预设列表、手动添加包名、热更新同步 |
| [package_manager_android.dart](../../../lib/app/utils/package_manager_android.dart) | `PackageManagerAndroid`：封装应用列表权限检查、应用列表/图标原生查询与内存缓存 |
| [mobile_permission_helper.dart](../../../lib/app/utils/mobile_permission_helper.dart) | `MobilePermissionHelper`：统一封装 VPN、通知与电池优化白名单权限请求 |
| [build_mihomo_android.sh](../../../tool/build_mihomo_android.sh) | 使用 Android NDK Clang + Go 从源码交叉编译 `libwmimoService.so` 的脚本 |
| [prepare_fdroid_source.sh](../../../tool/prepare_fdroid_source.sh) | F-Droid 纯源码准备脚本：注入 FOSS 桩依赖、清理预编译二进制与签名密钥 |

---

## 4. 关键实现细节解析

### 4.1 构建配置、SO 打包与双风味隔离（`build.gradle.kts` & `AndroidManifest.xml`）

1. **NDK 与核心二进制释放**：
   - `android/app/build.gradle.kts` 指定 `compileSdkVersion = "android-35"`、`minSdk = 26`、`targetSdk = 35`、`ndkVersion = "28.2.13676358"`。
   - `packaging.jniLibs.useLegacyPackaging = true` 配合 `AndroidManifest.xml` 中 `<application android:extractNativeLibs="true">`，强制系统安装 APK 时将 `jniLibs/<abi>/libwmimoService.so` 解压至 `applicationInfo.nativeLibraryDir`。
   - `splits.abi` 启用分架构包（`armeabi-v7a`、`arm64-v8a`、`x86_64`）并同时生成 Universal APK（`isUniversalApk = true`）。
2. **F-Droid 纯源码风味隔离**：
   - 定义 `flavorDimensions += "distribution"`，包含 `standard` 与 `fdroid` 两个 `productFlavors`。
   - `isFdroidBuild` 通过 Gradle Task 名称、`-Pfdroid` 属性或环境变量 `FDROID_BUILD=true` 判定；开启时 `release` 与 `profile` 构建的 `signingConfig = null`，产出未签名 APK 供 F-Droid 服务端统一签名。
   - 禁用 `dependenciesInfo`（`includeInApk = false`、`includeInBundle = false`），避免注入 Google 加密依赖元数据块。
   - `android/app/src/fdroid/AndroidManifest.xml` 使用 `tools:node="remove"` 移除 `REQUEST_INSTALL_PACKAGES` 权限（包括 `<uses-permission-sdk-23>`）。

### 4.2 `MainActivity` 原生通道与 ROM 兼容性设计

`MainActivity` 注册了两个 `MethodChannel`：

1. **`com.wmimo.app/native_helper` 核心方法**：
   - **原生核心路径解析**：`getNativeLibraryDir` 与 `getNativeLibraryPath` 优先查找 `libwmimoService.so`，若不存在则扫描 `nativeLibraryDir` 下文件名包含 `wmimo`、`clash` 或 `mihomo` 的 `.so` 文件。
   - **Android TV 识别**：`isAndroidTv` 同时检查 `UiModeManager.currentModeType == UI_MODE_TYPE_TELEVISION`、`PackageManager.FEATURE_LEANBACK` 与 `!FEATURE_TOUCHSCREEN`，结果供 `SettingManager.detectAndroidTvPlatform()` 自动开启 TV 适配模式。
   - **应用列表权限与三段式读取（应对 MIUI / HyperOS 等国产 ROM 限制）**：
     - `hasAppListPermission` / `requestAppListPermission` 动态探测系统是否声明了 `com.android.permission.GET_INSTALLED_APPS`（`packageManager.getPermissionInfo(...)`），若存在则请求授权，并设置 `2500ms` 超时 Watchdog 防止某些 ROM 静默吞掉权限弹窗导致 Dart `Future` 永不返回。
     - `openAppSettings` 按优先级依次尝试打开 MIUI/HyperOS 的 `PermissionsEditorActivity`、`AppPermissionsEditorActivity`、通用 `miui.intent.action.APP_PERM_EDITOR`，最终回退至标准 `Settings.ACTION_APPLICATION_DETAILS_SETTINGS`。
     - `getInstalledAppList` 在后台线程执行（主线程附带 `4500ms` 超时保护）：
       1. 调用 `pm.getInstalledApplications(...)`（空结果时尝试 `MATCH_ALL`）；
       2. **始终合并** `pm.queryIntentActivities(Intent(ACTION_MAIN).addCategory(CATEGORY_LAUNCHER))`，确保在禁止读取完整包列表的 OEM 系统上至少能列出桌面可启动应用；
       3. 若合并条目仍 `< 5`，兜底调用 `pm.getInstalledPackages(...)`。
   - **VPN、通知、电池优化与系统语言同步**：实现 `checkVpnPermission` / `requestVpnPermission`、`checkNotificationPermission` / `requestNotificationPermission`（Android 13+ `POST_NOTIFICATIONS`）、`checkIgnoreBatteryOptimizations` / `requestIgnoreBatteryOptimizations`、`setAppLocale`（Android 13+ 同步 `LocaleManager.applicationLocales`）以及 `setExcludeFromRecents`。

2. **`com.wmimo.app/widget` 通道**：
   - 提供 `getWidgetToken`、`syncWidgetSnapshot`、`consumeNativeOverrides`、`getPendingWidgetAction`、`registerCorePid`、`saveNativeStartConfig`。
   - `MainActivity` 通过动态注册（Android 13+ 使用 `Context.RECEIVER_NOT_EXPORTED`）监听 `WmimoWidgetUpdater.ACTION_NATIVE_WIDGET_SYNC`，把原生层修改的模式/节点/VPN 状态实时通过 `widgetMethodChannel?.invokeMethod("onNativeStateChanged", payload)` 推回 Flutter。

### 4.3 `WmimoVpnService` 生命周期、静默启动与分应用代理

`WmimoVpnService` 在 `AndroidManifest.xml` 中声明为 `foregroundServiceType="specialUse"`（带 `PROPERTY_SPECIAL_USE_FGS_SUBTYPE = "VPN proxy connection"`）并设置 `android:stopWithTask="true"`：

1. **两种启动路径**：
   - **Flutter 主进程拉起 (`ACTION_START`)**：由 `FlutterVpnService.start()`（Dart 侧先通过 `Process.start` 启动 `libwmimoService.so` 并轮询 `http://127.0.0.1:$port/version` 就绪后）调用 `startVpnService`，`WmimoVpnService` 仅需构建 `VpnService.Builder` 并 `establish()`。
   - **原生静默启动 (`ACTION_START_SILENT`)**：当 Flutter 进程未存活时，由 `TileService`、`WmimoWidgetUpdater` 或 `AutomationCommandReceiver` 触发。前提是 `canStartSilently(context)` 为 `true`（已授予 VPN 权限、`native_start_config` 存在且配置文件非空、`resolveCoreExecutable` 可找到 `.so`）。服务立即执行 `startForegroundCompat(createNotification(connecting = true))`，随后在后台线程清理可能残留的旧核心/孤儿进程（读取 `/proc/$pid/cmdline` 校验后发送 `SIGTERM`），通过 `ProcessBuilder(coreExe.absolutePath, "-d", effectiveWorkDir, "-f", cfg.configPath)` 拉起核心，轮询 `/version` 最长 `15000ms` 后应用离线微件覆写（`/configs`、`PUT /proxies/...`）并建立 VPN 隧道。
2. **网络配置与分应用代理（`startVpn()`）**：
   - `Builder` 配置 `setSession("Wmimo")`、`setMtu(1500)`、`addAddress("172.19.0.1", 30)`、DNS `223.5.5.5` 与 `1.1.1.1`。
   - **Android 10+ 系统代理直连**：当 `applyHttpProxy && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q` 时调用 `builder.setHttpProxy(ProxyInfo.buildDirectProxy("127.0.0.1", mixedPort))`。
   - **分应用路由策略**：
     - `perAppEnable == false`：默认代理全部应用，仅调用 `builder.addDisallowedApplication(packageName)` 排除 Wmimo 自身，防止回环流量死锁。
     - `perAppEnable == true && perAppWhitelist == true`（白名单模式）：遍历 `perAppPackages` 调用 `addAllowedApplication(pkg)`。**关键防御**：若有效包数为 `0`（`allowedCount == 0`），显式设 `applyHttpProxy = false` 并排除自身，避免空白名单退化为代理所有应用。
     - `perAppEnable == true && perAppWhitelist == false`（黑名单模式）：排除自身及 `perAppPackages` 中所有包。
   - **分应用热更新**：`PerAppAndroidScreen._applyRulesLive()` 调用 `VPNService.updateAndroidPerApp()`，直接重新下发 `ACTION_START` 给 `WmimoVpnService`；`startVpn()` 重新 `builder.establish()` 生成新 `newInterface` 后关闭 `oldInterface`，**无需重启 Mihomo 核心进程即可无缝生效**。
3. **核心进程看门狗（`coreWatchdogRunnable`）**：
   - 建立 TUN 接口 `3000ms` 后启动心跳检测：每隔 `2500ms` 在子线程尝试 TCP 连接 `127.0.0.1:$mixedPort`（超时 `400ms`）。若连续两次（间隔 `1500ms`）探测失败，判定 Mihomo 核心异常退出并自动调用 `stopVpn()` 收尾，避免成为"无内核的假连接死隧道"。

### 4.4 桌面微件、状态快照与安全校验

1. **三种桌面微件**：
   - `WmimoStatusWidgetProvider`（`widget_status.xml`）：展示连接状态、当前节点/配置/延迟、上下行速率，支持直接点击切换 VPN 与循环切换出站模式（`rule` → `global` → `direct`）。
   - `WmimoTrafficWidgetProvider`（`widget_traffic.xml`）：展示实时速率、本次会话流量及套餐流量余量进度条。
   - `WmimoQuickSwitchWidgetProvider`（`widget_quick_switch.xml`）：支持 `rule`/`global`/`direct` 三选一按钮与最多 4 个快捷节点槽位（对应 Dart 侧推送的最多 6 个候选节点中的前 4 个）。
2. **令牌鉴权（Token Verification）**：
   - `WmimoWidgetUpdater.getOrCreateToken()` 使用 `SecureRandom` 生成 32 位十六进制随机字符串保存在 `wmimo_widget_prefs`（`KEY_TOKEN`）。
   - 所有广播 `PendingIntent` 与 `wmimo://widget?...` Deep Link 均携带 `token`；`handleBroadcastActionAsync` 与 Dart 侧 `HomeWidgetService.parseWidgetUri()` 会严格比对，防止外部应用伪造广播或 URI 恶意启停 VPN。
3. **离线 Override 双向同步机制**：
   - 当用户在 Flutter 退到后台或被系统杀掉时，通过微件/磁贴切换模式、节点或断开 VPN，`WmimoWidgetUpdater.recordNativeOverride()` 会将变更写入 `override_mode` / `override_node` / `override_vpn_stopped`。
   - 当 Flutter 恢复前台（`AppLifecycleState.resumed` -> `HomeWidgetService.syncFromNativeOnResume()`）或重连完成时，调用 `consumeNativeOverrides` 读取并清空这些增量，保证 UI 状态与原生核心状态一致。

---

## 5. 跨平台注意点、常见坑点与调试命令

### 常见坑点
1. **Android 10+ 无法在应用数据目录执行二进制**：Android 10 (`targetSdk >= 29`) 禁止从 `/data/data/<pkg>/files/` 执行 ELF 文件（`EACCES`）。必须保证核心位于 `jniLibs/<abi>/libwmimoService.so` 且 `extractNativeLibs="true"`，若修改构建脚本千万不可移除 `useLegacyPackaging = true`。
2. **VPN 启动时主进程孤儿核心冲突**：若主进程在后台被杀但子进程 `libwmimoService.so` 残留，端口会被占用。因此 Flutter 侧通过 `registerCorePid` 记录 PID 到 `SharedPreferences`，原生静默启动或停止时通过 `WmimoWidgetUpdater.terminateOrphanedCoreIfNeeded()` 读取 `/proc/$pid/cmdline` 校验关键字（`wmimo`/`clash`/`mihomo`）后发送 `SIGTERM`。
3. **MIUI / HyperOS 应用列表空白**：系统默认拦截非系统应用读取已安装应用列表，即使声明了 `QUERY_ALL_PACKAGES` 也会返回空或仅返回自身。此时 `MainActivity.getInstalledAppList` 会合并 `CATEGORY_LAUNCHER` 结果，UI 层也提供"预设常用应用"与"手动输入包名"作为兜底。
4. **F-Droid 构建合规**：构建 `fdroid` 风味前必须先运行 `tool/prepare_fdroid_source.sh` 替换 `flutter_js` 与 `app_installer` 桩并清除预编译二进制，再使用 `tool/build_mihomo_android.sh` 从上游源码编译 `.so`。

### 调试与验证命令

```bash
# 1. 下载全平台预编译 Mihomo 核心（开发调试 standard 风味）
dart run tool/download_all_cores.dart

# 2. 从 Mihomo 源码交叉编译 Android 核心（F-Droid / 自定义内核）
bash tool/build_mihomo_android.sh --mihomo-src /path/to/mihomo --abi arm64-v8a --version v1.19.34 --ndk "$ANDROID_NDK_HOME"

# 3. 构建分架构 Release APK（standard 风味）
flutter build apk --release --flavor standard --split-per-abi

# 4. 构建 F-Droid 纯源码风味 APK
flutter build apk --release --flavor fdroid --dart-define=FDROID=true --split-per-abi

# 5. 运行 F-Droid 元数据与组件合规测试
flutter test test/fdroid_metadata_test.dart

# 6. 通过 ADB 查看 VPN 服务与微件日志
adb logcat -s WmimoVpnService:* MainActivity:* VpnService:*

# 7. 通过 ADB 触发自动化广播测试（需使用相同签名包或 root/shell 权限）
adb shell am broadcast -a com.wmimo.app.action.CONNECT -n com.wmimo.app/.AutomationCommandReceiver
```
