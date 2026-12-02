# iOS 原生实现深度解析

## 1. 模块定位与边界

由于 iOS 沙盒机制严格禁止应用派生子进程（`fork` / `exec` / `Process.start`），Wmimo 在 iOS 平台无法像桌面端或 Android 那样直接拉起独立的可执行文件，而是完全基于苹果 **Network Extension** 与 **WidgetKit / AppIntents** 架构实现：

- **三进程沙盒协作模型**：
  1. **主应用 (`Runner` / `com.wmimo.app`)**：运行 Flutter UI，管理节点/订阅/分流配置，通过 `NETunnelProviderManager` 控制 VPN 隧道启停。
  2. **Packet Tunnel 扩展 (`wmimoService` / `com.wmimo.app.wmimoService`)**：独立的系统网络扩展进程，继承 `ExtensionProvider`（即 `NEPacketTunnelProvider` 子类），通过 FFI 直接链接由 Go 编译的静态库 `Libclash.xcframework` 运行 Mihomo 内核。
  3. **控制中心与桌面微件扩展 (`wmimoWidgetExtension` / `com.wmimo.app.wmimoWidget`)**：基于 iOS 16/17+ `AppIntents` 与 iOS 18+ `ControlWidget`，直接通过 `VpnServiceHandler` 操控 `NETunnelProviderManager` 启停隧道，并通过 HTTP 直连本地 Mihomo Controller 切换节点或模式。
- **跨进程共享容器**：三个 Target 共同绑定 App Group `group.com.wmimo.app`，共享配置快照（`widget_snapshot.json` + `UserDefaults`）、隧道运行配置（`config.json` / `service.json`）及离线状态覆盖标志。

> **边界说明**：`Libclash.xcframework` 通过 `gomobile bind` 将 Mihomo 核心封装为全架构静态库；Swift 侧 `LibVpnCore` 负责系统虚拟网卡（`NEPacketTunnelNetworkSettings`）、DNS/HTTP 代理接管及 `NEPacketTunnelProvider` 生命周期管理。

---

## 2. 架构与核心交互流程

```mermaid
flowchart TD
    subgraph MainApp["主应用进程 (com.wmimo.app)"]
        Flutter["Flutter Dart 层 (HomeWidgetService / VPNService)"]
        AppDel["AppDelegate & SceneDelegate"]
    end

    subgraph AppGroup["App Group 共享容器 (group.com.wmimo.app)"]
        CfgFile["config.json / service.json"]
        SnapFile["widget_snapshot.json & UserDefaults"]
    end

    subgraph TunnelExt["Packet Tunnel 扩展进程 (com.wmimo.app.wmimoService)"]
        PTP["PacketTunnelProvider : ExtensionProvider"]
        LibVpn["LibVpnCore (DefaultExtensionPlatform)"]
        LibClash["Libclash.xcframework (Go Mihomo 静态库)"]
    end

    subgraph WidgetExt["微件与控制中心扩展 (com.wmimo.app.wmimoWidget)"]
        Widgets["wmimoWidget / Traffic / QuickSwitch / wmimoWidgetControl"]
        Intents["ToggleVpnWidgetIntent / SwitchProxyNodeIntent / StartVPNServiceIntent"]
        VpnHandler["VpnServiceHandler (NETunnelProviderManager)"]
    end

    Flutter <-->|"com.wmimo.app/native_helper & /widget"| AppDel
    AppDel -->|"拷贝 config.json / 写入 snapshot"| AppGroup
    AppDel -->|"startVPNTunnel(options) / stopVPNTunnel()"| PTP
    PTP --> LibVpn
    LibVpn -->|"FFI @_silgen_name (LibclashStart/Stop)"| LibClash
    Widgets --> Intents --> VpnHandler
    VpnHandler -->|"读取 config.json 并控制隧道"| PTP
    Intents <-->|"读写快照 & override_*"| SnapFile
    Intents -->|"HTTP 127.0.0.1:controlPort (/configs, /proxies, /traffic)"| LibClash
    Widgets -->|"Link: wmimo://widget?action=switch-profile&token=..."| AppDel
```

### iOS Widget / 控制中心启停与状态同步时序

