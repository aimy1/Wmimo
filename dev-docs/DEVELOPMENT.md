# Wmimo 全栈开发文档总导航（Developer Hub）

欢迎来到 **Wmimo** 开发文档中心。本目录按 **「从零搭建教程（Tutorials）」** 与 **「分模块架构与实现深度指南（Modules）」** 两大体系独立组织，方便从零复刻项目或针对单个子系统进行二次开发与排障。

---

## 一、从零搭建教程（`dev-docs/tutorials/`）

按项目从最底层到上层发布的构建顺序编写，包含分步命令、核心架构图与最小可运行代码结构：

| 章节 | 文档 | 核心主题 |
| :--- | :--- | :--- |
| **01** | [01-project-bootstrap.md](tutorials/01-project-bootstrap.md) | Flutter 跨平台工程初始化、目录分层、`pubspec.yaml` 与 `Biz` 启动骨架 |
| **02** | [02-mihomo-core-integration.md](tutorials/02-mihomo-core-integration.md) | 集成 Mihomo Go 核心、二进制下载脚本与本地 HTTP / WebSocket Controller 通信 |
| **03** | [03-vpn-tun-tunnel.md](tutorials/03-vpn-tun-tunnel.md) | 打通底层 `VPNService`、TUN 虚拟网卡与系统代理（Android / iOS / 桌面端） |
| **04** | [04-profile-subscription-engine.md](tutorials/04-profile-subscription-engine.md) | YAML 订阅 Isolate 并发解析、配置覆写、分流模板与多跳链式代理引擎 |
| **05** | [05-ui-shell-and-navigation.md](tutorials/05-ui-shell-and-navigation.md) | `ThemeDefine` 设计令牌、桌面侧边栏 / 移动底栏双端壳层与首次两步引导流 |
| **06** | [06-proxy-dashboard-and-tools.md](tutorials/06-proxy-dashboard-and-tools.md) | 首页微卡片仪表盘、流量波形、代理节点面板、测速引擎与五步网络诊断 |
| **07** | [07-i18n-backup-and-sync.md](tutorials/07-i18n-backup-and-sync.md) | Slang 10 语言国际化、安全存储与 WebDAV / iCloud / ZIP 备份同步 |
| **08** | [08-testing-ci-and-release.md](tutorials/08-testing-ci-and-release.md) | 单元测试、性能基准、GitHub Actions 全平台自动发布与 F-Droid 开源打包 |

---

## 二、分模块深度实现指南（`dev-docs/modules/`）

### 1. 底层核心与运行时（`modules/core/`）
- [app-bootstrap-and-lifecycle.md](modules/core/app-bootstrap-and-lifecycle.md) — 应用启动引导、单实例锁、`Biz` 事件总线、URL Scheme 与生命周期
- [vpn-service-and-libclash.md](modules/core/vpn-service-and-libclash.md) — `VPNService` 状态机与 `third_party/libclash_vpn_service` 跨平台桥接
- [clash-api-and-config.md](modules/core/clash-api-and-config.md) — `ClashHttpApi` 控制协议与 `ClashConfig` 配置模型
- [core-watchdog.md](modules/core/core-watchdog.md) — `CoreWatchdog` 核心守护、断连恢复与状态同步
- [rust-workspace.md](modules/core/rust-workspace.md) — `rust/` 7 个模块化 Crate 职责边界与双重许可说明

### 2. 业务引擎与管理器（`modules/engine/`）
- [profile-manager.md](modules/engine/profile-manager.md) — `ProfileManager` 与 `SubscriptionConverter` Isolate 并发解析引擎
- [profile-patch-and-diversion.md](modules/engine/profile-patch-and-diversion.md) — `ProfilePatchManager` 配置覆写与 `DiversionTemplateManager` 分流模板
- [chain-proxy-manager.md](modules/engine/chain-proxy-manager.md) — `ChainProxyManager` 多跳链式代理（`dialer-proxy`）与拓扑校验
- [clash-setting-dns-geo-tun.md](modules/engine/clash-setting-dns-geo-tun.md) — `ClashSettingManager`、DNS / Fake-IP、Sniffer、TUN 与 GEO 离线库管理
- [setting-backup-and-sync.md](modules/engine/setting-backup-and-sync.md) — `SettingManager`、WebDAV、iCloud Drive、局域网同步与原子 ZIP 恢复
- [auto-update-and-fdroid.md](modules/engine/auto-update-and-fdroid.md) — `AutoUpdateManager`、`AppDistribution` 渠道隔离与 F-Droid 纯源码桩模块
- [board-provider.md](modules/engine/board-provider.md) — 机场面板对接（`BoardProviderManager`、会话持久化、公告与登录流程）

