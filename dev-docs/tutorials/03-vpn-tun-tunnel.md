# 第 3 步 — 打通底层 VPNService、TUN 虚拟网卡与系统代理

> 本文是 Wmimo「从零搭建教程」系列的第 3 篇，解析 Wmimo 如何通过两层架构（业务编排层 `VPNService` + 平台适配插件 `libclash_vpn_service`），在五端打通核心进程托管、TUN 虚拟网卡权限与路由、系统代理切换、UI 防抖状态机与核心崩溃自愈（Watchdog）。

## 1. 模块定位与边界

代理软件的核心难点在于“桌面端与移动端的系统网络接管模型截然不同”。Wmimo 将这部分复杂性拆成清晰的三层：

1. **UI 状态防抖层（`VpnActionHandler` / `VpnUiStatus`）**：位于 [lib/app/utils/vpn_action_handler.dart](../../lib/app/utils/vpn_action_handler.dart)，用 `ValueNotifier<VpnUiStatus>` 消除连接/断开瞬间的按钮闪烁，处理用户快速连点时的“期望状态（`desiredConnected`）”与底层过渡态。
2. **业务编排层（`VPNService`）**：位于 [lib/app/local_services/vpn_service.dart](../../lib/app/local_services/vpn_service.dart)，负责收敛配置准备（`_prepareConfig`）、Windows 防火墙放行、开机自启（`launchAtStartup` + 注册表）、平滑热重载（`reload(smooth: true)`）与 `CoreWatchdog` 联动。
3. **底层平台实现层（`FlutterVpnService`）**：位于独立本地包 [third_party/libclash_vpn_service/lib/vpn_service.dart](../../third_party/libclash_vpn_service/lib/vpn_service.dart)，封装了运行配置拼接（`_resolveConfigFile`）、桌面核心子进程托管与健康探活、macOS/Linux 提权授权、五端系统代理读写，以及 Android/iOS 原生 `MethodChannel`（`com.wmimo.app/native_helper` 与 `com.wmimo.app/widget`）桥接。

---

## 2. 核心源码文件映射表

| 模块 / 文件 | 职责定位 | 源码路径 |
| :--- | :--- | :--- |
| 业务 VPN 服务门面 | 负责 `_prepareConfig`、`start`/`stop`/`restart`/`reload`、系统代理策略与初始化 | [lib/app/local_services/vpn_service.dart](../../lib/app/local_services/vpn_service.dart) |
| UI 状态与动作句柄 | 定义 `VpnUiStatus`、`VpnActionHandler.uiStatus` 与全局连接回调 | [lib/app/utils/vpn_action_handler.dart](../../lib/app/utils/vpn_action_handler.dart) |
| 底层 VPN 插件主实现 | 实现核心进程拉起、运行配置生成、提权、WinINet FFI、`gsettings`/`networksetup` 与原生通道 | [third_party/libclash_vpn_service/lib/vpn_service.dart](../../third_party/libclash_vpn_service/lib/vpn_service.dart) |
| 代理选项与接口模型 | 定义 `ProxyOption` 与 `ProxyManager` 接口 | [third_party/libclash_vpn_service/lib/proxy_manager.dart](../../third_party/libclash_vpn_service/lib/proxy_manager.dart) |
| VPN 状态枚举 | 定义 `FlutterVpnServiceState`（`invalid` / `disconnected` / `connecting` / `connected` / `reasserting` / `disconnecting`） | [third_party/libclash_vpn_service/lib/state.dart](../../third_party/libclash_vpn_service/lib/state.dart) |
| 平台接口桩 | 定义 `VpnServicePlatform` 抽象基类 | [third_party/libclash_vpn_service/lib/vpn_service_platform_interface.dart](../../third_party/libclash_vpn_service/lib/vpn_service_platform_interface.dart) |
| 核心崩溃看门狗 | 每 4 秒检查运行状态，意外退出时自动触发最多 3 次恢复 | [lib/app/modules/core_watchdog.dart](../../lib/app/modules/core_watchdog.dart) |
| 原生宿主通道（Android/iOS/macOS） | 处理 `startVpnService`、`stopVpnService`、`getVpnStatus`、`getAppGroupDirectory` 等原生调用 | [MainActivity.kt](../../android/app/src/main/kotlin/com/wmimo/app/MainActivity.kt) / [AppDelegate.swift (iOS)](../../ios/Runner/AppDelegate.swift) / [AppDelegate.swift (macOS)](../../macos/Runner/AppDelegate.swift) |

