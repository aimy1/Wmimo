# 第 2 步 — 集成 Mihomo Go 核心与本地 Controller HTTP/WS 通信

> 本文是 Wmimo「从零搭建教程」系列的第 2 篇，讲解如何通过自动化脚本拉取各平台 Mihomo（Clash Meta）核心二进制与 Wintun 驱动、建立强类型核心配置模型，并通过本地 RESTful HTTP 与流式接口实现代理控制、测速、DNS 查询与日志/流量监控。

## 1. 模块定位与边界

Wmimo 本身不实现底层加密协议栈（如 VMess / VLESS / Trojan / Hysteria2 / TUIC 等），而是采用 **GUI 控制面 + Mihomo Go 数据面** 的前后端分离架构：

- **二进制分发与定位层**：[tool/download_all_cores.dart](../../tool/download_all_cores.dart) 负责在构建期将各架构 Mihomo 内核下载并标准化命名为 `wmimoService` / `wmimoService.exe` / `libwmimoService.so`，运行期由 `PathUtils.serviceExePath()` 与 `FlutterVpnService._resolveCorePath()` 定位启动。
- **配置序列化层**：[lib/app/clash/clash_config.dart](../../lib/app/clash/clash_config.dart) 与 [lib/app/modules/clash_setting_manager.dart](../../lib/app/modules/clash_setting_manager.dart) 将 Mihomo 的 YAML/JSON 字段映射为强类型 Dart 模型 `RawConfig`，并通过 `MapHelper.removeNullOrEmpty` 实现精准的覆写（Overwrite）裁剪。
- **Controller 通信层**：[lib/app/clash/clash_http_api.dart](../../lib/app/clash/clash_http_api.dart) 封装与 Mihomo `external-controller`（默认 `127.0.0.1:9090`，携带 `Authorization: Bearer <secret>`）的所有交互接口。

---

## 2. 核心源码文件映射表

| 模块 / 文件 | 职责定位 | 源码路径 |
| :--- | :--- | :--- |
| 多平台核心下载脚本 | 拉取 `v1.19.34` 各平台 Mihomo 核心与 `wintun.dll`，并合成 macOS Universal 二进制 | [tool/download_all_cores.dart](../../tool/download_all_cores.dart) |
| Controller API 客户端 | 封装 `/configs`、`/proxies`、`/group/.../delay`、`/connections`、`/logs`、`/dns/query` 等接口 | [lib/app/clash/clash_http_api.dart](../../lib/app/clash/clash_http_api.dart) |
| 核心配置数据模型 | 定义 `RawConfig`、`RawTun`、`RawDNS`、`RawSniffer`、`RawExtension` 及覆写清洗器 `MapHelper` | [lib/app/clash/clash_config.dart](../../lib/app/clash/clash_config.dart) |
| 核心设置管理器 | 维护默认 DNS/TUN 配置、生成 `service_core_patch_final.json` 并绑定 `ClashHttpApi` 回调 | [lib/app/modules/clash_setting_manager.dart](../../lib/app/modules/clash_setting_manager.dart) |
| 统一结果包装器 | 提供 `ReturnResult<T>` 与 `ReturnResultError` 错误传递模型 | [lib/app/runtime/return_result.dart](../../lib/app/runtime/return_result.dart) |
| 底层 HTTP 封装 | 封装 `HttpClient` 请求、代理端口路由、Punycode 编码与超时控制 | [lib/app/utils/http_utils.dart](../../lib/app/utils/http_utils.dart) |

---

## 3. 从零搭建步骤

### 第 1 步：下载并放置各平台 Mihomo Go 核心

Wmimo 将核心版本锁定在 `v1.19.34`（见 `tool/download_all_cores.dart` 中的 `kVersion` 与 `AppUtils.getCoreVersion()`）。运行以下命令即可自动下载并解压到指定目录：

```bash
# 下载全平台 Mihomo 核心与 Wintun 驱动（已存在且大于 1MB 的文件会自动跳过）
dart run tool/download_all_cores.dart

# 强制重新下载并覆盖
dart run tool/download_all_cores.dart --force
```

脚本内置了多镜像回退（`github.com` 直连及 `gh-proxy.com` / `ghproxy.net` / `github.moeyy.xyz` 镜像，优先调用系统 `curl`，失败后回退 Dart `HttpClient`），各平台落盘路径如下：

