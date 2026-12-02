# macOS 原生实现深度解析

## 1. 模块定位与边界

macOS 原生层负责为桌面端 Flutter 应用提供菜单栏/Dock 生命周期控制、App Group 容器定位、SUID（`4755`）特权授权、`networksetup` 系统代理管理、用户级 `LaunchAgent` 开机自启以及 Universal Binary 打包分发能力：

- **原生窗口与 Dock 驻留（`AppDelegate` & `MainFlutterWindow`）**：关闭主窗口时不退出进程（`applicationShouldTerminateAfterLastWindowClosed -> false`），点击 Dock 图标时恢复隐藏窗口，并通过 `com.wmimo.app/native_helper` 动态切换 `NSApp.setActivationPolicy(.accessory / .regular)` 实现"仅驻留顶部菜单栏、隐藏 Dock 图标"。
- **混合代理与 TUN 权限模型**：
  - **系统代理模式**：通过 `/usr/sbin/networksetup` 遍历所有启用的网络服务接口，普通用户权限即可管理 HTTP / HTTPS / SOCKS5 与绕过域名。
  - **TUN 模式**：Mihomo 核心在 macOS 下创建 `utun` 虚拟网卡需 `root`（UID 0）特权。Wmimo 采用**一次性 SUID 提权方案**：通过 `osascript`（支持 Touch ID 与系统管理员弹窗）或 `sudo -S` 为 `wmimoService` 设置 `chown root:admin` 与 `chmod 4755`，此后即可免密运行 TUN 模式。
- **沙盒外安全运行与开机自启**：`Runner.entitlements` 显式关闭 App Sandbox（`com.apple.security.app-sandbox = false`），开机自启由 `DesktopAutoStartManager` 直接管理 `~/Library/LaunchAgents/com.wmimo.app.autostart.plist`，并检测 Gatekeeper **App Translocation** 隔离路径。

> **边界说明**：与 iOS 不同，macOS 版 Wmimo 以非沙盒桌面 App 形态分发（`.dmg` 与 `.zip`），直接派生嵌入式核心 `Contents/MacOS/wmimoService` 子进程；无需经过 App Store Network Extension 审核流程，但需注意 `/Volumes/` 只读挂载运行与 Gatekeeper 隔离问题。

---

## 2. 架构与核心交互流程

```mermaid
flowchart TD
    Dart["Flutter Dart 层 (main.dart / VPNService / DesktopAutoStartManager)"]
    ChHelper["MethodChannel: com.wmimo.app/native_helper"]
    AppDel["macos/Runner/AppDelegate.swift"]
    Tray["tray_manager (顶部状态栏图标 + 实时网速标题)"]
    Core["Wmimo.app/Contents/MacOS/wmimoService (Universal Binary)"]
    Auth["osascript (Touch ID / 管理员授权) & sudo -S"]
    NetSetup["networksetup (Wi-Fi / Ethernet 系统代理)"]
    LaunchAgent["~/Library/LaunchAgents/com.wmimo.app.autostart.plist"]

    Dart <--> ChHelper --> AppDel
    AppDel -->|"hideDockIcon -> .accessory / .regular"| AppDel
    Dart -->|"isTemplate=true + setTitle(网速)"| Tray
    Dart -->|"stat -f '%u %p' 检查 SUID"| Core
    Dart -->|"未授权时触发 chown root:admin && chmod 4755"| Auth --> Core
    Dart -->|"启用/关闭全局代理"| NetSetup
    Dart -->|"读写 LaunchAgent plist"| LaunchAgent
```

### macOS TUN 模式 SUID 授权与启动时序

```mermaid
sequenceDiagram
    participant User as 用户
    participant UI as HomeScreenWidgets (Dart)
    participant Svc as FlutterVpnService
    participant OS as osascript / sudo
    participant Bin as Contents/MacOS/wmimoService

    User->>UI: 开启 TUN 模式并点击连接
    UI->>Svc: isServiceAuthorized(servicePath)
    Svc->>Bin: stat -f "%u %p" / ls -l 检查是否为 root 且含 4755/4750
    alt 尚未授予 SUID 权限
        UI->>Svc: authorizeService(servicePath, "")
        Svc->>OS: osascript -e 'do shell script "chown root:admin ... && chmod 4755 ..." with administrator privileges' (env: WMIMO_SERVICE_PATH)
        OS-->>User: 弹出 macOS 原生认证框 (Touch ID / 管理员密码)
        User-->>OS: 授权确认
        alt 原生弹窗取消或失败
            UI-->>User: 弹出输入密码框 -> authorizeService(servicePath, password) -> sudo -S -k
        end
    end
    UI->>Svc: VPNService.start() -> Process.start(wmimoService)
    Bin->>Bin: 以 Effective UID 0 创建 utun 设备并接管流量
```