---

## 3. 从零搭建步骤

### 第 1 步：引入本地 `libclash_vpn_service` 包并定义状态模型

在 `pubspec.yaml` 中通过 `path: third_party/libclash_vpn_service` 挂载底层包，并先确立 [state.dart](../../third_party/libclash_vpn_service/lib/state.dart) 与 [proxy_manager.dart](../../third_party/libclash_vpn_service/lib/proxy_manager.dart) 中的基础契约：

```dart
enum FlutterVpnServiceState {
  invalid,
  disconnected,
  connecting,
  connected,
  reasserting,
  disconnecting,
}

class ProxyOption {
  final String host;
  final int port;
  final List<String> bypassDomains;
  ProxyOption(this.host, this.port, this.bypassDomains);
}
```

### 第 2 步：构建 UI 状态防抖器（`VpnUiStatus`）

底层状态变化、异步启停锁 `_isOperating` 以及用户意图（例如还在连接中时用户点击断开）之间很容易产生状态抖动。[lib/app/utils/vpn_action_handler.dart](../../lib/app/utils/vpn_action_handler.dart) 用不可变对象 `VpnUiStatus` 统一裁决 UI 应当显示“已连接”还是“过渡动画”：

```dart
bool get isConnected =>
    !isTransitioning && state == FlutterVpnServiceState.connected;

bool get isTransitioning {
  if (state == FlutterVpnServiceState.connected) {
    return desiredConnected == false; // 底层已连，但用户刚点了断开
  }
  if (desiredConnected == true) {
    return true; // 用户刚点了连接，锁定过渡态直到真正 connected
  }
  return state == FlutterVpnServiceState.connecting ||
      state == FlutterVpnServiceState.disconnecting ||
      state == FlutterVpnServiceState.reasserting ||
      isOperating;
}
```

每当 `VPNService.notifyStateChanged(state, params)` 触发时，一旦抵达 `connected` 或 `disconnected` 终态，就会自动 `clearDesiredConnected: true`，让 UI 稳定收敛。

### 第 3 步：理解启动与配置生成全流程（`_prepareConfig` → `start`）

点击“连接”后，从配置组装到接管网络流量的完整时序如下：

```mermaid
sequenceDiagram
    participant UI as "UI / VpnActionHandler"
    participant BizVPN as "VPNService (业务层)"
    participant CoreVPN as "FlutterVpnService (底层)"
    participant Core as "Mihomo (wmimoService)"
    participant OS as "OS 网络栈 (TUN / 系统代理 / NE / VpnService)"

    UI->>BizVPN: start(timeout)
    BizVPN->>BizVPN: ProfileManager.prepare(profile)
    BizVPN->>BizVPN: _prepareConfig(profile) 生成 service_core_patch_final.json & service.json
    BizVPN->>CoreVPN: prepareConfig(config, serviceExePath, ...)
    alt Windows
        BizVPN->>CoreVPN: firewallAddPorts([controlPort, mixedPort])
    end

    BizVPN->>CoreVPN: start(timeout)
    CoreVPN->>CoreVPN: _resolveCorePath() & _resolveConfigFile() -> runtime_active_config.yaml

    alt iOS 平台
        CoreVPN->>OS: 拷贝配置至 App Group & invokeMethod("startVpnService")
    else Desktop & Android
        CoreVPN->>Core: Process.start(coreExe, ["-d", workDir, "-f", configFile])
        loop 轮询探活 (100ms)
            CoreVPN->>Core: GET http://127.0.0.1:controlPort/version
        end
        CoreVPN->>CoreVPN: _startTrafficMonitor(port, secret)
        opt Android 平台
            CoreVPN->>OS: invokeMethod("startVpnService", mixedPort, perApp...)
        end
    end

    CoreVPN-->>BizVPN: VpnServiceWaitResult(done)
    opt autoSetSystemProxy == true (PC)
        BizVPN->>CoreVPN: setSystemProxy(ProxyOption)
        CoreVPN->>OS: 设置系统 HTTP/HTTPS/SOCKS 代理
    end
    BizVPN->>Core: ClashHttpApi.setConfigsMode(savedMode)
    BizVPN->>BizVPN: CoreWatchdog.setUserConnected(true)
    BizVPN-->>UI: notifyStateChanged(connected)
```