```mermaid
sequenceDiagram
    participant User as 用户 (桌面微件 / iOS 18 控制中心)
    participant Intent as ToggleVpnWidgetIntent / StartVPNServiceIntent
    participant Handler as VpnServiceHandler
    participant NE as NEPacketTunnelProvider (wmimoService)
    participant Store as WmimoWidgetStore (App Group)
    participant Flutter as AppDelegate / HomeWidgetService

    User->>Intent: 点击电源开关 (无需打开主 App)
    Intent->>Handler: getCurrentState()
    alt 当前未连接且存在 config.json / service.json
        Intent->>Store: 保存 transitioning = true 并 reloadAllTimelines()
        Intent->>Handler: start(timeoutInSeconds: 12)
        Handler->>NE: NETunnelProviderManager.startVPNTunnel(options)
        NE->>NE: setTunnelNetworkSettings(198.18.0.1, DNS, Proxy 127.0.0.1:mixedPort)
        NE->>NE: LibclashStart(homeDir, configPath)
        Handler-->>Intent: 轮询状态直到 .connected (上限 12s)
    else 当前已连接
        Intent->>Handler: stop() -> stopVPNTunnel()
        NE->>NE: LibclashStop()
    end
    Intent->>Store: recordNativeOverride(vpnStopped) + saveSnapshot()
    Intent->>Intent: WidgetCenter.reloadAllTimelines() & ControlCenter.reloadControls()
    Note over Flutter,Store: 主应用回到前台时
    Flutter->>Store: consumeNativeOverrides() 同步离线状态变化
```

---

## 3. 核心源码文件映射表

| 文件路径 | 职责与模块说明 |
| :--- | :--- |
| [ios/Runner/AppDelegate.swift](../../../ios/Runner/AppDelegate.swift) | 主应用入口：实现 `FlutterImplicitEngineDelegate`，注册 `com.wmimo.app/native_helper` 与 `com.wmimo.app/widget`，管理 `NETunnelProviderManager` 与 App Group 文件同步 |
| [ios/Runner/SceneDelegate.swift](../../../ios/Runner/SceneDelegate.swift) | `FlutterSceneDelegate` 子类：拦截冷启动（`willConnectTo`）与热唤醒（`openURLContexts`）的 `wmimo://widget` Deep Link 并转发至 `AppDelegate` |
| [ios/Runner/Info.plist](../../../ios/Runner/Info.plist) | 主应用配置：声明 `UIApplicationSceneManifest`、`wmimo`/`clash` URL Schemes、本地网络（`NSLocalNetworkUsageDescription`）及 Wi-Fi SSID/BSSID 定位权限描述 |
| [ios/Runner/Runner.entitlements](../../../ios/Runner/Runner.entitlements) | 主应用权限清单：`networkextension`（`packet-tunnel-provider`）、`application-groups`（`group.com.wmimo.app`）、iCloud 与 Keychain Access Groups |
| [PacketTunnelProvider.swift](../../../ios/wmimoService/PacketTunnelProvider.swift) | Network Extension 入口类，极简继承自 `LibVpnCore.ExtensionProvider` |
| [wmimoService.entitlements](../../../ios/wmimoService/wmimoService.entitlements) | VPN 扩展权限清单：`packet-tunnel-provider`、`group.com.wmimo.app`、`network.client` / `network.server` |
| [ExtensionProvider.swift](../../../bind/apple/LibVpnCore/ExtensionProvider.swift) | `NEPacketTunnelProvider` 核心基类：读取 `options`/`providerConfiguration`，调用 `LibclashStart`/`LibclashStop`，维持 `packetFlow.readPackets` 循环与流量定时器 |
| [ExtensionPlatformInterface.swift](../../../bind/apple/LibVpnCore/ExtensionPlatformInterface.swift) | `DefaultExtensionPlatform`：配置 `NEPacketTunnelNetworkSettings`（隧道地址 `198.18.0.1`、DNS、本地 HTTP/HTTPS 代理与私有网段绕过列表） |
| [LibVpnCore.swift](../../../bind/apple/LibVpnCore/LibVpnCore.swift) | 隧道状态枚举（`LibVpnCoreState`）与代理回调定义（`LibVpnCoreDelegate`） |
| [AppIntent.swift](../../../ios/wmimoWidget/AppIntent.swift) | 数据模型 `WmimoWidgetSnapshot`、10 语言内置微件字典 `WmimoWidgetBuiltInI18n`、共享读写 `WmimoWidgetStore` 及 5 个 iOS 17+ `AppIntent` |
| [VpnServiceHandler.swift](../../../ios/wmimoWidget/VpnServiceHandler.swift) | 微件进程独立的 `NETunnelProviderManager` 控制器，负责查找 App Group 中的 `config.json`/`service.json` 并执行异步启停 |
| [wmimoWidget.swift](../../../ios/wmimoWidget/wmimoWidget.swift) | 三套桌面微件 SwiftUI 视图与 `TimelineProvider`（`wmimoWidget`、`WmimoTrafficWidget`、`WmimoQuickSwitchWidget`） |
| [wmimoWidgetControl.swift](../../../ios/wmimoWidget/wmimoWidgetControl.swift) | iOS 18+ 控制中心开关组件（`ControlWidget` / `ControlWidgetToggle` / `SetValueIntent`） |
| [wmimoWidgetBundle.swift](../../../ios/wmimoWidget/wmimoWidgetBundle.swift) | WidgetKit `@main` 入口，统一暴露控制中心组件与 3 个桌面微件 |
| [wmimoWidgetExtension.entitlements](../../../ios/wmimoWidgetExtension.entitlements) | 微件扩展权限清单：绑定 `group.com.wmimo.app` |
| [libclash.go](../../../tool/apple_bridge/libclash.go) | Go 语言 Mihomo 桥接导出：`LibclashStart`、`LibclashStop`、`LibclashIsRunning`、`LibclashGetTraffic` |
| [build_apple_core.sh](../../../tool/build_apple_core.sh) | 使用 `gomobile bind` 编译全平台 `bind/apple/Libclash.xcframework` |
| [package_ios.sh](../../../tool/package_ios.sh) | 打包 `Runner.app`（含 `wmimoService.appex` 与 `wmimoWidgetExtension.appex`）为免签名 `.ipa`，适配 TrollStore / Sideload |

