# Wmimo 全模块架构与实现深度指南（Modules）

本目录按架构层级将 Wmimo 的全部功能模块拆分为 **26 篇**独立文档，每篇均包含架构/时序 Mermaid 图、真实源码映射表、核心类与状态流转解析及跨平台坑点。

## 1. 底层核心与运行时（`core/` · 5 篇）

| 文档 | 覆盖范围 |
| :--- | :--- |
| [core/app-bootstrap-and-lifecycle.md](core/app-bootstrap-and-lifecycle.md) | `main.dart`、单实例锁、`Biz` 事件总线、URL Scheme 与前后台生命周期 |
| [core/vpn-service-and-libclash.md](core/vpn-service-and-libclash.md) | `VPNService` 状态机、`VpnActionHandler` 与 `libclash_vpn_service` 跨平台桥接 |
| [core/clash-api-and-config.md](core/clash-api-and-config.md) | `ClashHttpApi` 控制接口与 `ClashConfig` 配置模型 |
| [core/core-watchdog.md](core/core-watchdog.md) | `CoreWatchdog` 核心守护、断连自愈与状态同步 |
| [core/rust-workspace.md](core/rust-workspace.md) | `rust/` 7 个模块化 Crate 职责边界与双重许可说明 |

## 2. 业务引擎与管理器（`engine/` · 7 篇）

| 文档 | 覆盖范围 |
| :--- | :--- |
| [engine/profile-manager.md](engine/profile-manager.md) | `ProfileManager` 与 `SubscriptionConverter` Isolate 并发解析引擎 |
| [engine/profile-patch-and-diversion.md](engine/profile-patch-and-diversion.md) | `ProfilePatchManager` 配置覆写与 `DiversionTemplateManager` 分流模板 |
| [engine/chain-proxy-manager.md](engine/chain-proxy-manager.md) | `ChainProxyManager` 多跳链式代理（`dialer-proxy`）与拓扑校验 |
| [engine/clash-setting-dns-geo-tun.md](engine/clash-setting-dns-geo-tun.md) | `ClashSettingManager`、DNS / Fake-IP、Sniffer、TUN 与 GEO 离线库 |
| [engine/setting-backup-and-sync.md](engine/setting-backup-and-sync.md) | `SettingManager`、WebDAV、iCloud Drive、LAN 同步与原子 ZIP 恢复 |
| [engine/auto-update-and-fdroid.md](engine/auto-update-and-fdroid.md) | `AutoUpdateManager`、`AppDistribution` 渠道隔离与 F-Droid 纯源码桩模块 |
| [engine/board-provider.md](engine/board-provider.md) | 机场面板对接（`BoardProviderManager`、会话持久化、公告与登录步骤页） |

## 3. 五大操作系统原生实现（`platforms/` · 5 篇）

| 文档 | 覆盖范围 |
| :--- | :--- |
| [platforms/android-native.md](platforms/android-native.md) | Android：`VpnService`、分应用热切换代理、QuickTile、通知栏与桌面小组件 |
| [platforms/ios-native.md](platforms/ios-native.md) | iOS：`NEPacketTunnelProvider`、`Libclash.xcframework`、App Group 与控制中心小组件 |
| [platforms/windows-native.md](platforms/windows-native.md) | Windows：Wintun TUN、系统代理、UWP Loopback 豁免、托盘与便携模式 |
| [platforms/macos-native.md](platforms/macos-native.md) | macOS：`osascript` SUID 授权、`networksetup`、菜单栏、LaunchAgent 与 DMG 打包 |
| [platforms/linux-native.md](platforms/linux-native.md) | Linux：`setcap` / `pkexec` TUN、GTK3 桌面集成、XDG 自启动与全格式打包 |

## 4. UI 页面、诊断测速与工程基建（`ui/` · 9 篇）

| 文档 | 覆盖范围 |
| :--- | :--- |
| [ui/theme-navigation-and-onboarding.md](ui/theme-navigation-and-onboarding.md) | `ThemeDefine`、`HomeScreen` 双端壳层、TV 模式、全局快捷键与首次引导流 |
| [ui/home-dashboard-and-traffic.md](ui/home-dashboard-and-traffic.md) | 首页微卡片仪表盘、`TrafficChartCard`、侧边栏 `SidebarTrafficCard` 与 IP / 网站测速 |
| [ui/proxy-board-and-nodes.md](ui/proxy-board-and-nodes.md) | `ProxyBoardScreen` 策略组、节点地区识别、排序过滤与并发测速 |
| [ui/connections-rules-and-logs.md](ui/connections-rules-and-logs.md) | `ConnectionsScreen`、`RulesScreen`、`LogsScreen` 实时流渲染与检索 |
| [ui/speedtest-engine.md](ui/speedtest-engine.md) | `SpeedTestScreen` 多流测速引擎、刻度仪表盘与网络质量评级模型 |
| [ui/netcheck-diagnostics.md](ui/netcheck-diagnostics.md) | `NetCheckScreen` 五步并发诊断流水线、高级域名查询与一键自动修复 |
| [ui/i18n-donate-and-ci.md](ui/i18n-donate-and-ci.md) | Slang 10 语言体系、`DonateScreen` 捐赠模块、自动化测试矩阵与 CI/CD 流水线 |
| [ui/settings-framework-and-qrcode.md](ui/settings-framework-and-qrcode.md) | 声明式设置页框架（`GroupScreen`）、二维码识别与 `InAppWebView` 封装 |
| [ui/tooling-and-scripts.md](ui/tooling-and-scripts.md) | `tool/` 自动化脚本工具箱与标准发版 Checklist |

---

返回：[开发文档总入口](../README.md) · [完整总目录](../DEVELOPMENT.md) · [从零搭建教程](../tutorials/README.md)
