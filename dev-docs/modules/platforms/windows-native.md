# Windows 原生实现深度解析

## 1. 模块定位与边界

Windows 原生层围绕 Win32 桌面壳（`windows/runner/`）、Win32 API / 注册表交互、Wintun 虚拟网卡驱动、UWP 回环隔离工具以及 Inno Setup 安装器构建而成，承担以下职责：

- **Win32 窗口宿主与暗黑主题同步**：`Win32Window` / `FlutterWindow` 负责创建支持 `PerMonitorV2` DPI 缩放的顶层窗口，动态调用 `dwmapi.dll` 与 `uxtheme.dll` 未公开序号接口实现标题栏与右键菜单（含系统托盘菜单）的沉浸式深色模式，并通过 `WM_COPYDATA` 放行支持单实例唤醒与 URL Scheme 参数转发。
- **系统集成与权限辅助**：在 Dart 侧结合 `win32` FFI、`reg`、`netsh` 与 `CheckNetIsolation.exe`，实现：
  - 系统版本精确探测（`ntdll.dll!RtlGetVersion`）；
  - 系统代理即时生效（写入 `HKCU\...\Internet Settings` 并调用 `wininet.dll!InternetSetOptionW` 广播刷新）；
  - 绿色便携模式检测（`portable/` 目录自动隔离配置与禁用自更新）；
  - UWP 应用本地回环豁免管理（`UwpLoopbackHelper`）；
  - 注册表开机自启（`HKCU\...\Run`）与 Windows 防火墙规则放行。
- **多架构分发打包**：支持 `x64` 与 `arm64` 的绿色便携 `.zip` 与 Inno Setup 安装包（`.exe`），支持无管理员权限按当前用户安装并自动向应用传递安装语言偏好。

> **边界说明**：Windows 下 Mihomo 核心作为独立可执行文件 `wmimoService.exe` 运行；系统代理模式无需管理员权限，而开启 TUN 模式需要通过 `wintun.dll` 创建虚拟网卡，通常需要以管理员权限启动（或提前放行）。

---

## 2. 架构与核心交互流程

```mermaid
flowchart TD
    Dart["Flutter Dart 层 (main.dart / PathUtils / VPNService / NativeThemeHelper)"]
    ThemeCh["MethodChannel: wmimo/native_theme"]
    WinMain["wWinMain & FlutterWindow (Win32Window)"]
    DWM["dwmapi.dll & uxtheme.dll (标题栏与托盘菜单暗黑模式)"]
    Reg["Windows Registry (HKCU Run / Internet Settings / Software\\Wmimo)"]
    WinINet["wininet.dll (InternetSetOptionW 刷新代理)"]
    Core["wmimoService.exe + wintun.dll"]
    UWP["CheckNetIsolation.exe & AppContainer Mappings"]

    Dart <--> ThemeCh --> WinMain
    WinMain --> DWM
    Dart -->|"RtlGetVersion (FFI)"| WinMain
    Dart -->|"reg add/query"| Reg
    Dart -->|"FFI 广播变更 (39, 37)"| WinINet
    Dart -->|"Process.start + taskkill"| Core
    Dart -->|"UwpLoopbackHelper"| UWP
```

### Windows 启动校验、便携模式与主题同步流程

```mermaid
flowchart LR
    Boot["wWinMain 启动"] --> DarkInit["Win32Window::EnableDarkModeForApp()"]
    DarkInit --> CopyData["ChangeWindowMessageFilterEx(WM_COPYDATA, ALLOW)"]
    CopyData --> SingleInst{"FlutterSingleInstance 校验"}
    SingleInst -->|"非首个实例"| FocusExit["focus(processArgs) 并退出"]
    SingleInst -->|"首个实例"| PathCheck{"检查 exePath"}
    PathCheck -->|"位于 UNC 或 Temp 目录"| FailPath["StartFailedReason.invalidInstallPath"]
    PathCheck -->|"版本 < Windows 10"| FailVer["StartFailedReason.systemVersionLow"]
    PathCheck -->|"校验通过"| PortableCheck{"exeDir/portable 可写?"}
    PortableCheck -->|"是"| PortableMode["启用 Portable 模式 (禁用应用内更新)"]
    PortableCheck -->|"否"| StandardMode["使用 AppSupport/AppGroup 标准目录"]
```

---

## 3. 核心源码文件映射表