| 目标平台 / 架构 | 下载源格式 | 工程目标路径 |
| :--- | :--- | :--- |
| Windows x64 | `.zip` | `bind/windows/core/wmimoService.exe` 与 `build/windows/x64/runner/Release/wmimoService.exe` |
| Windows ARM64 | `.zip` | `bind/windows/core_arm64/wmimoService.exe` |
| Android arm64-v8a | `.gz` | `android/app/src/main/jniLibs/arm64-v8a/libwmimoService.so` |
| Android armeabi-v7a | `.gz` | `android/app/src/main/jniLibs/armeabi-v7a/libwmimoService.so` |
| Android x86_64 | `.gz` | `android/app/src/main/jniLibs/x86_64/libwmimoService.so` |
| Linux amd64 / arm64 | `.gz` | `bind/linux/core/wmimoService` / `bind/linux/core_arm64/wmimoService` |
| macOS arm64 / amd64 | `.gz` | 分别下载后在 macOS 上通过 `lipo -create` 合并为 Universal Binary `bind/macos/core/wmimoService` |
| Windows Wintun (0.14.1) | `.zip` | `bind/windows/core/wintun.dll` 与 `bind/windows/core_arm64/wintun.dll` |

> [!IMPORTANT]
> Android 10+ 禁止在可写应用私有目录（如 `filesDir`）中直接 `exec()` 可执行文件，因此 Android 端将 Mihomo 核心伪装命名为 `libwmimoService.so` 放入 `jniLibs/<abi>/`；打包 APK 时由系统自动解压至只读且具备执行权限的 `applicationInfo.nativeLibraryDir`。

### 第 2 步：构建强类型核心配置模型（`RawConfig`）

在 [lib/app/clash/clash_config.dart](../../lib/app/clash/clash_config.dart) 中，Wmimo 使用 `@JsonSerializable(explicitToJson: true)` 对 Mihomo 配置全量建模。顶层 `RawConfig` 覆盖了代理端口（`mixed-port`）、运行模式（`mode`: `rule`/`global`/`direct`）、`external-controller`、`secret`、`dns`（`RawDNS`）、`tun`（`RawTun`）、`sniffer`（`RawSniffer`）、`geox-url`（`RawGeoXUrl`）以及 Wmimo 私有扩展段 `extension`（`RawExtension`）。

这里有一个关键技巧：**Wmimo 的“覆写开关（`overwrite` / `overwrite-*`）”裁剪机制**。很多结构体同时支持“使用全局覆盖配置”与“保留原订阅字段”。`MapHelper.removeNullOrEmpty` 会在导出 `service_core_patch_final.json` 时递归处理三件事：
1. 删除所有值为 `null` 的字段，避免零值覆盖订阅原有配置。
2. 若遇到 `overwrite: false`（当 `removeNotOverWrite == true`），整个子对象会被置空并从最终 JSON 中剔除。
3. 若遇到 `overwrite-rules: false` 等 `overwrite-<key>` 开关，不仅移除开关字段本身，还会在值为非 `true` 时连带移除对应的 `<key>`（如 `rules`）字段。

### 第 3 步：初始化 Controller 端口、Secret 与连接模型

在 [lib/app/modules/clash_setting_manager.dart](../../lib/app/modules/clash_setting_manager.dart) 的 `ClashSettingManager.init()` 中，首先把动态获取端口与密钥的闭包注入到 `ClashHttpApi`：

```dart
ClashHttpApi.getControlPort = () => getControlPort(); // 默认解析 ExternalController "127.0.0.1:9090"
ClashHttpApi.getSecret = () => _setting.Secret ?? "";  // 首次启动由 Did.getDid().substring(8, 24) 生成
```

紧接着，[lib/app/clash/clash_http_api.dart](../../lib/app/clash/clash_http_api.dart) 中的所有请求统一通过 `getHeaders(secret)` 注入鉴权头：