---

## 4. 关键实现细节解析

### 4.1 `AppDelegate.swift` 与双场景 Deep Link 接管

1. **UIScene 兼容与 Implicit Engine**：
   - `AppDelegate` 同时实现 `FlutterAppDelegate` 与 `FlutterImplicitEngineDelegate`。在 `didInitializeImplicitFlutterEngine` 中通过 `engineBridge.pluginRegistry.registrar(forPlugin: "WmimoNativeHelper")` 绑定两个 `MethodChannel`，兼容 iOS 13+ 基于 `SceneDelegate` 的生命周期。
   - `SceneDelegate` 在冷启动（`scene(_:willConnectTo:options:)`）与热启动（`scene(_:openURLContexts:)`）中捕获 `wmimo://widget?...` URL 并转交 `AppDelegate.sharedInstance?.handleIncomingWidgetUrl(...)`。
2. **`com.wmimo.app/native_helper` 关键流程**：
   - `checkVpnPermission` / `requestVpnPermission`：调用 `NETunnelProviderManager.loadAllFromPreferences`，按 `providerBundleIdentifier == "com.wmimo.app.wmimoService"` 匹配或新建配置，设置 `localizedDescription = "Wmimo"`、`isEnabled = true` 并调用 `saveToPreferences`。
   - `startVpnService`：
     1. 接收 Dart 传来的 `mixedPort`（默认 `7890`）与 `configPath`；
     2. 将 `configPath` 复制到 App Group 容器根目录下的 `config.json`，并将路径同时写入 `NETunnelProviderProtocol.providerConfiguration["sharedConfigPath"]` 与 `startVPNTunnel(options:)` 的 `startOptions`；
     3. 保存并重新 `loadFromPreferences` 后调用 `manager.connection.startVPNTunnel(options: startOptions)`，并清除 `override_vpn_stopped` 标志；
     4. 在 iOS 18+ 上触发 `ControlCenter.shared.reloadAllControls()` 刷新控制中心开关状态。