### 3. 五大操作系统原生实现（`modules/platforms/`）
- [android-native.md](modules/platforms/android-native.md) — Android：`VpnService`、分应用热切换代理、快捷磁贴、通知栏与桌面小组件
- [ios-native.md](modules/platforms/ios-native.md) — iOS：`NEPacketTunnelProvider`、`Libclash.xcframework`、App Group 与控制中心小组件
- [windows-native.md](modules/platforms/windows-native.md) — Windows：Wintun TUN、系统代理、UWP Loopback 豁免、托盘与便携模式
- [macos-native.md](modules/platforms/macos-native.md) — macOS：`osascript` SUID 授权、`networksetup`、菜单栏、LaunchAgent 与 DMG 打包
- [linux-native.md](modules/platforms/linux-native.md) — Linux：`setcap` / `pkexec` TUN、GTK3 桌面集成、XDG 自启动与全格式打包

### 4. UI 页面、诊断测速与工程基建（`modules/ui/`）
- [theme-navigation-and-onboarding.md](modules/ui/theme-navigation-and-onboarding.md) — `ThemeDefine`、`HomeScreen` 双端壳层、TV 模式、全局快捷键与首次引导流
- [home-dashboard-and-traffic.md](modules/ui/home-dashboard-and-traffic.md) — 首页微卡片仪表盘、`TrafficChartCard`、侧边栏 `SidebarTrafficCard` 与 IP / 网站测试卡片
- [proxy-board-and-nodes.md](modules/ui/proxy-board-and-nodes.md) — `ProxyBoardScreen` 策略组、节点地区识别、排序过滤与并发测速
- [connections-rules-and-logs.md](modules/ui/connections-rules-and-logs.md) — `ConnectionsScreen`、`RulesScreen`、`LogsScreen` 实时流渲染与检索
- [speedtest-engine.md](modules/ui/speedtest-engine.md) — `SpeedTestScreen` 多流测速引擎、刻度仪表盘与网络质量评级
- [netcheck-diagnostics.md](modules/ui/netcheck-diagnostics.md) — `NetCheckScreen` 五步并发诊断流水线、高级域名查询与一键修复
- [i18n-donate-and-ci.md](modules/ui/i18n-donate-and-ci.md) — Slang 10 语言体系、`DonateScreen` 捐赠模块、自动化测试矩阵与 CI/CD 流水线
- [settings-framework-and-qrcode.md](modules/ui/settings-framework-and-qrcode.md) — 声明式设置页框架（`GroupScreen`）、二维码识别与 `InAppWebView` 封装
- [tooling-and-scripts.md](modules/ui/tooling-and-scripts.md) — `tool/` 自动化脚本工具箱与标准发版 Checklist

---

## 三、专题参考文档

| 文档 | 说明 |
| :--- | :--- |
| [APPLE_DEVELOPMENT.md](APPLE_DEVELOPMENT.md) | macOS / iOS 架构、签名证书与打包速查 |
| [FDROID_SUBMISSION.md](FDROID_SUBMISSION.md) | F-Droid 官方主仓提交流程与合规清单 |
| [BENCHMARKS.md](BENCHMARKS.md) | 订阅解析吞吐基准与多语言完整度矩阵 |
| [LICENSES_AND_COMPONENTS.md](LICENSES_AND_COMPONENTS.md) | 核心组件与许可证架构说明 |
| [rust/README.md](../rust/README.md) | Rust Workspace 说明 |
| [SECURITY.md](../SECURITY.md) | 安全策略、APK SHA-256 证书指纹与 Wintun 验签 |
| [THIRDPARTY_LICENSES.md](../THIRDPARTY_LICENSES.md) | 第三方依赖许可证全文声明 |