```dart
static String host = "http://127.0.0.1";
static String wshost = "ws://127.0.0.1";
static const int timeoutSeconds = 5;

static Map<String, String> getHeaders(String secret) {
  Map<String, String> headers = {};
  if (secret.isNotEmpty) {
    headers["Authorization"] = "Bearer $secret";
  }
  headers[HttpHeaders.contentTypeHeader] = "application/json; charset=UTF-8";
  return headers;
}
```

### 第 4 步：实现 Flutter 与 Mihomo Controller 的通信交互

核心通过命令行参数 `-d <workDir> -f <runtimeConfig>` 启动后，Flutter 与 Mihomo 之间的完整通信链路如下所示：

```mermaid
sequenceDiagram
    participant App as "Flutter (ClashSettingManager / UI)"
    participant Api as "ClashHttpApi"
    participant Core as "Mihomo Controller (127.0.0.1:9090)"

    Note over App,Core: 1. 核心启动探活
    loop 每 100ms 轮询直到超时
        App->>Core: GET /version (Bearer secret)
        Core-->>App: 200 OK
    end

    Note over App,Core: 2. 查询与切换策略组节点
    App->>Api: getProxies()
    Api->>Core: GET /proxies & GET /providers/proxies
    Core-->>Api: JSON (proxies + providers)
    Api-->>App: List<ClashProxiesNode> (含递归延迟 updateGroupDelay)

    App->>Api: setProxiesNode(group, node)
    Api->>Core: PUT /proxies/{encodeGroup} {"name": node}
    Core-->>Api: 204 No Content

    Note over App,Core: 3. 运行时配置热更新 / 模式切换
    App->>Api: setConfigsMode("rule" / "global" / "direct")
    Api->>Core: PATCH /configs {"mode": mode}
    App->>Api: reloadConfigs(force: false, path: configPath)
    Api->>Core: PUT /configs?force=false {"path": ..., "payload": ""}

    Note over App,Core: 4. 实时日志与流量流式监听
    App->>Core: GET /logs?level=info (Chunked HTTP Stream)
    Core-->>App: 逐行 JSON {"type":"info","payload":"..."}
    App->>Core: GET /traffic (Chunked HTTP Stream in FlutterVpnService)
    Core-->>App: 逐行 JSON {"up":1234,"down":5678}
```

---

## 4. 关键数据结构与实现细节解析

### 1) HTTP REST 与流式传输并用的设计

`ClashHttpApi` 中同时预留了 `host = "http://127.0.0.1"` 与 `wshost = "ws://127.0.0.1"`（对应 Mihomo 原生同时暴露的 HTTP REST 与 WebSocket 端点），在当前实现中：
- **控制与查询类接口（RESTful HTTP）**：
  - `getConfigs()` → `GET /configs`
  - `setConfigsMode(mode)` / `patchConfigs(patch)` → `PATCH /configs`
  - `reloadConfigs(force, path)` → `PUT /configs?force=$force`
  - `getProxies()` → 依次请求 `GET /proxies` 与 `GET /providers/proxies`，并合并去重（过滤掉 `type == "dns"` 的虚拟节点），同时把 `GLOBAL.all` 中的核心组排在列表前列。
  - `getDelay(node, url, timeout)` → `GET /proxies/$encodeNode/delay?url=$encodeUrl&timeout=${timeout.inMilliseconds}`（注意传 `checkStatuscode: false` 以便解析 Mihomo 返回的 JSON `message` 错误详情）。
  - `getGroupDelay(group, url, timeout)` → `GET /group/$encodeGroup/delay` 批量测速，超时/不可用节点记为 `-1`。
  - `getConnections()` / `closeConnection(id)` / `closeAllConnections()` → `GET / DELETE /connections`。
  - `getRules()` / `getProvidersRules()` / `updateRuleProvider(name)` / `updateProxyProvider(name)`。
  - `dnsQuery(domain, queryType)` → `GET /dns/query?name=$domain&type=$queryType`。
  - `flushDnsCache()` → 顺序调用 `POST /cache/dns/flush` 与 `POST /cache/fakeip/flush`。
