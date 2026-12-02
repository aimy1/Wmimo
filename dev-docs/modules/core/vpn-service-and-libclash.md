# VPN 服务封装与 libclash 引擎层（VPN Service & libclash）

本文档深入剖析 Wmimo 的代理隧道核心调度架构，涵盖 UI 动作与状态防抖层（`VpnActionHandler`）、应用层服务编排（`VPNService`），以及底层嵌入式本地引擎包 `third_party/libclash_vpn_service`（`FlutterVpnService`、`VpnServiceConfig` 与跨平台原生适配）。

## 1. 模块定位与分层架构

Wmimo 的代理启停与系统网络接管分为严格的三层职责边界：

1. **UI 控制与状态同步层**：[lib/app/utils/vpn_action_handler.dart](../../../lib/app/utils/vpn_action_handler.dart) 定义 `VpnActionHandler` 与不可变状态模型 `VpnUiStatus`，把托盘菜单、侧边栏按钮、全局快捷键、URL Scheme 与桌面小组件的开关动作统一路由到主界面控制器，并向各订阅组件广播无卡顿的连接过渡态。
2. **业务服务编排层**：[lib/app/local_services/vpn_service.dart](../../../lib/app/local_services/vpn_service.dart) 中的 `VPNService` 负责订阅预处理、补丁合并（`ClashSettingManager.saveCorePatchFinal`）、`VpnServiceConfig` 构建、防火墙规则、开机自启、热重载（`reload`）与启动 `CoreWatchdog`。
3. **底层核心与 OS 适配层**：[third_party/libclash_vpn_service/lib/](../../../third_party/libclash_vpn_service/lib/vpn_service.dart) 中的 `FlutterVpnService` 直接负责 Mihomo 核心二进制定位/释放/下载、运行时 YAML 合成（`runtime_active_config.yaml`）、子进程守护或移动端原生通道调用（`MethodChannel('com.wmimo.app/native_helper')` / `com.wmimo.app/widget`）、`/traffic` 流监听以及 Windows/macOS/Linux 系统代理设置。

```mermaid
flowchart TD
    subgraph Triggers["触发入口 (UI / Tray / Hotkey / Scheme / Widget)"]
        T1["HomeScreen / Tray / AppHotkeyManager / SchemeHandler / HomeWidgetService"]
    end

    subgraph ActionLayer["VpnActionHandler (动作与状态总线)"]
        VA["vpnConnect / vpnDisconnect / vpnReconnect"]
        UIStatus["ValueNotifier<VpnUiStatus>"]
    end

    subgraph AppService["VPNService (业务编排层)"]
        Prep["_prepareConfig() -> saveCorePatchFinal() + service.json"]
        Ops["start() / stop() / restart() / reload()"]
        SysProxyMgr["setSystemProxy() / resetAndCleanSystemProxy()"]
        Watchdog["CoreWatchdog 守护协同"]
    end

    subgraph Libclash["third_party/libclash_vpn_service (引擎与原生适配)"]
        ResolveBin["_resolveCorePath() (原生库 / 本地候选 / Assets / 下载)"]
        ResolveCfg["_resolveConfigFile() -> runtime_active_config.yaml"]
        EngineRun["Desktop/Android: Process.start(wmimoService) | iOS: MethodChannel"]
        Traffic["GET /traffic NDJSON 实时流量监听"]
        OSSysProxy["WinINet FFI + reg | networksetup | gsettings + KDE + systemd"]
    end

    T1 --> VA
    VA --> Ops
    Ops --> Prep
    Ops --> SysProxyMgr
    Ops --> Watchdog
    Ops --> EngineRun
    Prep --> ResolveCfg
    EngineRun --> ResolveBin
    EngineRun --> ResolveCfg
    EngineRun --> Traffic
    SysProxyMgr --> OSSysProxy
    EngineRun -- "onStateChanged" --> AppService
    AppService -- "notifyStateChanged" --> UIStatus
```

---

## 2. 核心源码文件映射表

