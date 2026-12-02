# Wmimo 开发文档中心（`dev-docs/`）

本目录收录 **Wmimo** 从底层架构到全平台发布的完整中文开发文档，分为 **从零搭建教程**、**全模块深度实现指南** 与 **专题参考手册** 三大板块。

```mermaid
flowchart LR
  Hub["dev-docs/ 总入口"] --> T["tutorials/ (8 篇从零搭建)"]
  Hub --> M["modules/ (26 篇全模块实现)"]
  Hub --> R["专题参考 (Apple / F-Droid / Benchmarks / Licenses)"]
  M --> M1["core/ (5 篇底层核心)"]
  M --> M2["engine/ (7 篇业务引擎)"]
  M --> M3["platforms/ (5 篇五大 OS 原生)"]
  M --> M4["ui/ (9 篇界面与工程基建)"]
```

## 快速入口

- **完整总目录**：[DEVELOPMENT.md](DEVELOPMENT.md)
- **从零搭建主线教程（8 篇）**：[tutorials/README.md](tutorials/README.md)
- **分模块深度实现指南（26 篇）**：[modules/README.md](modules/README.md)

## 专题参考文档

| 文档 | 内容说明 |
| :--- | :--- |
| [APPLE_DEVELOPMENT.md](APPLE_DEVELOPMENT.md) | macOS / iOS 架构、签名证书与打包速查 |
| [FDROID_SUBMISSION.md](FDROID_SUBMISSION.md) | F-Droid 官方主仓提交流程与合规清单 |
| [BENCHMARKS.md](BENCHMARKS.md) | 订阅解析性能基准与多语言完整度矩阵 |
| [LICENSES_AND_COMPONENTS.md](LICENSES_AND_COMPONENTS.md) | 核心组件与许可证架构说明 |
| [rust/README.md](../rust/README.md) | Rust Workspace 说明 |
| [SECURITY.md](../SECURITY.md) | 安全策略、APK SHA-256 证书指纹与 Wintun 验签 |
| [THIRDPARTY_LICENSES.md](../THIRDPARTY_LICENSES.md) | 第三方依赖许可证全文声明 |