- **持续订阅类接口（HTTP Chunked Stream）**：
  - `ClashHttpApi.getLogsStream({level = "info"})` 使用 `dart:io` `HttpClient` 发起 `GET /logs?level=$level`，配合 `.transform(utf8.decoder).transform(const LineSplitter())` 以 `async*` 生成器持续 `yield ClashLog`，并在 `finally` 中调用 `client.close(force: true)` 确保页面退出时不泄漏长连接。
  - `FlutterVpnService._listenTraffic(port, secret)`（位于 `third_party/libclash_vpn_service/lib/vpn_service.dart`）同理监听 `GET /traffic`，并在 `onDone` / `onError` 后 1 秒自动重连。

### 2) 策略组选中链路追踪（`getNowChain` 与 `updateGroupDelay`）

在展示当前连接节点或托盘菜单时，用户选中的往往是一个嵌套策略组（例如 `GLOBAL` → `节点选择` → `自动选择` → `香港 01`）。`ClashProxies` 与 `ClashHttpApi` 做了两层递归保护：
- `ClashProxies.updateGroupDelay(node, [visited])`：沿着 `node.now` 向下查找实际落地节点，用 `Set<String> visited` 防止订阅中策略组互相引用导致死循环，将最终叶子节点的延迟回填到父组。
- `ClashHttpApi.getNowChain(proxies, node, mode, [visited])`：递归返回从叶子节点到顶层策略组的完整路径列表，供 UI 展示完整跳转链。
- `ClashHttpApi.findPrimaryRuleGroup(groups)`：在 Rule 模式下按优先级匹配主选择组（先排除 `GLOBAL`，再按常见名称 `proxies` / `proxy` / `节点选择` 等模糊匹配，最后兜底首个非 `DIRECT`/`REJECT` 的 `Selector` 组）。

### 3) `ClashLog.fromLogLine` 兼容两类日志源

当日志页面读取历史日志文件（`service_core.log`）而非实时 `/logs` 流时，[lib/app/clash/clash_http_api.dart](../../lib/app/clash/clash_http_api.dart) 提供了 `ClashLog.fromLogLine(String rawLine)`：
- 优先使用正则 `^time="([^"]+)"\s+level=(\w+)\s+msg=(.*)$` 解析 Mihomo 标准 logrus 格式，还原时间戳、日志级别并反转义引号。
- 若遇到非标准 stdout/stderr 输出（如启动崩溃堆栈），自动降级为关键词启发式识别（`fatal:` / `level=error` / `level=warning` / `level=debug`）。

---

## 5. 跨平台注意点与调试验证命令

### 跨平台注意点

1. **Secret 与本地安全**：`ClashSettingManager._initFixed()` 会在密钥为空时基于设备唯一标识（`Did.getDid().substring(8, 24)`）生成 16 位 `Secret`，同时 `ExternalController` 仅绑定回环地址 `127.0.0.1:9090`（`ExternalControllerCors = null`），防止局域网其他设备未授权操控本地核心。
2. **端口绑定权限**：在非 TUN 模式下的 Android / Linux 非 root 环境中，不能监听特权端口 `53`，因此配置装配阶段会自动将 `:53` 替换改写为 `:1053`（详见下篇 `FlutterVpnService._resolveConfigFile()`）。
3. **Wintun DLL 校验**：Windows 开启 TUN 模式依赖 `wintun.dll` 位于核心工作目录或可执行文件同级目录，开发和打包时务必确保运行过 `download_all_cores.dart`。

### 调试与验证命令

```bash
# 1. 下载并核对各平台 Mihomo 核心与 Wintun 二进制
dart run tool/download_all_cores.dart
ls -lh bind/windows/core/ bind/linux/core/ bind/macos/core/ 2>/dev/null || true

# 2. 手动验证核心二进制能否正常输出版本（以 Linux 为例）
./bind/linux/core/wmimoService -v

# 3. 核心运行期间，使用 curl 直接调试本地 Controller API（替换 <secret> 为实际密钥）
curl -s -H "Authorization: Bearer <secret>" http://127.0.0.1:9090/version
curl -s -H "Authorization: Bearer <secret>" http://127.0.0.1:9090/configs
curl -s -H "Authorization: Bearer <secret>" http://127.0.0.1:9090/proxies | head -c 500
```

<!-- tutorial-nav -->

---

← 上一篇：[01 · 工程骨架初始化](01-project-bootstrap.md) · [教程目录](README.md) · 下一篇：[03 · 打通 VPN / TUN 与系统代理](03-vpn-tun-tunnel.md) →