| 模块 / 类 | 源码路径 | 核心职责 |
| :--- | :--- | :--- |
| 动作与 UI 状态总线 `VpnActionHandler` | [lib/app/utils/vpn_action_handler.dart](../../../lib/app/utils/vpn_action_handler.dart) | `VpnUiStatus` 状态机、`uiStatus` `ValueNotifier`、全局启停/重连回调钩子 |
| 应用层服务门面 `VPNService` | [lib/app/local_services/vpn_service.dart](../../../lib/app/local_services/vpn_service.dart) | 初始化清理、`_prepareConfig`、`start`/`stop`/`restart`/`reload`、系统代理与自启管理 |
| 底层服务引擎 `FlutterVpnService` | [third_party/libclash_vpn_service/lib/vpn_service.dart](../../../third_party/libclash_vpn_service/lib/vpn_service.dart) | `VpnServiceConfig`、提权授权、核心查找、YAML 合成、进程生命周期、流量流与各 OS 代理操作 |
| VPN 状态枚举 `FlutterVpnServiceState` | [third_party/libclash_vpn_service/lib/state.dart](../../../third_party/libclash_vpn_service/lib/state.dart) | 定义 6 种连接状态：`invalid` / `disconnected` / `connecting` / `connected` / `reasserting` / `disconnecting` |
| 代理选项模型 `ProxyOption` | [third_party/libclash_vpn_service/lib/proxy_manager.dart](../../../third_party/libclash_vpn_service/lib/proxy_manager.dart) | `ProxyOption(host, port, bypassDomains)` 及兼容占位类 `ProxyManager` / `ClashProxyManager` |
| 平台接口占位 `VpnServicePlatform` | [third_party/libclash_vpn_service/lib/vpn_service_platform_interface.dart](../../../third_party/libclash_vpn_service/lib/vpn_service_platform_interface.dart) | 抽象平台接口占位类 |

---

## 3. 关键类与核心机制深度解析

### 3.1 `VpnUiStatus` 与 UI 过渡态精准判定