### 第 4 步：实现运行期配置合成（`_resolveConfigFile`）

当用户选中某个订阅 YAML 时，不能直接把原文件喂给 Mihomo——必须把 Wmimo 的端口、鉴权密钥、模式、`geox-url`、TUN 开关、Sniffer、NTP 以及分流规则覆写注入进去，同时剥离原订阅中冲突的顶层键。

[third_party/libclash_vpn_service/lib/vpn_service.dart](../../third_party/libclash_vpn_service/lib/vpn_service.dart) 中的 `_resolveConfigFile()` 采用了一种高性能、对大订阅友好的“逐行块过滤 + 头部拼装”策略：

1. **生成标准 `header`**：写入 `mixed-port`、`allow-lan`、`mode`、`log-level`、`external-controller: 127.0.0.1:$port`、`secret`、`ipv6`、`unified-delay`、`tcp-concurrent`、`find-process-mode`、`geox-url`（含失效 `/geo/*` 短路径自动修正回 jsDelivr CDN）。
2. **按需注入 `tun:` 块**：当 `tunMode == true && !Platform.isAndroid` 时，生成：
   ```yaml
   tun:
     enable: true
     stack: mixed # 或用户配置的 gvisor / system / mips
     dns-hijack:
       - "any:53"
       - "tcp://any:53"
     auto-route: true
     auto-detect-interface: true
     strict-route: false
   ```
   （Android 端不让 Mihomo 自己开 TUN，而是由 Android 原生 `VpnService` 接管流量并转发给核心 `mixedPort` 或分应用白/黑名单。）
3. **顶层块精准剔除**：遍历原订阅每一行，遇到无缩进且命中 `overriddenTopLevelKeys`（如 `mixed-port`、`external-controller`、`tun`、`geox-url` 等）的根键时，置 `inOverriddenBlock = true`，跳过该根键及其所有缩进子行，直到遇到下一个根键。
4. **安全兜底与补全**：
   - 非 TUN 模式下将 `listen: ...:53` 改写为 `:1053`，避免非 root 权限绑定 53 端口失败。
   - 若订阅缺少 `dns:`，自动追加带 `fake-ip`（`198.18.0.1/16`）的默认 DNS 配置。
   - 若订阅缺少 `proxy-groups:`，则从 `proxies:` 中按地区关键字提取节点并生成 `节点选择` / `自动选择` / `故障转移` / `GLOBAL` 策略组及兜底 `rules: [MATCH,节点选择]`。
   - 将 `service_core_patch_final.json` 中的 `rules`、`rule-providers` 与 `global-client-fingerprint` 合并进去。
5. **输出终态运行文件**：写入 `<baseDir>/runtime_active_config.yaml` 并交给核心 `-f` 参数启动。

### 第 5 步：打通桌面端 TUN 提权、系统代理与平滑热重载

#### 1) 桌面端 TUN 虚拟网卡权限矩阵

| 平台 | 提权/依赖机制 | 代码实现细节 |
| :--- | :--- | :--- |
| **Windows** | `wintun.dll` + 管理员权限 | `_ensureWintunAvailable` 将 `wintun.dll` 复制到 `workDir` 与核心同级目录；若核心日志出现 `configure tun interface: Access is denied` 或 `Start TUN listening error`，立即停止核心并返回错误码 `403`（`tunCreateAdapterFailedAdmin`）。 |
| **macOS** | SUID `4755` (`root:admin`) | `isServiceAuthorized()` 通过 `stat -f '%u %p'` 与 `ls -l` 检测 root + setuid；`authorizeService()` 支持输入密码走 `sudo -S -k`（通过 stdin 传密码避免命令行泄露）或调用 `osascript` 弹出系统 Touch ID/密码框执行 `chown root:admin && chmod 4755`。 |
| **Linux** | Linux Capabilities (`cap_net_admin,cap_net_bind_service=+ep`) | `isServiceAuthorized()` 优先检测 `getcap` 是否包含 `cap_net_admin`；`authorizeService()` 优先调用图形化 `pkexec setcap ...`，失败时回退 `sudo -S -k setcap` 或 `+sx`。 |

