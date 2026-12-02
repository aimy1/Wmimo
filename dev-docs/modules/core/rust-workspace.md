# Rust Workspace 核心库架构解析（Rust Workspace）

本文档深入分析 `rust/` 目录下模块化 Rust 工作区的整体架构、[rust/Cargo.toml](../../../rust/Cargo.toml)、[rust/README.md](../../../rust/README.md) 以及 `rust/crates/` 下全部 7 个 crate 的依赖拓扑、核心类型与实现细节。

## 1. 工作区定位与架构概览

`rust/` 工作区是 Wmimo 面向跨平台代理控制面的模块化 Rust 核心库集合（`edition = "2021"`, `version = "0.1.0"`, `resolver = "2"`）。它以清晰的层次将底层 OS 能力、配置合成、Mihomo 通信与生命周期管理封装为高内聚的异步 Rust crate，最终通过顶层门面 `wmimo_bridge`（`WmimoController`）向上层提供统一的控制、状态快照与广播流接口。

> **架构现状说明**：当前 Flutter 主应用（`lib/`）在生产构建中主要通过 `VPNService`（[lib/app/local_services/vpn_service.dart](../../../lib/app/local_services/vpn_service.dart)）与纯 Dart 实现的 `third_party/libclash_vpn_service` 直接调度核心；`rust/` 工作区作为一个独立的模块化 Rust 引擎层存在，尚未通过 `flutter_rust_bridge` 接入 `pubspec.yaml` 或 `lib/`。

```mermaid
flowchart TD
    Bridge["wmimo_bridge (WmimoController 全局编排门面)"]

    CoreMgr["wmimo_core_mgr (CoreManager 核心子进程生命周期)"]
    ConfigEng["wmimo_config_engine (ConfigEngine 订阅拉取与 YAML 合成)"]
    Client["wmimo_client (MihomoClient REST & WebSocket 客户端)"]
    Firewall["wmimo_firewall (FirewallManager 管理员检测与防火墙规则)"]
    SysProxy["wmimo_sys_proxy (SysProxy 跨平台系统代理)"]
    Common["wmimo_common (WmimoError / ProxyMode / ServiceStatus 等公共模型)"]

    Bridge --> CoreMgr
    Bridge --> ConfigEng
    Bridge --> Client
    Bridge --> Firewall
    Bridge --> SysProxy
    Bridge --> Common

    CoreMgr --> Client
    CoreMgr --> Common
    ConfigEng --> Common
    Client --> Common
    Firewall --> Common
    SysProxy --> Common
```

---

## 2. 核心源码文件映射表

| Crate 名称 | 清单路径 | 源码路径 | 核心定位与导出符号 |
| :--- | :--- | :--- | :--- |
| Workspace 根配置 | [rust/Cargo.toml](../../../rust/Cargo.toml) | [rust/README.md](../../../rust/README.md) | 7 个成员 crate 声明、统一工作区依赖版本与 MIT/Apache-2.0 许可声明 |
| `wmimo_common` | [Cargo.toml](../../../rust/crates/wmimo_common/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_common/src/lib.rs) | `WmimoError`、`Result<T>`、`ProxyMode`、`TunnelState`、`AppSetting`、`ServiceStatus`、`ProxyNode`、`ConnectionSnapshot` |
| `wmimo_client` | [Cargo.toml](../../../rust/crates/wmimo_client/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_client/src/lib.rs) | `MihomoClient`：Controller REST API 封装与 `/traffic`、`/logs` WebSocket 广播流 |
| `wmimo_config_engine` | [Cargo.toml](../../../rust/crates/wmimo_config_engine/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_config_engine/src/lib.rs) | `ConfigEngine`、`SubscriptionUserInfo`：订阅下载、`subscription-userinfo` 解析、YAML Mixin 合成 |
| `wmimo_core_mgr` | [Cargo.toml](../../../rust/crates/wmimo_core_mgr/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_core_mgr/src/lib.rs) | `CoreManager`：异步子进程拉起/停止、`-d`/`-f` 传参、`wait_for_ready` 探活与运行态检查 |
| `wmimo_firewall` | [Cargo.toml](../../../rust/crates/wmimo_firewall/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_firewall/src/lib.rs) | `FirewallManager`：提权检测（`is_admin`）、Windows `netsh advfirewall` 应用与端口放行 |
| `wmimo_sys_proxy` | [Cargo.toml](../../../rust/crates/wmimo_sys_proxy/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_sys_proxy/src/lib.rs) | `SysProxy`：Windows 注册表 + WinINet FFI、Linux `gsettings`、macOS `networksetup` |
| `wmimo_bridge` | [Cargo.toml](../../../rust/crates/wmimo_bridge/Cargo.toml) | [src/lib.rs](../../../rust/crates/wmimo_bridge/src/lib.rs) | `WmimoController`：整合全部 6 个底层 crate，管理持久化与 `broadcast` 事件流 |