3. **`com.wmimo.app/widget` 双写与刷新节流**：
   - `syncWidgetSnapshot` 同时将快照 JSON 写入 `UserDefaults(suiteName: "group.com.wmimo.app")` 的 `"widget_snapshot"` 键，以及 App Group 目录下的 `widget_snapshot.json`（使用 `.atomic` 原子写入，规避 `UserDefaults` 跨进程同步偶发延迟）。
   - `WidgetCenter.shared.reloadAllTimelines()` 与 `ControlCenter.shared.reloadAllControls()` 在非 `forceReload` 时具有 **`15.0s` 冷却节流**，避免高频流量推送耗尽系统 WidgetKit 刷新预算（Timeline Budget）。

### 4.2 `wmimoService`（`ExtensionProvider`）与 `Libclash.xcframework`

1. **Go 桥接层（`tool/apple_bridge/libclash.go`）**：
   - 导出 4 个线程安全（`sync.Mutex` + `atomic.Bool`）函数：
     - `LibclashStart(homeDir, configPath string) string`：创建 `homeDir`，设置 `constant.SetHomeDir` / `constant.SetConfig`，调用 `executor.ParseWithPath` 与 `executor.ApplyConfig(cfg, true)` 启动内核。
     - `LibclashStop()`：调用 `executor.Shutdown()` 优雅关闭。
     - `LibclashIsRunning() bool` 与 `LibclashGetTraffic(up, down *int64)`。
   - `tool/build_apple_core.sh` 通过 `gomobile bind -target=ios,iossimulator,macos -bundleid=com.wmimo.app.libclash -ldflags="-s -w"` 生成包含 `ios-arm64`、`ios-arm64_x86_64-simulator` 与 `macos-arm64_x86_64` 的 `Libclash.xcframework`。
2. **Swift Tunnel 实现（`ExtensionProvider.swift`）**：
   - 通过 `@_silgen_name` 直接绑定 C/Go 符号，避免额外的 Objective-C 包装层开销。
   - `startTunnel(options:completionHandler:)` 按优先级 `options` → `providerConfiguration` → App Group 默认 `config.json` 解析 `mixedPort` 与 `configPath`，将 `homeDir` 设为 App Group 容器目录（保证 GeoIP/GeoSite/缓存文件可跨进程访问）。
   - 通过 `DefaultExtensionPlatform` 构造 `NEPacketTunnelNetworkSettings`：
     - 隧道虚拟地址 `198.18.0.1`（掩码 `255.255.0.0`），默认路由 `NEIPv4Route.default()`，MTU `1500`；
     - DNS 服务器设为 `["198.18.0.2", "1.1.1.1", "8.8.8.8"]`，`matchDomains = [""]` 接管全域名解析；
     - `NEProxySettings` 将 `httpServer` / `httpsServer` 指向 `127.0.0.1:mixedPort`，并配置绕过列表（`localhost`、`127.0.0.1`、`192.168.0.0/16`、`10.0.0.0/8`、`172.16.0.0/12`、`*.local`）。
   - 调用 `setTunnelNetworkSettings` 成功后执行 `LibclashStart`，并启动 `packetFlow.readPackets` 递归读取循环及 `1.0s` 定时器轮询流量。

### 4.3 `wmimoWidget` 与控制中心交互机制

1. **存储与多语言兜底（`AppIntent.swift`）**：
   - `WmimoWidgetStore.loadSnapshot()` 同时读取 `UserDefaults` 与 `widget_snapshot.json`，通过比较 `updatedAt` 时间戳**自动选用最新一份数据**。
   - 内置 `WmimoWidgetBuiltInI18n` 映射表（支持 `zh-Hans`、`zh-Hant`、`ja`、`ko`、`ru`、`es`、`de`、`ar`、`fa` 及英文 fallback），确保在主应用从未向小组件推送过数据时，小组件仍能依据 `Locale.preferredLanguages` 显示正确的本地化文案。