---

## 3. 核心源码文件映射表

| 文件路径 | 职责与模块说明 |
| :--- | :--- |
| [macos/Runner/AppDelegate.swift](../../../macos/Runner/AppDelegate.swift) | macOS 原生应用代理：关闭窗口保持后台、Dock 点击恢复、注册 `com.wmimo.app/native_helper`（`getAppGroupDirectory`、`hideDockIcon`） |
| [macos/Runner/MainFlutterWindow.swift](../../../macos/Runner/MainFlutterWindow.swift) | 设置主窗口初始尺寸（`400 x 700`）并注册 Flutter 插件 |
| [macos/Runner/Info.plist](../../../macos/Runner/Info.plist) | 声明 `clash://` / `wmimo://` URL Schemes、本地网络与 9 种语言本地化 |
| [macos/Runner/Runner.entitlements](../../../macos/Runner/Runner.entitlements) | 关闭 App Sandbox，允许 JIT、未签名可执行内存与网络客户端/服务端访问 |
| [macos/Runner/Configs/AppInfo.xcconfig](../../../macos/Runner/Configs/AppInfo.xcconfig) | 定义 `PRODUCT_NAME = wmimo` 与 `PRODUCT_BUNDLE_IDENTIFIER = com.wmimo.app` |
| [desktop_autostart_manager.dart](../../../lib/app/utils/desktop_autostart_manager.dart) | `DesktopAutoStartManager`：生成/校验/删除 `~/Library/LaunchAgents/com.wmimo.app.autostart.plist`、检测 `/AppTranslocation/` |
| [vpn_service.dart](../../../third_party/libclash_vpn_service/lib/vpn_service.dart) | `FlutterVpnService`：SUID 状态检查、AppleScript/`sudo` 提权、`networksetup` 代理配置与隐藏 Dock 通道调用 |
| [path_utils.dart](../../../lib/app/utils/path_utils.dart) | `PathUtils`：定位 `Contents/MacOS/wmimoService` 与 `App.framework/Resources` 资源路径 |
| [main.dart](../../../lib/main.dart) | `/Volumes/` 只读 DMG 运行拦截、菜单栏实时流量标题更新（`trayManager.setTitle`）与 Template 图标渲染 |
| [home_screen_widgets.dart](../../../lib/screens/home_screen_widgets.dart) | 连接前 TUN SUID 授权调度与密码兜底弹窗逻辑 |
| [tool/package_macos.sh](../../../tool/package_macos.sh) | 原生打包脚本：`lipo` 合成 Universal 核心、`xattr -cr`、`codesign` ad-hoc 签名、`ditto` 便携 Zip 与 `hdiutil` DMG 生成 |
| [tool/patch_macos_deps.sh](../../../tool/patch_macos_deps.sh) | 修补第三方插件（`WebAuthenticationSession.swift`）在 Xcode 16 / Swift 6 下的 `@objc` 编译错误 |

---

## 4. 关键实现细节解析

### 4.1 `AppDelegate.swift` 与窗口/Dock 状态管理

1. **后台菜单栏驻留与窗口唤醒**：
   - `applicationShouldTerminateAfterLastWindowClosed` 返回 `false`，避免用户关闭窗口时终止代理核心。
   - `applicationShouldHandleReopen(_:hasVisibleWindows:)` 在用户点击 Dock 图标且当前无可见窗口（`!flag`）时，遍历 `sender.windows` 调用 `setIsVisible(true)`、`makeKeyAndOrderFront(self)` 与 `NSApp.activate(ignoringOtherApps: true)` 恢复主界面。
2. **原生 MethodChannel（`com.wmimo.app/native_helper`）**：
   - `hideDockIcon`：接收 `hide: Bool`，分别调用 `NSApp.setActivationPolicy(.accessory)`（隐藏 Dock 图标与顶部菜单栏，仅保留状态栏托盘图标）或 `NSApp.setActivationPolicy(.regular)`（恢复标准应用形态）。
   - `getAppGroupDirectory`：查询 `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.wmimo.app")` 返回共享容器路径（若无签名容器回退由 `PathUtils.profileDirNonPortable()` 接管至 `Application Support`）。