| 文件路径 | 职责与模块说明 |
| :--- | :--- |
| [windows/runner/main.cpp](../../../windows/runner/main.cpp) | `wWinMain` 入口：初始化 App 级深色模式、`COINIT_APARTMENTTHREADED` COM、放行 `WM_COPYDATA`、设置 `SetQuitOnClose(false)` |
| [windows/runner/flutter_window.cpp](../../../windows/runner/flutter_window.cpp) | `FlutterWindow` 实现：挂载 `FlutterViewController`、注册 `wmimo/native_theme` `MethodChannel`、转发 `WM_FONTCHANGE` |
| [windows/runner/flutter_window.h](../../../windows/runner/flutter_window.h) | `FlutterWindow` 类声明，持有 `flutter_controller_` 与 `theme_channel_` |
| [windows/runner/win32_window.cpp](../../../windows/runner/win32_window.cpp) | `Win32Window` 窗口基类：高 DPI 计算、最小尺寸限制（`360x500`）、DWM/UxTheme 暗黑模式动态切换 |
| [windows/runner/win32_window.h](../../../windows/runner/win32_window.h) | `Win32Window` 接口与主题/窗口消息回调定义 |
| [windows/runner/utils.cpp](../../../windows/runner/utils.cpp) | 调试控制台挂载（`CreateAndAttachConsole`）与 UTF-16/UTF-8 命令行参数转换 |
| [windows/runner/runner.exe.manifest](../../../windows/runner/runner.exe.manifest) | 声明 `PerMonitorV2` DPI 感知、Windows 7~11 兼容 GUID 与 Common Controls v6 |
| [windows/runner/CMakeLists.txt](../../../windows/runner/CMakeLists.txt) | Windows Runner 构建脚本，链接 `dwmapi.lib` 与 `flutter_wrapper_app` |
| [windows_version_helper.dart](../../../lib/app/utils/windows_version_helper.dart) | `VersionHelper`：通过 FFI 调用 `ntdll.dll!RtlGetVersion` 获取真实系统版本与 Build 号 |
| [native_theme_helper.dart](../../../lib/app/utils/native_theme_helper.dart) | `NativeThemeHelper`：将 Flutter 主题模式（`dark`/`light`/`system`）同步至原生标题栏与托盘菜单 |
| [uwp_loopback_helper.dart](../../../lib/app/utils/uwp_loopback_helper.dart) | `UwpLoopbackHelper` & `UwpAppInfo`：扫描注册表 UWP 容器并通过 `CheckNetIsolation.exe` 批量设置回环豁免 |
| [uwp_loopback_screen.dart](../../../lib/screens/uwp_loopback_screen.dart) | `UwpLoopbackScreen`：UWP 回环豁免可视化管理界面（支持搜索与常用筛选） |
| [path_utils.dart](../../../lib/app/utils/path_utils.dart) | `PathUtils`：便携模式判定（`exeDir/portable`）、核心二进制查找（含 ARM64 路径探测） |
| [vpn_service.dart](../../../third_party/libclash_vpn_service/lib/vpn_service.dart) | `FlutterVpnService`：Wintun 依赖复制、WinINet 代理刷新、`netsh` 防火墙放行、注册表自启与 `taskkill` 兜底清理 |
| [packaging/windows/setup.iss](../../../packaging/windows/setup.iss) | Inno Setup 6 安装包脚本：支持 `x64`/`arm64`、15 种语言、自动终止残留进程与传递安装语言 |
| [tool/package_windows.ps1](../../../tool/package_windows.ps1) | 本地 PowerShell 一键打包脚本：注入 `wmimoService.exe`/`wintun.dll`、生成便携 Zip 与 Inno 安装器 |

---

## 4. 关键实现细节解析

### 4.1 Win32 原生暗黑模式与窗口生命周期（`main.cpp` & `win32_window.cpp`）

1. **进程级与窗口级暗黑主题**：
   - 应用启动最早期在 `wWinMain` 中即调用 `Win32Window::EnableDarkModeForApp()`：
     - 从 `HKCU\Software\Wmimo\Theme` 读取持久化的用户偏好（`dark` / `light` / `system`），若为 `system` 则查询 `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme`（`0` 代表暗黑）。
     - 通过 `LoadLibraryExW(L"uxtheme.dll", ..., LOAD_LIBRARY_SEARCH_SYSTEM32)` 解析未公开序号函数：序号 `135`（Windows 10 1903+ 为 `SetPreferredAppMode`，1809 为 `AllowDarkModeForApp`）和序号 `136`（`FlushMenuThemes`），确保系统托盘弹出菜单等 Win32 菜单同步进入深色外观。
   - 窗口创建后在 `UpdateTheme(HWND)` 中同时设置 `DWMWA_USE_IMMERSIVE_DARK_MODE`（属性 `20` 与旧版 Windows 10 兼容属性 `19`）、`AllowDarkModeForWindow`（序号 `133`）并发送 `SetWindowPos(..., SWP_FRAMECHANGED)` 重绘边框，同时监听 `WM_THEMECHANGED`、`WM_SETTINGCHANGE` 与 `WM_DWMCOLORIZATIONCOLORCHANGED`。
   - Flutter 侧通过 `NativeThemeHelper.syncTheme(theme)` 调用 `MethodChannel('wmimo/native_theme')` 的 `setAppTheme` 方法，触发 `FlutterWindow::SetAppTheme`。