在 [lib/app/utils/vpn_action_handler.dart](../../../lib/app/utils/vpn_action_handler.dart#L5-L75) 中，`VpnUiStatus` 组合了三个正交维度：`state`（内核真实状态）、`desiredConnected`（用户期望方向：`true`/`false`/`null`）和 `isOperating`（异步操作锁）。其 `isTransitioning` 与 `isConnected` 解决了异步收尾阶段按钮“卡在连接中”的竞态问题：

```dart
bool get isConnected =>
    !isTransitioning && state == FlutterVpnServiceState.connected;

bool get isTransitioning {
  if (state == FlutterVpnServiceState.connected) {
    return desiredConnected == false;
  }
  if (desiredConnected == true) {
    return true;
  }
  return state == FlutterVpnServiceState.connecting ||
      state == FlutterVpnServiceState.disconnecting ||
      state == FlutterVpnServiceState.reasserting ||
      isOperating;
}
```

- 当核心已经汇报 `connected` 且用户没有请求断开（`desiredConnected != false`）时，即使 `VPNService.start()` 仍在执行后续收尾（如 `setSystemProxy`、`ClashHttpApi.setConfigsMode` 导致 `isOperating == true`），`isTransitioning` 仍立即返回 `false`，使侧边栏和首页按钮即时切为“已连接”。
- `VPNService.notifyStateChanged()` 在收到 `connected` 或 `disconnected` 时自动传参 `clearDesiredConnected: true`，清理用户意图标记。

---

### 3.2 `VPNService` 业务生命周期与配置准备

#### 1. 初始化保护（`VPNService.init`）
[lib/app/local_services/vpn_service.dart](../../../lib/app/local_services/vpn_service.dart#L92-L170) 在 `Biz.init()` 中执行：
- **Windows 防火墙与权限**：检测 `isRunAsAdmin()`，调用 `FlutterVpnService.firewallAddApp` 放行主程序与 `wmimoService.exe`。
- **开机自启同步**：通过 `launchAtStartup.setup(...)`（AppImage 环境优先使用 `APPIMAGE` 环境变量路径），macOS/Linux 调用 `DesktopAutoStartManager.syncIfEnabled`。
- **残留清理（Orphan & Proxy Guard）**：
  - Windows 若启动时检测到核心已在运行（`getStarted() == true`），先执行 `stop()` 清理孤儿进程。
  - 桌面端若核心未运行但系统代理仍开启，调用 `FlutterVpnService.cleanSystemProxy()` 恢复用户网络。
- **状态桥接**：监听 `FlutterVpnService.onStateChanged`，在 PC 端变为 `disconnected` 时自动清理系统代理；最后调用 `CoreWatchdog.init()`。

#### 2. 配置合成与补丁管道（`_prepareConfig`）
每次启动或热重载前，`_prepareConfig(ProfileSetting)` 会依次完成以下准备：
1. 调用 `ProxyNodeLoader.ensureProfileHasProxyGroups(corePath)` 补齐缺失的策略组。
2. 调用 `ClashSettingManager.saveCorePatchFinal(...)` 生成覆写/分流补丁 JSON 写入 `service_core_patch_final.json`。
3. 构建 `VpnServiceConfig`：填入 `control_port`、`mixed_port`、`mode`、`tun_mode`、`tun_stack`、`secret`、iOS `Extension.Tun` 路由控制字段与 Android `per_app` 分应用代理配置，并调用 `FlutterVpnService.prepareConfig(...)`。
4. 在 macOS/iOS 上比对旧 `service.json` 的 `install_refer`，若变化则返回 `reinstall = true` 触发卸载重装。
5. 持久化 `service.json`；macOS 同步 `ProxyManager().setExcludeDevices`；Android 调用 `FlutterVpnService.syncAndroidNativeStartConfig()` 同步数据供原生快捷开关/小组件冷启动核心。

#### 3. 平滑热重载（`reload`）与启停锁（`start` / `stop`）

```mermaid
sequenceDiagram
    participant Caller as "调用方 (HomeScreen / Tray)"
    participant VS as "VPNService"
    participant API as "ClashHttpApi"
    participant FVS as "FlutterVpnService"
    participant Core as "Mihomo Core (wmimoService)"

    Caller->>VS: "reload(timeout, smooth: true)"
    VS->>VS: "检查 getStarted()"
    alt "核心运行中且配置准备成功"
        VS->>VS: "_prepareConfig(profile)"
        VS->>API: "PUT /configs?force=false (service_core_patch_final.json)"
        alt "热重载成功 (error == null)"
            API-->>VS: "null"
            VS-->>Caller: "零中断完成热重载"
        else "热重载失败"
            API-->>VS: "ReturnResultError"
            VS->>VS: "回退到 restart(timeout)"
        end
    else "未运行"
        VS->>VS: "restart(timeout) -> start(timeout)"
    end
```

- **启动可取消机制**：`VPNService` 内部维护 `_isOperating` 与 `_cancelRequested`。在 `start()` 的多个 `await` 检查点（`ProfileManager.prepare` 后、`_prepareConfig` 后、`FlutterVpnService.start` 后）均检查 `_cancelRequested`；若用户在连接过程中点击取消或底层返回错误码 `499`，立即调用 `FlutterVpnService.stop()` 并关闭系统代理，避免状态反转。
- **后置收尾**：`FlutterVpnService.start(timeout)` 成功后，`VPNService.start()` 读取并删除 `service_error.log`（若非空则判定核心报错并回滚停止），随后按设置开启系统代理、同步出站模式 `ClashHttpApi.setConfigsMode(savedMode.name)`，并设置 `CoreWatchdog.setUserConnected(true)`。

---

### 3.3 `FlutterVpnService` 底层核心管理（`third_party/libclash_vpn_service`）

[third_party/libclash_vpn_service/lib/vpn_service.dart](../../../third_party/libclash_vpn_service/lib/vpn_service.dart) 封装了完整的跨平台核心调度与网络控制实现：

#### 1. 核心二进制解析链（`_resolveCorePath`）
按平台优先级依次查找可执行核心（`wmimoService` / `wmimoService.exe`）：
- **iOS**：直接返回占位标识 `"ios-embedded-core"`（实际由 Packet Tunnel 扩展内嵌 `Libclash.xcframework` 运行）。
- **Android**：Android 10+ 仅允许从 `nativeLibraryDir` 执行 ELF 二进制，因此优先通过 `MethodChannel('com.wmimo.app/native_helper')` 调用 `getNativeLibraryPath('libwmimoService.so')` / `getNativeLibraryDir()` 检索 `libwmimoService.so`、`libmihomo.so`、`libclash.so`，最后回退到 `/data/data/com.wmimo.app/lib/` 路径。
- **Desktop**：依次检查 `_savedTunnelServicePath`、`ApplicationSupportDirectory/core/`、`ApplicationDocumentsDirectory/core/`、`APPDIR/usr/bin/`（AppImage）、可执行文件同级与 `data/`/`lib/`、`bind/<os>/core/`；若均不存在，依次尝试 `_extractCoreFromAssets()` 解压内置资源与 `_autoDownloadCore()`（从 MetaCubeX Releases 下载 `v1.19.34`）。

#### 2. 运行时配置文件合成（`_resolveConfigFile`）
`FlutterVpnService` 在启动核心前将用户原始订阅 YAML 与 `service_core_patch_final.json` 合并为最终的 `runtime_active_config.yaml`：
- **强制覆写头部**：统一注入 `mixed-port`、`allow-lan`、`mode`、`log-level`、`external-controller: 127.0.0.1:$port`、`secret`、`ipv6`、`unified-delay`、`tcp-concurrent`、`global-client-fingerprint`、`find-process-mode`、`geox-url`（规范化为 `testingcf.jsdelivr.net` CDN 地址），以及（非 Android 且开启 TUN 时）`tun:` 块（含 `dns-hijack`、`auto-route: true`、`auto-detect-interface: true`、`strict-route: false`）。
- **屏蔽冲突顶级块**：遍历原始 YAML 行，过滤掉所有已被 Wmimo 接管的顶层键（如 `mixed-port`、`external-controller`、`tun`、`geox-url` 等）及其缩进子块。
- **非特权端口安全消毒**：当 `!tunMode` 时，将配置中的 `:53` 监听/绑定端口自动替换为 `:1053`，防止 Android 或非 root Linux 绑定特权端口失败。
- **兜底补全**：若订阅缺少 `dns:` 则补充 Fake-IP 默认配置；若缺少 `proxy-groups:` 则根据节点名称自动生成地区分组（香港/日本/新加坡/台湾/美国/韩国）、`自动选择`、`故障转移`、`节点选择` 与 `GLOBAL`；并合并 `patchJson` 中的自定义 `rules` 与 `rule-providers`。

#### 3. 进程拉起、就绪探测与流量监听（`start`）
1. **iOS 分支**：将配置文件复制到 App Group 共享容器 `group.com.wmimo.app/config.json`，通过 `native_helper` 调用 `startVpnService`，由原生 NetworkExtension 启动隧道。
2. **Android / Desktop 分支**：
   - Windows 若启用，先通过 `_ensureWintunAvailable()` 确保 `wintun.dll` 存在于工作目录或核心目录。
   - 调用 `Process.start(coreExe, ['-d', workDir, '-f', configFile])`。
   - Android 通过 `MethodChannel('com.wmimo.app/widget')` 的 `registerCorePid` 上报核心 PID，便于原生侧在脱离 Flutter UI 后管理进程。
   - 实时采集 `stdout`/`stderr` 写入 `service_core.log` 与内存环形缓冲（最大 16 KB，用于启动失败诊断），并监听 `exitCode` 在异常退出时自动重置状态为 `disconnected` 并停止流量监听。
   - **HTTP 就绪探测**：每 100 ms 轮询 `GET http://127.0.0.1:$port/version`（携带 `Bearer $secret`），直到返回 HTTP 200 或超时。
   - **Windows TUN 权限识别**：若日志出现 `configure tun interface: Access is denied` 或 `Start TUN listening error`，立即停止进程并返回错误码 `403`（`"tunCreateAdapterFailedAdmin"`）。
   - **流量监控**：调用 `_startTrafficMonitor(port, secret)` 长连接 `GET http://127.0.0.1:$port/traffic`，按行解析 JSON 更新 `_lastUp` / `_lastDown`（供 `clashiApiTraffic()` 读取），并在断线时每秒自动重连。
   - **Android VPN 接管**：核心就绪后调用 `native_helper` 的 `startVpnService` 传入 `mixedPort`、通知文案与 `perApp` 参数，拉起系统 `VpnService`（tun2socks）转发流量至本地 `mixedPort`。

#### 4. 权限提权与跨平台系统代理
- **提权授权（`authorizeService` / `isServiceAuthorized`）**：
  - **macOS**：校验目标是否 `root` 拥有且具备 SUID（`4755`）；提权时若传入密码则通过 `sudo -S -k` 的 `stdin` 管道执行 `chown root:admin` 与 `chmod 4755`（避免 shell 拼接注入和命令行泄露密码），否则使用 `osascript`（通过环境变量 `WMIMO_SERVICE_PATH` 传参）弹窗提权。
  - **Linux**：检测 `getcap` 是否含 `cap_net_admin` 或 SUID；提权优先尝试图形化 `pkexec setcap cap_net_admin,cap_net_bind_service=+ep`，失败后回退 `sudo -S`。
- **系统代理实现（`setSystemProxy` / `cleanSystemProxy` / `getSystemProxyEnable`）**：
  - **Windows**：通过 `reg add` 修改 `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings`（`ProxyEnable`、`ProxyServer`、`ProxyOverride`），随后调用 `dart:ffi` 加载 `wininet.dll` 的 `InternetSetOptionW`（依次发送 `INTERNET_OPTION_SETTINGS_CHANGED = 39` 与 `INTERNET_OPTION_REFRESH = 37`）即时生效。
  - **macOS**：通过 `networksetup -listallnetworkservices` 遍历有效网卡，分别设置 `-setwebproxy`、`-setsecurewebproxy`、`-setsocksfirewallproxy` 与绕过域。
  - **Linux**：同时配置 GNOME `gsettings`（`org.gnome.system.proxy`）、KDE Plasma `kwriteconfig6`/`kwriteconfig5`（`kioslaverc` + `qdbus` 重载通知）以及 `systemctl --user import-environment` / `unset-environment` 注入用户会话代理环境变量。

---

## 4. 跨平台注意点与常见坑点

1. **Android 独立保活与状态反查**：`FlutterVpnService.currentState` 在 Android/iOS 且 `!_isOperating` 时会主动通过 `native_helper` 的 `getVpnStatus` 同步原生隧道状态。若用户通过桌面小组件或快捷瓷贴在后台冷启动/关闭了 VPN，Dart 侧会在查询 `currentState` 时自动对齐状态并补启/停止 `_startTrafficMonitor`。
2. **Android 分应用热更新**：`VPNService.updateAndroidPerApp()` 调用 `FlutterVpnService.updateAndroidPerApp()`，直接重新下发 `startVpnService` 参数给 Android 原生 `VpnService` 重建 `VpnService.Builder` 路由，无需重启 Mihomo 核心进程。
3. **macOS 系统代理主网卡地址**：`VPNService.getSystemProxyOptions()` 在 macOS 上优先选择首个 `en*` IPv4 接口地址而非 `127.0.0.1`（见 [lib/app/local_services/vpn_service.dart](../../../lib/app/local_services/vpn_service.dart#L857-L867)），因此 `getSystemProxyEnable()` 检查时也会同时核对 `localhost` 与 LAN 接口选项。
4. **`proxy_manager.dart` 的历史占位性质**：`third_party/libclash_vpn_service/lib/proxy_manager.dart` 中的 `ProxyManager.setSystemProxy` 与 `ClashProxyManager` 仅为空壳占位类，真正的系统代理读写全部由 `FlutterVpnService` 静态方法实现。
5. **Windows TUN 权限与端口防火墙**：Windows 开启 TUN 模式必须以管理员权限运行或具备相应网卡创建权限，否则即使 `GET /version` 返回 200，TUN 监听仍会失败（被错误码 `403` `tunCreateAdapterFailedAdmin` 拦截）。

---

## 5. 调试与验证命令

```bash
# 静态分析 VPNService 与 libclash 包
flutter analyze lib/app/local_services/vpn_service.dart lib/app/utils/vpn_action_handler.dart third_party/libclash_vpn_service

# 运行状态机与侧边栏同步单元测试
flutter test test/vpn_sidebar_status_test.dart

# 运行平台特性与绕过域测试
flutter test test/platform_features_test.dart test/bypass_domain_test.dart

# Linux 检查核心文件是否已授予 CAP_NET_ADMIN 能力
getcap $(which wmimoService 2>/dev/null || echo ./build/linux/x64/release/bundle/wmimoService)

# macOS 检查系统代理状态
networksetup -getwebproxy Wi-Fi
```