### 4.2 TUN 模式 SUID 授权与防命令注入设计

在 `third_party/libclash_vpn_service/lib/vpn_service.dart` 中：

1. **授权状态探测（`isServiceAuthorized`）**：
   - 优先执行 `stat -f '%u %p' <path>`，检查文件所有者 UID 是否为 `0`（root）且权限模式包含 `4755` / `4750`（或八进制前缀 `104` / `4`）。
   - 同时以 `ls -l <path>` 检查输出包含 `root` 且权限位包含 `rws` / `r-s` 作为双重保险。
2. **安全提权执行（`authorizeService`）**：
   - **无密码（触发 Touch ID / 系统密码框）**：使用 `osascript` 执行 AppleScript：
     ```applescript
     do shell script "chown root:admin " & quoted form of (system attribute "WMIMO_SERVICE_PATH") & " && chmod 4755 " & quoted form of (system attribute "WMIMO_SERVICE_PATH") with administrator privileges
     ```
     **安全设计**：可执行文件路径通过环境变量 `WMIMO_SERVICE_PATH` 传入并由 AppleScript `quoted form of` 转义，避免任何路径特殊字符导致的 Shell 命令注入。
   - **密码输入兜底（`_runWithSudo`）**：若原生弹窗被取消或失败，`home_screen_widgets.dart` 会弹出应用内密码框并调用 `sudo -S -k <executable> ...`，将密码通过 `stdin` 管道写入而非拼接在命令行参数或 `sh -c` 中，防止密码泄露至进程列表（`ps aux`）或引发命令注入。

### 4.3 `LaunchAgents` 开机自启与 App Translocation 防护

`DesktopAutoStartManager`（[desktop_autostart_manager.dart](../../../lib/app/utils/desktop_autostart_manager.dart)）完全替代了受限的通用插件，直接管理 macOS 用户级 `LaunchAgent`：

1. **路径与隔离检测**：
   - 目标文件路径固定为 `~/Library/LaunchAgents/com.wmimo.app.autostart.plist`，同时在启用/禁用时自动清理历史遗留文件（`Wmimo.plist`、`wmimo.plist` 等）。
   - **App Translocation 检查**：若 `Platform.resolvedExecutable` 或 `.app` 包路径包含 `/AppTranslocation/`（Gatekeeper 对直接从下载目录未拖动安装的应用施加的随机只读挂载路径），`enableMacOS` 将拒绝写入并提示用户先将 `Wmimo.app` 拖入 `/Applications` 文件夹；同样，`lib/main.dart` 也会拦截从 `/Volumes/`（直接打开 DMG 挂载镜像）直接运行。
2. **Plist 启动规范（`buildMacOSPlistContent`）**：
   - 自动向上追溯定位 `.app` Bundle 根目录，生成 `/usr/bin/open -g -a <bundlePath> --args --launch_startup`（`-g` 参数保证开机静默后台启动而不抢占焦点），并设置：
     - `AssociatedBundleIdentifiers` = `com.wmimo.app`（供 macOS 13+ 系统设置「登录项」正确识别归属应用图标与名称）；
     - `RunAtLoad = true`、`KeepAlive = false`、`LimitLoadToSessionType = Aqua`、`ProcessType = Interactive`。
   - 禁用时除删除 `.plist` 外，还会执行 `launchctl remove com.wmimo.app.autostart` 清理当前会话中的已加载任务。
   - 应用每次启动会调用 `DesktopAutoStartManager.syncIfEnabled()`：若用户将 `Wmimo.app` 从其他目录移动到了 `/Applications`，自动更新 `.plist` 内的路径指向。

### 4.4 `networksetup` 系统代理与菜单栏实时流量

- **系统代理（`_getMacNetworkServices` & `setSystemProxy`）**：
  - 执行 `networksetup -listallnetworkservices`，过滤掉首行提示语和以 `*` 开头的禁用网卡（保留 `Wi-Fi`、`Ethernet`、USB 网卡等有效服务，无匹配时兜底 `['Wi-Fi', 'Ethernet']`）。
  - 为每个活动网络服务依次设置 `-setwebproxy`、`-setsecurewebproxy`、`-setsocksfirewallproxy`、`-setproxybypassdomains` 并开启状态（关闭时执行 `-set...state off`）。