2. **托盘驻留与最小尺寸约束**：
   - `main.cpp` 设置 `window->SetQuitOnClose(false)`，配合 Dart 侧 `window_manager.setPreventClose(true)` 实现关闭窗口时最小化至系统托盘而非直接退出进程。
   - `WM_GETMINMAXINFO` 根据显示器实时 DPI（`FlutterDesktopGetDpiForMonitor`）按比例缩放，强制最小窗口尺寸为逻辑像素 `360 x 500`。
   - `ChangeWindowMessageFilterEx(window->GetHandle(), WM_COPYDATA, MSGFLT_ALLOW, NULL)` 允许不同权限级别（例如普通用户拉起 URI Scheme 时与高权限已运行实例通信）的进程发送 `WM_COPYDATA` 唤醒主窗口。

### 4.2 系统版本探测与环境变量路径校验

- **绕过清单欺骗的真实版本读取（`windows_version_helper.dart`）**：
  - Windows `GetVersionEx` 在未针对特定版本声明兼容或受兼容模式影响时可能返回虚假版本号，因此 `VersionHelper` 通过 `dart:ffi` 直接加载 `ntdll.dll` 调用 `RtlGetVersion` 填充 `OSVERSIONINFOEX`，获取真实的 `majorVersion`、`minorVersion` 与 `buildNumber`（并以 `kWindows10RS5BuildNumber = 17763` 作为分界）。
  - 在 `lib/main.dart` 中，若检测到 `majorVersion < 10`，将拦截启动并展示 `StartFailedReason.systemVersionLow`。