2. **5 个原生 `AppIntent`（iOS 17+ / 18+）**：
   - `ToggleVpnWidgetIntent`（`authenticationPolicy = .requiresAuthentication`，锁屏需解锁验证）：调用 `VpnServiceHandler.shared.start(timeoutInSeconds: 12)` 或 `stop()`，更新快照并记录 `override_vpn_stopped`。
   - `RefreshWmimoWidgetIntent`：通过 `URLSession.shared` 请求 `http://127.0.0.1:controlPort` 的 `/connections`、`/traffic`（单行流读取）、`/configs`、`/proxies/{group}` 刷新实时流量、模式与当前节点延迟。
   - `CycleOutboundModeIntent` / `SetOutboundModeIntent`：若 VPN 已连接则 `PATCH /configs`，随后记录 `override_mode`。
   - `SwitchProxyNodeIntent`：向 `/proxies/{encodedGroup}` 及 `GLOBAL` 发送 `PUT`，更新选中节点与延迟并记录 `override_node`。
   - `StartVPNServiceIntent`（`SetValueIntent`）：专供 iOS 18+ `wmimoWidgetControl`（`ControlWidgetToggle`）使用。
3. **配置切换跳转（`Link`）**：
   - `WmimoQuickSwitchWidgetView` 在 `.systemLarge` 尺寸下提供最多 3 个配置文件快速切换标签；由于切换完整订阅配置需重新解析 YAML 与生成补丁，不能在微件有限内存中完成，因此通过 `Link` 构造带 `actionToken` 的 Deep Link（`wmimo://widget?action=switch-profile&profileId=...&token=...`）唤醒主应用执行。

---

## 5. 跨平台注意点、常见坑点与调试命令

### 常见坑点
1. **Network Extension 50 MB 内存硬限制**：iOS 系统对 `NEPacketTunnelProvider` 进程施加严格的内存上限（约 50 MB），超过会被系统直接 Jetsam 强杀。因此配置中应避免加载过大的冗余规则集，且 `GeoSite` / `GeoIP` / `ASN` 解析应优先依赖 Mihomo 内置按需查找机制，切勿在扩展进程中缓存完整节点列表 UI 数据。
2. **App Group 一致性与签名配置**：真机构建时，`Runner`、`wmimoService`、`wmimoWidgetExtension` 三个 Target 的 Provisioning Profile 必须全部包含相同的 App Group（`group.com.wmimo.app`），否则 `containerURL(forSecurityApplicationGroupIdentifier:)` 返回 `nil`，导致隧道找不到 `config.json`。
3. **Widget 刷新预算耗尽与状态漂移**：iOS 对 `WidgetCenter.reloadAllTimelines()` 有每日次数限制；同时 `ExtensionProvider` 不能随意高频写磁盘。Wmimo 通过 `AppDelegate` 中的 `15.0s` 节流窗口 + 微件主动点击 `RefreshWmimoWidgetIntent` 拉取实时状态来平衡功耗与实时性。
4. **Xcode 16 / Swift 6 插件兼容问题**：部分第三方插件（如 `WebAuthenticationSession.swift`）在 Xcode 16 下会出现 `@objc` 协议一致性编译报错，CI 与本地构建前需运行 `bash tool/patch_macos_deps.sh`。

### 调试与验证命令

```bash
# 1. 重新编译 Go Mihomo XCFramework（需 macOS + Xcode + Go + gomobile）
bash tool/build_apple_core.sh

# 2. 修补第三方 Apple 插件在 Xcode 16 / Swift 6 下的编译兼容性
bash tool/patch_macos_deps.sh

# 3. 构建无签名 iOS App 并打包为 TrollStore / Sideload 兼容 IPA
flutter config --no-enable-swift-package-manager
flutter build ios --release --no-codesign
bash tool/package_ios.sh

# 4. 检查生成的 IPA 中是否包含必需的两个系统扩展
unzip -l dist/Wmimo-iOS-universal-*.ipa | grep -E "wmimoService\.appex|wmimoWidgetExtension\.appex"

# 5. 在 macOS 宿主机查看连接真机的 Network Extension 与 Widget 实时日志
log stream --device --predicate 'subsystem BEGINSWITH "com.wmimo.app"' --style compact
```
