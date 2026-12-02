# 从零搭建 Wmimo 分步教程（Tutorials）

本系列按**从最底层到上层发布**的真实工程顺序组织，共 8 篇，适合希望从零理解、复刻或系统学习跨平台 Clash / Mihomo 客户端架构的开发者。

| 顺序 | 教程文档 | 关键产出 |
| :--- | :--- | :--- |
| **01** | [01-project-bootstrap.md](01-project-bootstrap.md) | Flutter 跨平台工程骨架、目录分层、`pubspec.yaml` 与 `Biz` 启动框架 |
| **02** | [02-mihomo-core-integration.md](02-mihomo-core-integration.md) | 集成 Mihomo Go 核心、自动下载脚本与本地 HTTP / WebSocket Controller 通信 |
| **03** | [03-vpn-tun-tunnel.md](03-vpn-tun-tunnel.md) | 打通 `VPNService`、TUN 虚拟网卡与全平台系统代理 |
| **04** | [04-profile-subscription-engine.md](04-profile-subscription-engine.md) | YAML Isolate 并发订阅解析、配置覆写、分流模板与链式代理引擎 |
| **05** | [05-ui-shell-and-navigation.md](05-ui-shell-and-navigation.md) | `ThemeDefine` 设计令牌、桌面侧边栏 / 移动底栏双端壳层与首次两步引导流 |
| **06** | [06-proxy-dashboard-and-tools.md](06-proxy-dashboard-and-tools.md) | 首页微卡片仪表盘、实时流量曲线、代理节点面板、测速引擎与五步网络诊断 |
| **07** | [07-i18n-backup-and-sync.md](07-i18n-backup-and-sync.md) | Slang 10 语言国际化、安全存储与 WebDAV / iCloud / ZIP 备份同步 |
| **08** | [08-testing-ci-and-release.md](08-testing-ci-and-release.md) | 单元测试、性能基准、GitHub Actions 全平台自动发布与 F-Droid 开源构建 |

---

返回：[开发文档总入口](../README.md) · [完整总目录](../DEVELOPMENT.md) · [分模块深度实现](../modules/README.md)