#### 2) 跨平台系统代理编排（`setSystemProxy` / `cleanSystemProxy`）

- **Windows**：通过 `reg add HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings` 写入 `ProxyEnable`、`ProxyServer`、`ProxyOverride`，并通过 `dart:ffi` 直接调用 `wininet.dll` 的 `InternetSetOptionW`（触发 `INTERNET_OPTION_SETTINGS_CHANGED = 39` 与 `INTERNET_OPTION_REFRESH = 37`），实现毫秒级代理生效，无需重启浏览器。清理时还会执行 `ipconfig /flushdns`（`resetAndCleanSystemProxy`）。
- **macOS**：遍历 `networksetup -listallnetworkservices` 拿到的所有活跃网卡（跳过带 `*` 的禁用服务），统一设置 Web / Secure Web / SOCKS 代理与 Bypass 列表。同时 `VPNService.getSystemProxyOptions()` 在 macOS 上优先选取 `en*` IPv4 网卡地址而非 `127.0.0.1`。
- **Linux**：三管齐下，同时兼容 **GNOME**（`gsettings set org.gnome.system.proxy ...`）、**KDE Plasma**（自动探测 `kwriteconfig6`/`kwriteconfig5` 修改 `kioslaverc` 并通过 `qdbus6`/`qdbus` 通知 `kded` 重载配置）以及 **systemd 用户会话**（`systemctl --user import-environment http_proxy https_proxy all_proxy ...`）。

#### 3) 平滑热重载与崩溃看门狗

- **平滑重载（`VPNService.reload(timeout, smooth: true)`）**：当核心已在运行且修改仅涉及订阅/规则时，先重新生成配置文件，再直接调用 `ClashHttpApi.reloadConfigs(force: false, path: configPath)`，无需重启进程和重建 TUN 网卡；若热重载返回错误，自动降级为 `restart(timeout)`。
- **看门狗（`CoreWatchdog`）**：每 4 秒检查一次状态；若 `_userWantsConnected == true` 且非人为操作中（`!VPNService.isOperating`）却发现核心掉线，则自动重启核心，连续失败达 `_maxRetries = 3` 次后停止重试防止死循环。

---

## 4. 跨平台注意点与调试验证命令

### 跨平台注意点

1. **启动残留清理（Proxy Guard）**：`VPNService.init()` 在启动时会主动探测——若 Windows 发现残留 `wmimoService.exe` 进程则先 `stop()`；若 PC 端核心未运行但系统代理仍开启，则自动调用 `cleanSystemProxy()`，防止上次异常崩溃导致用户无法上网。
2. **Android 分应用代理热更新**：Android 端提供 `VPNService.updateAndroidPerApp()`，先更新内存与原生 `saveNativeStartConfig`，若 VPN 处于 `connected` 状态则直接再次调用 `MethodChannel('com.wmimo.app/native_helper').invokeMethod('startVpnService', ...)` 在不重启 Mihomo 进程的情况下刷新 `VpnService.Builder` 的应用白/黑名单。
3. **iOS App Group 与 Network Extension**：iOS 上主 App 无法直接常驻运行 Go 进程，而是通过 `getAppGroupDirectory("group.com.wmimo.app")` 同步配置并由 Packet Tunnel 扩展（`com.wmimo.app.wmimoService`）在独立进程中托管内核与 TUN。

### 调试与验证命令

```bash
# 1. 运行 VPN 状态与底层插件相关单元测试与静态分析
flutter analyze lib/app/local_services lib/app/utils/vpn_action_handler.dart third_party/libclash_vpn_service
flutter test test/vpn_sidebar_status_test.dart

# 2. Linux 检查核心二进制是否已获得 TUN 所需 Capabilities
getcap bind/linux/core/wmimoService

# 3. Linux 检查系统代理是否被正确写入/清理
gsettings get org.gnome.system.proxy mode
systemctl --user show-environment | grep -i proxy || true

# 4. Windows PowerShell 检查系统代理注册表项
# reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable
```

<!-- tutorial-nav -->

---

← 上一篇：[02 · 集成 Mihomo 核心](02-mihomo-core-integration.md) · [教程目录](README.md) · 下一篇：[04 · 订阅解析与链式代理引擎](04-profile-subscription-engine.md) →