- **异常安装路径防护**：
  - `lib/main.dart` 禁止在 UNC 网络路径（包含 `UNC/` 或 `UNC\`）以及系统临时目录（`getTemporaryDirectory()`，常见于用户直接在压缩包软件内双击运行未解压的 `wmimo.exe`）中运行，避免导致核心或配置文件路径损坏。

### 4.3 便携模式、系统托盘与安装语言同步

1. **绿色便携模式（`PathUtils.profileDir()`）**：
   - 启动时探测可执行文件同级目录下的 `portable/` 目录（`path.join(exeDir(), "portable")`）。若该目录存在且可创建/删除测试子目录，则激活 `_portableMode = true`，将所有配置、订阅、缓存与日志收拢至 `portable/`。
   - `AutoUpdateManager` 与 `group_helper.dart` 检测到便携模式后会自动禁止应用内覆盖更新（提示用户下载最新便携 Zip 解压覆盖）。
2. **系统托盘与 ICO 图标加载（`lib/main.dart`）**：
   - Windows 托盘需使用原生 `.ico` 格式；`MyAppState._setTray()` 优先加载 `PathUtils.appAssetsDir()/flutter_assets/assets/images/` 下的 `grey_tray.ico`（未连接）或 `tray.ico`（已连接），并通过 `onTrayIconRightMouseDown` 触发 `trayManager.popUpContextMenu(bringAppToFront: true)`。
3. **安装器语言自动继承（`setup.iss` & `setting_manager.dart`）**：
   - Inno Setup 在安装完成阶段（`ssPostInstall`）既写入注册表 `HKCU\Software\Wmimo\LanguageTag`，也在安装目录生成 `installer_language.txt`。
   - 首次启动时若 `setting.json` 尚未设置 `languageTag`，`SettingManager.parseConfig()` 会依次读取注册表 `HKCU\Software\Wmimo\LanguageTag` 与 `installer_language.txt`，实现安装器语言到应用内 UI 语言的无缝继承。

### 4.4 代理核心、Wintun、防火墙与 UWP 回环豁免

1. **系统代理与 WinINet 即时广播（`third_party/libclash_vpn_service/lib/vpn_service.dart`）**：
   - `setSystemProxy()` 通过 `reg add` 修改 `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings` 下的 `ProxyEnable`、`ProxyServer` 和 `ProxyOverride`（包含 `<local>`、`localhost`、`127.*`、`10.*`、`172.16.*`~`172.31.*`、`192.168.*` 等），紧接着通过 FFI 调用 `wininet.dll` 的 `InternetSetOptionW(nullptr, 39, nullptr, 0)`（`INTERNET_OPTION_SETTINGS_CHANGED`）与 `(..., 37, ...)`（`INTERNET_OPTION_REFRESH`）通知所有浏览器与系统组件立即刷新代理缓存。
2. **Wintun 驱动与 TUN 权限检测**：
   - 启动核心前调用 `_ensureWintunAvailable(workDir, coreExe)`，确保 `wintun.dll` 被复制至 `workDir` 与 `wmimoService.exe` 同级目录。
   - 若开启 TUN 模式后核心输出包含 `configure tun interface: Access is denied` 或 `Start TUN listening error`，`FlutterVpnService.start()` 会立即清理进程并返回错误码 `403`（`tunCreateAdapterFailedAdmin`），引导用户以管理员权限重启。
   - 停止服务时，除向 Dart `Process` 发送信号外，还会兜底执行 `taskkill /F /IM wmimoService.exe` 防止异常残留占用端口。
3. **UWP 回环隔离豁免（`uwp_loopback_helper.dart`）**：
   - 由于 Windows AppContainer 沙盒默认禁止 UWP 应用（如 Microsoft Store、Edge、Windows Terminal、Xbox）访问 `127.0.0.1` 本地代理端口，`UwpLoopbackHelper` 通过以下流程解除限制：
     1. 执行 `CheckNetIsolation.exe LoopbackExempt -s` 解析已豁免的 `SID:` 集合；
     2. 执行 `reg query HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppContainer\Mappings /s` 提取所有已安装 UWP 应用的 `SID`、`Moniker` 与 `DisplayName`；
     3. 提交时仅对差异集合并行执行 `CheckNetIsolation.exe LoopbackExempt -a -p=<sid>` 或 `-d -p=<sid>`。

### 4.5 Inno Setup 打包规范（`packaging/windows/setup.iss`）

- 安装权限设为 `PrivilegesRequired=lowest`（`PrivilegesRequiredOverridesAllowed=dialog`），默认允许普通用户无 UAC 安装；
- `[Files]` 明确排除 `*.pdb,portable\*,*.log`，保证安装包内不包含便携目录或调试符号；
- 在 `InitializeSetup()`、`InitializeUninstall()` 与 `CurUninstallStepChanged()` 阶段均调用 `StopWmimoProcesses()` 强制结束 `wmimo.exe` 与 `wmimoService.exe`，防止文件占用导致覆盖安装或卸载失败。

---

## 5. 跨平台注意点、常见坑点与调试命令

### 常见坑点
1. **TUN 模式启动报错 `Access is denied`**：Windows 创建 Wintun 虚拟适配器需要管理员权限（或 SYSTEM 服务权限）。此外，`FlutterVpnService.isRunAsAdmin()` 通过 `net session` 的退出码判断当前是否为管理员，若在受限企业域环境中被禁用 `net session`，需注意权限判定行为。
2. **UWP 应用在系统代理模式下无法联网**：这是 Windows AppContainer 回环隔离机制所致，需引导用户打开内置的 **UWP 回环豁免工具（`UwpLoopbackScreen`）** 勾选对应应用或启用 TUN 模式。
3. **ARM64 设备核心与 Wintun 匹配**：`PathUtils.serviceExePath()` 会依据 `PROCESSOR_ARCHITECTURE` 与 `Platform.version` 识别 ARM64，优先查找 `bind/windows/core_arm64/wmimoService.exe`；打包时需分别使用 x64 与 arm64 版 `wmimoService.exe` 与 `wintun.dll`（见 `.github/workflows/release.yml`）。
4. **开机自启与提权状态**：`VPNService.setLaunchAtStartup()` 通过 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 写入 `--launch_startup` 参数；注意注册表 `Run` 键值在普通用户上下文启动，若需要开机免 UAC 运行 TUN 需配合系统计划任务或提前完成非提权配置。

### 调试与验证命令

```powershell
# 1. 下载 Windows x64/ARM64 Mihomo 核心与 wintun.dll
dart run tool/download_all_cores.dart

# 2. 编译 Windows Release 版本
flutter build windows --release

# 3. 执行本地打包脚本（生成便携 Zip 与 Inno Setup 安装包）
pwsh -File tool/package_windows.ps1

# 4. 手动检查系统代理注册表状态
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyServer

# 5. 查看当前已豁免回环隔离的 UWP 容器 SID
CheckNetIsolation.exe LoopbackExempt -s

# 6. 检查自启动注册表项
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Wmimo Autorun"
```