---

## 3. 工作区配置与许可架构

### 3.1 `rust/Cargo.toml` 统一依赖基线

[rust/Cargo.toml](../../../rust/Cargo.toml#L1-L47) 采用 `[workspace.package]` 与 `[workspace.dependencies]` 集中管理核心技术栈：
- **异步运行时**：`tokio = "1.38"`（`full` features）、`futures-util = "0.3"`
- **网络与协议**：`reqwest = "0.12"`（`default-features = false`, `json`, `rustls-tls`, `stream`）、`tokio-tungstenite = "0.23"`（`rustls-tls-webpki-roots`）
- **序列化**：`serde = "1.0"`、`serde_json = "1.0"`、`serde_yaml = "0.9"`
- **同步原语与系统目录**：`parking_lot = "0.12"`、`directories = "5.0"`、`chrono = "0.4"`、`uuid = "1.8"`
- **错误处理与日志**：`thiserror = "1.0"`、`anyhow = "1.0"`、`tracing = "0.1"`、`tracing-subscriber = "0.3"`

### 3.2 双重许可与组合分发声明

根据 [rust/Cargo.toml](../../../rust/Cargo.toml#L17-L20) 与 [rust/README.md](../../../rust/README.md#L15-L28)：
- `rust/crates/` 下的 7 个 crate 作为独立组件时采用 **MIT OR Apache-2.0** 双重许可。
- 当随 Wmimo 客户端整体编译链接分发时，组合产物遵循 **GPL-3.0-or-later**（依据 GPL-3.0 Section 5，MIT 与 Apache-2.0 均单向兼容 GPL-3.0）。

---

## 4. 全部 7 个 Crate 深度解析

### 4.1 `wmimo_common`（基础模型与错误契约）

[rust/crates/wmimo_common/src/lib.rs](../../../rust/crates/wmimo_common/src/lib.rs#L1-L236) 是工作区的唯一无内部依赖基础包，定义统一边界类型：
- **错误枚举 `WmimoError`**（基于 `thiserror` 并实现 `Serialize`/`Deserialize` 与 `From<std::io::Error>`）：包含 `Io`、`Serialization`、`Network`、`Core`、`SystemProxy`、`Config`、`NotFound`、`PermissionDenied`、`Custom`，并导出别名 `pub type Result<T> = std::result::Result<T, WmimoError>;`。
- **核心状态枚举**：
  - `ProxyMode`（`Rule` / `Global` / `Direct`，默认 `Rule`）
  - `TunnelState`（`Disconnected` / `Connecting` / `Connected` / `Disconnecting` / `Error`，默认 `Disconnected`）
- **监控与配置结构体**：`TrafficData`、`MemoryData`、`LogMessage`、`ConnectionMetadata`、`ConnectionInfo`、`ConnectionSnapshot`、`DelayHistory`、`ProxyNode`、`ProfileItem`、`AppSetting`（默认 `mixed_port: 7890`、`control_port: 9090`、`dns_listen_port: 1053`、`fake_ip: true`、`system_proxy: true`）以及 `ServiceStatus`。

### 4.2 `wmimo_client`（Mihomo Controller 异步客户端）

[rust/crates/wmimo_client/src/lib.rs](../../../rust/crates/wmimo_client/src/lib.rs#L1-L328) 实现 `MihomoClient`：
- **HTTP REST 控制**：内置 10 秒超时的 `reqwest::Client`，通过 `auth_headers()` 注入 `Authorization: Bearer <secret>`，提供：
  - `get_version()`（`GET /version`）
  - `reload_config(config_path)`（`PUT /configs?force=true`）
  - `set_mode(mode)`（`PATCH /configs`）
  - `get_proxies()`（`GET /proxies` 反序列化为 `HashMap<String, ProxyNode>`）
  - `select_proxy(group_name, target_proxy_name)`（`PUT /proxies/{group}`，内置基于 `url::form_urlencoded` 的路径编码）
  - `test_proxy_delay(proxy_name, test_url, timeout_ms)`（`GET /proxies/{name}/delay`）
  - `get_connections()`、`close_connection(id)`、`close_all_connections()`
- **WebSocket 广播流**：
  - `start_traffic_stream(&self, tx: broadcast::Sender<TrafficData>)` 连接 `ws://.../traffic`，断线每 2 秒自动重连。
  - `start_logs_stream(&self, tx: broadcast::Sender<LogMessage>, log_level: &str)` 连接 `ws://.../logs?level=...`，补充 `Utc::now()` 时间戳并广播至 `broadcast::Sender`，断线每 3 秒自动重连。

### 4.3 `wmimo_config_engine`（订阅抓取与 YAML 合成引擎）

[rust/crates/wmimo_config_engine/src/lib.rs](../../../rust/crates/wmimo_config_engine/src/lib.rs#L1-L252) 提供 `ConfigEngine` 与 `SubscriptionUserInfo`：
- **远程订阅抓取（`fetch_subscription`）**：使用 30 秒超时与 `User-Agent: clash.meta/v1.18.0 Mihomo/Wmimo` 拉取远程配置，同时解析响应头 `subscription-userinfo`（`upload`、`download`、`total`、`expire` Unix 时间戳）为 `SubscriptionUserInfo`。
- **YAML Mixin 合成（`build_final_config`）**：将原始订阅反序列化为 `serde_yaml::Value`（非法或非 Mapping 时回退或报错），执行四步覆盖：
  1. 注入基础参数：`mixed-port`、`allow-lan`、`mode`、`log-level`、`external-controller`（`127.0.0.1:<control_port>`）、`secret`。
  2. 注入 `tun:` 块：`enable: setting.tun_mode`、`stack: "mixed"`、`auto-route: true`、`auto-detect-interface: true`、`dns-hijack: ["any:53", "tcp://any:53"]`。
  3. 注入 `dns:` 块：监听 `127.0.0.1:<dns_listen_port>`，按 `setting.fake_ip` 选择 `fake-ip` 或 `redir-host`，配置 `fake-ip-range: 198.18.0.1/16` 与 DoH/DoT `nameserver` / `fallback`。
  4. 若传入非空 `custom_rules`，将其**前置**插入到现有 `rules` 序列顶部以保证优先匹配。

### 4.4 `wmimo_core_mgr`（核心子进程管理器）

[rust/crates/wmimo_core_mgr/src/lib.rs](../../../rust/crates/wmimo_core_mgr/src/lib.rs#L1-L166) 中的 `CoreManager` 通过 `Arc<Mutex<CoreState>>`（`parking_lot::Mutex`）线程安全地托管核心进程：
- **启动流程（`start`）**：先调用 `self.stop().await` 清理旧实例，检查 `core_path` 存在性后通过 `tokio::process::Command` 启动 `-d <work_dir> -f <config_path>`（`stdout`/`stderr` 设为 `Stdio::piped()`；Windows 平台附带 `CREATE_NO_WINDOW = 0x08000000` 隐藏控制台黑框）。
- **API 就绪探活（`wait_for_ready`）**：构造 `MihomoClient::new("127.0.0.1", control_port, secret)` 后每 200 ms 轮询 `client.get_version()`，最长等待 10 秒，就绪后返回 `MihomoClient`。
- **停止与存活探测**：`stop()` 原子取出 `child` 并 `kill().await` + `wait().await`；`is_running()` 通过 `child.try_wait()` 检查进程是否仍在运行，若已退出则自动清理 `child` 与 `client`。

### 4.5 `wmimo_firewall`（权限检测与防火墙助手）

[rust/crates/wmimo_firewall/src/lib.rs](../../../rust/crates/wmimo_firewall/src/lib.rs#L1-L146) 封装 `FirewallManager`：
- **提权检测（`is_admin`）**：Windows 调用 `cmd /c net session >nul 2>&1` 判断；非 Windows 通过 `libc::geteuid() == 0` 判断。
- **防火墙规则下发（`add_app_rule` / `add_port_rules`）**：Windows 通过 `netsh advfirewall firewall add rule` 分别添加入站允许程序规则与 TCP/UDP 端口规则；非 Windows 平台当前为安全空实现直接返回 `Ok(())`。

### 4.6 `wmimo_sys_proxy`（跨平台系统代理编排）

[rust/crates/wmimo_sys_proxy/src/lib.rs](../../../rust/crates/wmimo_sys_proxy/src/lib.rs#L1-L199) 暴露 `SysProxy::{enable, disable, is_enabled}`：
- **Windows**：使用 `winreg` 读写 `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings`（`ProxyEnable`、`ProxyServer`、`ProxyOverride`，内置局域网/回环默认绕过列表），并通过 FFI 链接 `wininet` 调用 `InternetSetOptionW(null_mut(), 39, ...)` 与 `InternetSetOptionW(null_mut(), 37, ...)` 即时刷新。
- **Linux**：调用 `gsettings` 修改 `org.gnome.system.proxy` 的 `mode`（`manual` / `none`）及 `http`/`https` 主机与端口。
- **macOS**：遍历 `["Wi-Fi", "Ethernet"]` 调用 `networksetup` 配置并开关 `-setwebproxy` / `-setsecurewebproxy`。

### 4.7 `wmimo_bridge`（全局控制门面 `WmimoController`）

[rust/crates/wmimo_bridge/src/lib.rs](../../../rust/crates/wmimo_bridge/src/lib.rs#L1-L361) 将上述 6 个 crate 聚合为单一控制器 `WmimoController`：

- **目录布局（`WmimoController::init`）**：借助 `directories::ProjectDirs::from("com", "Wmimo", "WmimoApp")` 定位系统应用数据目录 `app_dir`，初始化子目录 `profiles/` 与 `core_work/`，核心路径约定为 `app_dir/mihomo(.exe)`，并加载 `settings.json` 与 `profiles.json`。
- **并发与广播通道**：使用 `parking_lot::RwLock` 保护 `settings`、`status`、`profiles`，通过三个 `tokio::sync::broadcast` 通道向外部订阅者推送实时数据：
  - `traffic_tx`（容量 `128`）
  - `logs_tx`（容量 `256`）
  - `status_tx`（容量 `32`）
- **核心业务流程（`start_proxy`）**：置状态 `Connecting` -> 查找 `enabled` 订阅并读取 YAML -> `ConfigEngine::build_final_config` 生成 `core_work/config.yaml` -> `FirewallManager` 放行核心与端口 -> `CoreManager::start` 拉起 Mihomo 并等待就绪 -> 启动 `start_traffic_stream` / `start_logs_stream` -> 若 `setting.system_proxy && !setting.tun_mode` 则启用 `SysProxy` -> 置状态 `Connected` 并广播 `ServiceStatus`。

---

## 5. 跨平台注意点与常见坑点

1. **`wmimo_firewall` 的 Unix 编译依赖注意点**：在 [rust/crates/wmimo_firewall/src/lib.rs#L51](../../../rust/crates/wmimo_firewall/src/lib.rs#L51) 中，`#[cfg(unix)]` 分支调用了 `libc::geteuid()`，但 [rust/crates/wmimo_firewall/Cargo.toml](../../../rust/crates/wmimo_firewall/Cargo.toml) 与根 [rust/Cargo.toml](../../../rust/Cargo.toml) 均未声明 `libc` 依赖。在 Linux/macOS 上直接对 workspace 执行 `cargo check` 时若未补充 `libc` 依赖会触发 `unresolved crate libc` 编译错误。
2. **Rust 引擎与 Dart 引擎实现范围差异**：
   - `wmimo_sys_proxy` 在 Linux 上仅操作 GNOME `gsettings`，macOS 仅枚举固定列表 `["Wi-Fi", "Ethernet"]`；而生产链路 `FlutterVpnService` 额外覆盖了 KDE `kioslaverc`、`systemd --user` 环境变量以及 `networksetup -listallnetworkservices` 动态网卡发现。
   - `wmimo_core_mgr` 启动后会将核心 `stdout`/`stderr` 设为 `Stdio::piped()`，但未异步消费管道输出；若核心开启 `debug` 日志并长时间运行且未读取子进程管道，理论上有缓冲区写满阻塞的风险（生产链路 Dart 侧会持续 drain 到 `service_core.log`）。
3. **规则合并方向差异**：`ConfigEngine::build_final_config` 会把 `custom_rules` 插入到原始 `rules` 列表**之前**，符合 Clash 从上到下优先匹配规则的语义。

---

## 6. 调试与验证命令

```bash
# 进入 Rust 工作区根目录检查语法与类型（注：Linux/macOS 需留意 wmimo_firewall 中 libc 依赖）
cd rust && cargo check --workspace

# 仅检查基础公共与客户端/配置引擎 crate（不涉及 libc）
cd rust && cargo check -p wmimo_common -p wmimo_client -p wmimo_config_engine -p wmimo_core_mgr -p wmimo_sys_proxy

# 运行工作区单元测试与代码格式检查
cd rust && cargo test --workspace
cd rust && cargo fmt --check
```