- **状态栏渲染（`lib/main.dart`）**：
  - macOS 状态栏支持自适应浅色/深色菜单栏外观，因此 `trayManager.setIcon(..., isTemplate: true)` 启用模板图标模式。
  - 若开启 `showTrayTraffic`，`MyAppState._onTrafficChanged()` 会把上传/下载速率通过 `trayManager.setTitle("$traffic $speed")` 直接渲染在菜单栏图标右侧。

### 4.5 Universal Binary 打包流程（`tool/package_macos.sh`）

1. **核心合成与嵌入**：检查 `bind/macos/core/wmimoService`，若同时存在 `wmimoService_arm64` 与 `wmimoService_amd64` 则调用 `lipo -create` 合成 Universal Binary 并写入 `Wmimo.app/Contents/MacOS/wmimoService`（权限 `755`）。
2. **清理属性与 ad-hoc 签名**：执行 `xattr -cr` 清除隔离扩展属性，按 `Frameworks` → `MacOS/*`（附加 `Runner.entitlements`）→ `.app` 的顺序由内而外执行 `codesign --force --sign -` 签名，确保在 Apple Silicon（强制要求有效签名哪怕是 ad-hoc 才能执行）上正常启动。
3. **双格式输出**：
   - 使用 `ditto -c -k --keepParent` 生成 `dist/Wmimo-macOS-<arch>-<tag>.zip`（`ditto` 可完整保留符号链接与可执行/SUID 属性）；
   - 使用 `hdiutil create -volname "Wmimo" -format UDZO -fs HFS+` 创建带 `/Applications` 软链接的拖拽安装包 `.dmg`（内置最多 5 次重试机制应对 CI 环境下 `hdiutil` 偶发资源忙报错）。

---

## 5. 跨平台注意点、常见坑点与调试命令

### 常见坑点
1. **在 DMG 中或下载目录直接双击运行**：
   - 在 `/Volumes/Wmimo/` 只读卷直接运行时，代码拦截并提示移动至「应用程序」；若在 `~/Downloads` 未移动运行触发 Gatekeeper App Translocation（路径含 `/AppTranslocation/`），会导致 SUID 路径失效且无法注册登录自启项。
2. **SUID 权限在应用覆盖更新后丢失**：
   - 使用新版本 `.dmg` 拖入 `/Applications` 覆盖安装，或重签名 `Wmimo.app` 后，新写入的 `wmimoService` 所有者会恢复为当前用户、SUID 位清零；下次开启 TUN 时需重新弹出一次 Touch ID / 密码授权。
3. **Xcode 16 / Swift 6 构建失败**：
   - `.github/workflows/release.yml` 与本地构建 macOS 时，需先执行 `flutter config --no-enable-swift-package-manager` 与 `bash tool/patch_macos_deps.sh`，并在无开发者证书时传入 `CODE_SIGNING_REQUIRED="NO" CODE_SIGN_IDENTITY="-"`。
4. **macOS 13+ 登录项开关拦截**：
   - Ventura 及以上版本中，向 `~/Library/LaunchAgents/` 写入 `.plist` 后系统可能弹出“已添加后台项目”通知；若用户曾手动在「系统设置 → 通用 → 登录项」禁用 Wmimo，`DesktopAutoStartManager.openSystemAutostartSettings()` 会直接唤起 `x-apple.systempreferences:com.apple.LoginItems-Settings.extension` 方便重新开启。

### 调试与验证命令

```bash
# 1. 下载 macOS 双架构核心并修补 Xcode 16 插件兼容性
dart run tool/download_all_cores.dart
bash tool/patch_macos_deps.sh

# 2. 构建 Release 并打包 DMG + Portable Zip
flutter build macos --release
bash tool/package_macos.sh

# 3. 检查应用与核心是否为 Universal (arm64 + x86_64) 架构
file build/macos/Build/Products/Release/Wmimo.app/Contents/MacOS/Wmimo
file build/macos/Build/Products/Release/Wmimo.app/Contents/MacOS/wmimoService

# 4. 验证核心 SUID 授权标志位（预期为 root:admin 且权限为 -rwsr-xr-x / 4755）
stat -f '%u:%g %p %N' /Applications/Wmimo.app/Contents/MacOS/wmimoService
ls -la /Applications/Wmimo.app/Contents/MacOS/wmimoService

# 5. 检查当前系统网络代理与 LaunchAgent 状态
networksetup -getwebproxy "Wi-Fi"
cat ~/Library/LaunchAgents/com.wmimo.app.autostart.plist
launchctl list | grep wmimo
```
