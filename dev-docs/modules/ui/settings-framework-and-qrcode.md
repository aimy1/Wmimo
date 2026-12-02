# 通用声明式设置页框架、二维码识别与 InAppWebView 封装深度实现指南

> 本文档深入解析 Wmimo 的三大通用基础设施界面模块：基于 `GroupScreen` 的声明式分组设置框架（含 `GroupHelper` 业务装配层）、`QrcodeScreen` 与 `AddProfileByScanQrcodeScanScreen` 构成的二维码展示/多源识别流水线，以及 `InAppWebViewScreen` / `WebviewHelper` 的跨平台内嵌浏览器封装。

---

## 1. 模块定位与边界

- **声明式设置页框架（`GroupScreen`）**：
  - 将全应用数十个设置与配置子页面（应用设置、内核设置、TUN、Hosts、NTP、TLS、Sniffer、备份与同步、帮助、运营商公告等）抽象为「数据模型 `GroupItem` / `GroupItemOptions` → 布局工厂 `GroupItemCreator` → 行组件 `GroupItem*` → 容器页 `GroupScreen`」的四层声明式架构。
  - 由 `GroupHelper` 作为统一业务装配入口，向 `GroupScreen` 注入 `getOptions` 闭包并在页面退出后统一触发配置落盘。
- **二维码展示与多源识别（`QrcodeScreen` / `AddProfileByScanQrcodeScanScreen`）**：
  - `QrcodeScreen` 负责将订阅 URL 或任意文本编码为高纠错等级（`ErrorCorrectionLevel.h`）的二维码图片并展示，提供复制、浏览器打开（可自定义 `callback`）及系统分享能力。
  - `AddProfileByScanQrcodeScanScreen` 统一承担移动端摄像头实时扫码、相册/文件选图扫码、PC 端区域截屏扫码与剪贴板（图片优先、文本兜底）识别，底层依托 `QrcodeUtils.decodeQrFromImage` 的多阶段容错解码器，最终通过 `QrcodeScanResult` 回传给调用方。
- **内嵌 WebView 与外链跳转封装（`InAppWebViewScreen` / `WebviewHelper`）**：
  - `InAppWebViewScreen` 基于 `flutter_inappwebview` 提供带 User-Agent 定制、Cookie/LocalStorage 预设、`UserScript` 注入、JS 桥接（`javaScriptHandlers`）、Android WebView 代理覆写、Windows WebView2 环境引用计数管理的完整内嵌浏览器页。
  - `WebviewHelper.loadUrl` 为历史统一跳转入口；**需特别注意当前源码中 `WebviewHelper.loadUrl` 实际直接调用 `UrlLauncherUtils.loadUrl(url)`**，而真正完整初始化并打开 `InAppWebViewScreen` 的调用方为机场/运营商登录流程（`login_step_provider_screen.dart`）。

---

## 2. 核心源码文件映射表

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 设置页统一容器与回调包装 | [group_screen.dart](../../../lib/screens/group_screen.dart) | `GroupScreen`, `GroupScreenState` |
| 分组模型与 Card 容器构建 | [group_item_creator.dart](../../../lib/screens/group_item_creator.dart) | `GroupItem`, `GroupItemCreator` |
| 6 类设置项配置数据结构 | [group_item_options.dart](../../../lib/screens/group_item_options.dart) | `GroupItemOptions`, `GroupItem*Options`, `SetStateCallback` |
| 6 类设置项实际 UI 组件 | [group_item_widgets.dart](../../../lib/screens/group_item_widgets.dart) | `GroupItemText`, `GroupItemTextField`, `GroupItemSwitch`, `GroupItemPush`, `GroupItemTimerIntervalPicker`, `GroupItemStringPicker` |
| 应用/内核/帮助/同步设置装配 | [group_helper.dart](../../../lib/screens/group_helper.dart) | `GroupHelper` |
| 二维码生成展示与分享页 | [qrcode_screen.dart](../../../lib/screens/qrcode_screen.dart) | `QrcodeScreen`, `_QrcodeScreenState` |
| 多平台扫码/截屏/剪贴板页 | [add_profile_by_scan_qrcode_screen.dart](../../../lib/screens/add_profile_by_scan_qrcode_screen.dart) | `QrcodeScanResult`, `AddProfileByScanQrcodeScanScreen`, `_QrCornerBracketPainter` |
| 二维码编解码与多轮容错识别 | [qrcode_utils.dart](../../../lib/app/utils/qrcode_utils.dart) | `QrcodeUtils` |
| 跨平台内嵌浏览器容器 | [inapp_webview_screen.dart](../../../lib/screens/inapp_webview_screen.dart) | `InAppWebViewScreen`, `_InAppWebViewScreenState` |
| URL 跳转辅助入口 | [webview_helper.dart](../../../lib/screens/webview_helper.dart) | `WebviewHelper` |
| 运营商 WebView 登录调用示例 | [login_step_provider_screen.dart](../../../lib/screens/login_step_provider_screen.dart) | `LoginStepProviderScreen`（调用 `InAppWebViewScreen`） |

---

## 3. 通用声明式设置页框架（`GroupScreen` 体系）

### 3.1 架构与状态刷新流转

`GroupScreen` 继承自 `LasyRenderingStatefulWidget`（内部状态 `GroupScreenState` 继承 `LasyRenderingState<GroupScreen>` 并混入 `AfterLayoutMixin`），利用 `FutureBuilder` 在每次 `build` 时异步拉取最新的设置分组列表，使所有配置变更都能驱动界面声明式重建。

```mermaid
flowchart TD
    Caller["调用方 (如 GroupHelper.showAppSettings)"] -->|"Navigator.push(MaterialPageRoute)"| GS["GroupScreen(title, getOptions, onDone, ...)"]
    GS -->|"build -> FutureBuilder"| Catch["getGroupOptionsWithTryCatch()"]
    Catch -->|"try"| Fetch["getGroupOptions()"]
    Catch -->|"catch (err, stacktrace)"| ErrDlg["DialogUtils.showAlertDialog(showCopy/showFAQ/withVersion)"]
    Fetch -->|"调用回调"| UserGet["widget.getOptions(context, setStateCallback)"]
    UserGet -->|"返回 List&lt;GroupItem&gt;"| Wrap["自动包装 5 类选项的异步回调 -> 执行后调用 setState(() {})"]
    Wrap -->|"传递给工厂"| Creator["GroupItemCreator.createGroups(context, data)"]
    Creator -->|"遍历非空 GroupItem"| Card["Card -> ListView.separated(Divider height: 1)"]
    Card -->|"按非空 Options 分发"| Widgets["GroupItemText / TextField / Switch / Push / TimerIntervalPicker / StringPicker"]
    Widgets -->|"用户交互触发包装后回调"| Refresh["原回调逻辑 -> mounted 检查 -> setState(() {}) 重建"]
```

### 3.2 `GroupScreen` 容器能力与关键行为

1. **路由与顶部栏（`WmimoAppBar`）**：
   - `GroupScreen.routSettings(String viewTag)` 生成 `RouteSettings(name: "GroupScreen:$viewTag")`，便于路由观察器与页面标识区分。
   - `hasReturn = false` 时隐藏默认返回按钮（`leading: const SizedBox.shrink()` 且 `leadingWidth: 16`）。
   - 右上角操作区优先级：
     - 若传入 `onDone`：渲染 `IconButton`（默认图标 `Icons.done_outlined`，可通过 `onDoneIcon` / `onDoneTooltip` 定制）。点击触发 `HapticFeedback.lightImpact()`，若 `await widget.onDone!(context)` 返回 `true` 且 `context.mounted`，执行 `Navigator.pop(context, true)`；否则仅在 `mounted` 时刷新界面。例如 `GroupHelper.showClashSettings` 将 `onDone` 定制为预览最终生成的内核覆写配置（图标 `Icons.file_present`），且回调刻意返回 `false` 以保留在设置页。
     - 否则若 `tipsIfNoOnDone` 非空：渲染带 `Tooltip` 的 `Icons.info_outlined` 按钮，点击弹出 `DialogUtils.showAlertDialog`。
2. **首帧回调（`AfterLayoutMixin`）**：
   - `afterFirstLayout` 中直接调用 `widget.onFirstLayout?.call(context)`，用于页面首次布局完成后的延迟弹窗或引导检查。
3. **自动 `setState` 回调劫持（`getGroupOptions()`）**：
   - 遍历所有 `GroupItem` 下的 `GroupItemOptions`，对以下 **5 类** 回调进行二次包装（执行原异步回调后，若 `mounted` 则自动调用 `setState(() {})`）：
     1. `option.textOptions?.onPush`
     2. `option.switchOptions?.onSwitch`
     3. `option.pushOptions?.onPush`
     4. `option.timerIntervalPickerOptions?.onPicker`
     5. `option.stringPickerOptions?.onPicker`
   - **例外**：`textFormFieldOptions` 的 `onChanged` / `onSubmitted` **不会被自动包装**（避免输入法组合/光标重绘干扰），因此若需要联动更新其他行，需在外部手动调用传入的 `setstate?.call()`。
   - **分支互斥**：`getGroupOptions()` 中使用了 `if ... else if ...` 链（与 `GroupItemCreator.createGroup()` 一致），一个 `GroupItemOptions` 实例只应设置其中一种子配置。

### 3.3 `GroupItemCreator` 与 6 类选项模型

`GroupItemCreator.createGroups(context, groups)` 会自动跳过 `group.options.isEmpty` 的分组。每个非空分组在有 `group.name` 时先渲染主色分组标题，再渲染圆角 `Card` 内的 `ListView.separated(shrinkWrap: true, physics: NeverScrollableScrollPhysics())`，行高由 `group.itemHeight` 控制（默认 `ThemeConfig.kGroupItemHeight = 48.0`），行间以 `Divider(height: 1, thickness: 0.8)` 分隔。

6 类 `GroupItemOptions` 对应的 UI 组件与核心字段如下（定义于 [group_item_options.dart](../../../lib/screens/group_item_options.dart) 与 [group_item_widgets.dart](../../../lib/screens/group_item_widgets.dart)）：

| Options 类型 | 渲染组件 | 左侧辅助元素 | 占比分配 (`textWidthPercent`) | 交互特性 |
| :--- | :--- | :--- | :--- | :--- |
| `GroupItemTextOptions` | `GroupItemText` | `child`、`tips` 感叹号弹窗 | 默认 `0.5`（名:值 = 5:5） | 支持 `onPush` 单击与 `onLongPress` 长按（无右侧箭头） |
| `GroupItemTextFieldOptions` | `GroupItemTextField` | `tips` 感叹号弹窗 | 默认 `0.5` | 右对齐 `TextFieldEx`（支持 TV 遥控器弹窗编辑），支持 `obscureText`、`readOnly`、`inputFormatters`、`errorText`、`controller` |
| `GroupItemSwitchOptions` | `GroupItemSwitch` | `tips`、`reddot` 红点 | 标题 `Expanded` + 右侧开关 | `Transform.scale(scale: 0.9)` 包裹 `Switch.adaptive`；`onSwitch == null` 时自动呈禁用态 |
| `GroupItemPushOptions` | `GroupItemPush` | `tips`、`reddot`（可定制 `reddotColor`）、`icon` | 默认 `0.3`（名:值 = 7:3） | 右侧固定 `Icons.keyboard_arrow_right`，支持 `onPush` / `onLongPress` |
| `GroupItemTimerIntervalPickerOptions` | `GroupItemTimerIntervalPicker` | `tips`、`reddot` | 固定 `flex: 8` vs `flex: 2` | 点击弹出 `DialogUtils.showTimeIntervalPickerDialog`，`duration == null` 显示「禁用」，否则按 d/h/m/s 最大单位格式化 |
| `GroupItemStringPickerOptions` | `GroupItemStringPicker` | `tips`、`reddot` | 默认 `0.5` | 支持纯字符串列表 `strings` 或键值对 `tupleStrings`（`List<Tuple2<String?, String>>`）+ `descriptions` 副标题；点击弹出底部 `showSheet`（高度 400） |

> [!NOTE]
> 在 `GroupItemText`、`GroupItemPush`、`GroupItemTextField`、`GroupItemStringPicker` 中，`Expanded` 的 `flex` 通过 `((1 - textWidthPercent) * 10).toInt()` 与 `(textWidthPercent * 10).toInt()` 计算，因此 `textWidthPercent` 通常取 `0.3`、`0.5`、`0.6`、`0.65`、`1.0` 等一位小数，避免取 `0.05` 这类会被 `toInt()` 截断为 `0` 的值。

### 3.4 `GroupHelper` 业务装配模式

`GroupHelper`（[group_helper.dart](../../../lib/screens/group_helper.dart)）集中定义了设置与工具菜单的静态入口方法，典型模式包括：

1. **退出后统一落盘**：`showAppSettings`、`showBackupAndSync`、`showHelp` 在 `await Navigator.push(...)` 返回后调用 `SettingManager.save()`；`showClashSettings` 在返回后依次调用 `ClashSettingManager.save()`、`ProfilePatchManager.save()`、`ProfileManager.save()`。
2. **级联启用/禁用门控**：如 `showClashSettingsTUN`、`showClashSettingsLanAccess`、`showClashSettingsNTP`、`showClashSettingsTLS`、`showClashSettingsSniffer`，通过判断父级开关（如 `tun.OverWrite != true || tun.Enable != true`）直接将子项的 `onSwitch`/`onPush`/`onPicker` 设为 `null` 或 `readOnly: true`，配合 `GroupScreen` 每次交互后的自动 `setState`，无需手写额外状态变量即可实现实时禁用态切换。
3. **动态平台与环境裁剪**：`showAppSettings` 内根据 `PlatformUtils.isPC()`、`Platform.isAndroid`、`Platform.isMacOS`、`Platform.isWindows`、`DeviceUtils.disableOrientation()`、`AutoUpdateManager.isSupport()` 动态组装 `appearanceOptions`、`launchConnectOptions`、`networkSubOptions`、`desktopOptions`、`mobileOptions`、`updateOptions` 与 `options0`（重置）。
4. **通用底栏菜单与公告系统**：`showVpnProvider` 使用 `showSheet` 弹出运营商快捷面板（主页、客服、频道、未读公告红点），点击公告列表项进入 `onTapNotice` 构造的 `GroupScreen`，标记 `item.readed = true` 后触发 `setstate?.call()` 立即消除红点，并按 `item.url` 是否为空分流至 `WebviewHelper.loadUrl` 或 `RichtextViewScreen`。

---

## 4. 二维码生成展示与多源识别流水线

### 4.1 二维码展示与分享（`QrcodeScreen`）

`QrcodeScreen`（[qrcode_screen.dart](../../../lib/screens/qrcode_screen.dart)）接收 `title`、`content` 与可选 `callback`：

1. **编码生成**：`initState` 调用 `QrcodeUtils.toImage(_content).data` 生成 `Image?`（使用 `zxing2` `Encoder.encode` + UTF-8 ECI + `gs1Format: true` + `ErrorCorrectionLevel.h`，4x 像素放大，显式填充白色不透明背景）。若内容过长导致编码失败（`_image == null`），容器内降级显示 `tcontext.meta.qrcodeTooLong`。
2. **内容识别与操作**：
   - 若 `_content` 以 `http://` 或 `https://` 开头并能通过 `Uri.tryParse`，渲染「打开链接」按钮：存在 `widget.callback` 时优先执行外部回调，否则回退 `UrlLauncherUtils.loadUrl(_content)`。
   - 「复制链接」按钮将 `_content` 写入系统剪贴板并弹出 `SnackBar`。
   - 「分享图片」按钮仅在 `_image != null` 且（非 Windows 平台，或满足 `VersionHelper.instance.isWindows10RS5OrGreater`）时显示：先删除并重新写入缓存路径 `<cacheDir>/qrcode_share.png`（`QrcodeUtils.saveAsImage`），再通过 `SharePlus.instance.share` 拉起系统分享面板（附带 `sharePositionOrigin` 适配 iPad Popover）。

### 4.2 多源扫码与识别页面（`AddProfileByScanQrcodeScanScreen`）

`AddProfileByScanQrcodeScanScreen`（[add_profile_by_scan_qrcode_screen.dart](../../../lib/screens/add_profile_by_scan_qrcode_screen.dart)）通过 `Navigator.pop(context, QrcodeScanResult)` 向调用方返回识别结果（`result.qrcode`）。页面根据运行平台（`PlatformUtils.isMobile()`）与模式开关 `_scanFromFile` 自适应切换三种视图：

```mermaid
flowchart TD
    Entry["AddProfileByScanQrcodeScanScreen.build()"] --> Check{"isMobile && !_scanFromFile ?"}
    Check -->|"是 (移动端默认)"| Cam["移动端相机取景器 (_buildMobileCameraView)"]
    Check -->|"否"| Mode{"isMobile ?"}
    Mode -->|"是 (_scanFromFile = true)"| MobileImp["移动端图片/剪贴板导入视图 (_buildMobileImportView)"]
    Mode -->|"否 (PC 桌面端)"| Desktop["桌面端三合一扫描视图 (_buildDesktopView)"]

    Cam -->|"scannedDataStream (BarcodeFormat.qrcode)"| Pause["pauseCamera -> HapticFeedback -> _onConfirm()"]
    Cam -->|"点击相册图标"| SwitchFile["_scanFromFile = true"]
    Cam -->|"点击剪贴板按钮"| Clip["onPressFromClipboard()"]

    Desktop --> Shot["区域截屏 (onPressScreenshot -> ScreenCapturer)"]
    Desktop --> FilePC["文件选择 (onPressScanFromImagePC -> FilePicker)"]
    Desktop --> Clip
    MobileImp --> FileMob["图片选择 (onPressScanFromImageMobile)"]
    MobileImp --> Clip

    Shot -->|"Uint8List"| DecodeBytes["QrcodeUtils.scanFromImageData()"]
    FilePC -->|"filePath"| DecodeFile["QrcodeUtils.scanFromFile()"]
    FileMob -->|"Android 转调 FilePicker / iOS 用 ImagePicker"| DecodeFile
    Clip -->|"PC 优先读剪贴板图片"| DecodeBytes
    Clip -->|"无图片或图片无码则读剪贴板纯文本"| TextRes["_qrContent = text"]

    DecodeBytes --> ResultUI["更新 _qrContent / _scanFailed -> _buildResultCard / _buildFailureCard"]
    DecodeFile --> ResultUI
    TextRes --> ResultUI
    ResultUI -->|"点击确认导入或顶部完成"| Confirm["_onConfirm() -> Navigator.pop(context, _result)"]
```

各输入源的关键平台适配细节：
- **移动端实时相机**：使用 `qr_code_scanner_plus` 的 `QRView`，在 `reassemble()` 中适配热重载生命周期（Android `pauseCamera` / iOS `resumeCamera`）；通过 `onPermissionSet` 捕获未授权状态并防重弹出 `SnackBar`（`_showSnackBarShowed`）；监听 `scannedDataStream` 时严格过滤 `scanData.format != BarcodeFormat.qrcode`，识别成功立即 `pauseCamera()`、`HapticFeedback.mediumImpact()` 并直接 `_onConfirm()` 返回。
- **移动端图片导入**：`onPressScanFromImageMobile` 中 **Android 平台直接转调 `onPressScanFromImagePC()`**，使用 `FilePicker.pickFiles(type: FileType.any)` 以避免 Android 相册权限/格式限制；iOS 则使用 `ImagePicker().pickImage(source: ImageSource.gallery)`。
- **PC 区域截屏（`onPressScreenshot`）**：
  - macOS 上先检查 `ScreenCapturer.instance.isAccessAllowed()`，未授权时弹窗提示并调用 `requestAccess(onlyOpenPrefPane: true)` 引导至系统偏好设置。
  - 截屏调用 `ScreenCapturer.instance.capture(mode: CaptureMode.region, imagePath: tempCapturePath, copyToClipboard: true)`，并在读取字节流时设计了三级兜底：`capturedData?.imageBytes` → 读取临时文件 `tempCapturePath` → `readImageFromClipboard()`，最后清理临时文件。
- **剪贴板读取（`onPressFromClipboard`）**：PC 端先尝试 `ScreenCapturer.instance.readImageFromClipboard()` 并作为图片解码；若无图片或图片内未识别出二维码，再继续回退读取 `Clipboard.getData(Clipboard.kTextPlain)` 作为文本内容导入。

### 4.3 `QrcodeUtils.decodeQrFromImage` 多轮容错解码策略

针对截屏中常见的无白边紧贴裁剪（如 PixPin）、透明背景 PNG、暗色模式反色码、Retina 高分屏大图、窗口局部小码等场景，[qrcode_utils.dart](../../../lib/app/utils/qrcode_utils.dart) 实现了 4 阶段渐进解码：

1. **像素预处理（`_buildLuminanceSource`）**：将图像转为 RGBA 4 通道，所有 `alpha < 255` 的透明像素均按 `((c * a) + (255 * (255 - a))) ~/ 255` **合成到纯白背景上**，防止透明背景二维码在二值化后变成全黑块。
2. **多解码器组合（`_tryDecodeSingleImage`）**：对每张候选图同时构造原图与反色图（`source.invert()`），依次搭配 `HybridBinarizer` 与 `GlobalHistogramBinarizer`，分别尝试常规 `hints`（`tryHarder` + `UTF-8`）与 `pureHints`（额外启用 `pureBarcode`）。
3. **四级图源增强（`decodeQrFromImage`）**：
   - Pass 1：直接解码原图。
   - Pass 2：`_addWhiteQuietZone(original, borderRatio: 0.12)` 为图像四周添加至少 `16px` 或短边 `12%` 宽度的白色静区（Quiet Zone）。
   - Pass 3：尺度自适应——最大边 `> 900px` 时以 `Interpolation.average` 缩放到 `800px` 与 `500px` 重试（含补白边）；最大边 `< 240px` 时补白边后以 `Interpolation.nearest` 放大 2 倍重试。
   - Pass 4：当宽高均 `>= 200px` 时，裁剪「中心 70%」、「顶部 65%」、「底部 65%」三个子区域分别解码（含补白边），提升整窗截屏中局部二维码的检出率。

---

## 5. `InAppWebViewScreen` 与 `WebviewHelper` 封装深度解析

### 5.1 静态环境管理与跨平台生命周期

`InAppWebViewScreen`（[inapp_webview_screen.dart](../../../lib/screens/inapp_webview_screen.dart)）包含一套全局静态初始化与资源管理机制：

1. **平台支持检查（`getSupported()`）**：
   - Android：通过 `FlutterVpnService.getSystemVersion()` 读取系统 API Level，小于 `26`（Android 8.0）时返回不支持。
   - Linux：明确返回 `Tuple2(false, "Linux is not supported")`。
   - Windows / iOS / macOS：默认支持，其中 Windows 还需在 `_init()` 中校验 `WebViewEnvironment.getAvailableVersion() != null` 以确认 Edge WebView2 Runtime 已安装；未安装时 UI 展示错误提示与指向微软官方 WebView2 下载页的按钮（根据 `languageTag` 自动区分 `zh-cn` 与 `en-us`）。
2. **User-Agent 构造（`_init()`）**：
   - Android / iOS / macOS：通过 `InAppWebViewController.getDefaultUserAgent()` 获取原生 UA（Android 移除 `"; wv)"` 标识以免被部分网页屏蔽，Apple 平台追加 `" Safari/605.1.15"`），再拼接 `" Wmimo/${AppUtils.getBuildinVersion()}"` 生成 `_defaultUserAgentWithWmimo`。
   - 桌面端：构造 Edge `131.0.0.0` UA 模板后追加 Wmimo 版本号。
   - 实例通过 `appendWmimoToUseragent` 与 `appendMoreWmimoToUseragent` 控制是否附带自定义后缀。
3. **Windows WebView2 环境引用计数**：
   - `makeSureEnvironmentCreated()` 在 Windows 上懒创建单例 `_webViewEnvironment`（缓存目录来自 `PathUtils.webviewCacheDir()`，调试模式下附加 `--enable-features=msEdgeDevToolsWdpRemoteDebugging`）。
   - `_InAppWebViewScreenState` 在 `initState` 调用 `InAppWebViewScreen.addRef()`，在 `dispose` 调用 `InAppWebViewScreen.delRef()`；当 `_webViewEnvironmentRef` 归零时释放 `_webViewEnvironment?.dispose()`。
4. **Android 代理覆写与调试开关**：
   - `setProxy(ip, port)` 与 `clearProxy()` 仅在 Android 平台调用 `ProxyController.instance()` 的 `setProxyOverride` / `clearProxyOverride`。
   - `setWebViewEnvironmentDebug(enable)` 更新 `_enableWebViewEnvironmentDebug`，并在 Android 上调用 `InAppWebViewController.setWebContentsDebuggingEnabled`。

### 5.2 脚本注入、JS 桥接与导航拦截流程

```mermaid
sequenceDiagram
    participant Caller as 调用方 (如 LoginStepProviderScreen)
    participant Static as InAppWebViewScreen 静态环境
    participant State as _InAppWebViewScreenState
    participant Web as InAppWebView 内核

    Caller->>Static: await makeSureEnvironmentCreated()
    Caller->>Static: await setWebViewEnvironmentDebug(debug)
    Caller->>State: Navigator.push(InAppWebViewScreen)
    State->>State: initState: 组装 _scripts (UserScript 列表) & addRef()
    State->>Web: FutureBuilder -> 挂载 InAppWebView
    Web->>State: onWebViewCreated(controller)
    State->>Web: _clearAllCookies() (若 clearAllCookies=true)
    State->>Web: setJavaScriptHandler() (注册 close / version / 自定义 handlers)
    Note over Web: AT_DOCUMENT_START 注入 window[jsObjectName]、injectJs、cookies、localStorage
    Web->>State: shouldOverrideUrlLoading(navigationAction)
    alt 非 http/https/file/chrome/data/javascript/about 协议
        State->>Web: canLaunchUrl -> launchUrl -> 返回 CANCEL
    else 同域请求且设置了 onLoadStop
        State->>State: 暂存 _headers = req.headers ?? {}
    end
    Web->>State: onLoadStop(controller, url)
    alt refreshWhenLoaded && !_refreshedWhenLoaded
        State->>Web: reload() 一次
    end
    alt url.host == oriUrl.host && widget.onLoadStop != null
        State->>Web: CookieManager.getCookies(url)
        State->>Caller: widget.onLoadStop(_url, _headers, cookies)
        opt 回调返回 true
            State->>Caller: Navigator.pop(context)
        end
    end
```

关键实现细节：
- **JS 桥接机制**：当 `widget.setJSWindowObject` 为 `true` 时，在 `DOMContentLoaded` 阶段将 `window.flutter_inappwebview` 别名为 `window.${widget.jsObjectName}`（默认 `"wmimo"`），并自动注册 `close`（关闭当前页面）与 `version`（返回 `AppUtils.getBuildinVersion()`）两个内置 Handler，以及遍历挂载 `widget.javaScriptHandlers`（向外部回调传入 `(context, _url, widget.javaScriptHandlerArgument, arguments)`）。页面销毁时在 `dispose()` 内调用 `resetJavaScriptHandler()` 逐一移除。
- **权限请求策略（`onPermissionRequest`）**：明确拒绝敏感硬件与定位权限（`CAMERA`、`CAMERA_AND_MICROPHONE`、`GEOLOCATION`、`MICROPHONE` 返回 `PermissionResponseAction.DENY`），其余资源请求默认放行（`GRANT`）。
- **外部脚本与环境预设**：`injectJs` 通过动态向 `document.head` 追加 `<script>` 标签并按 `src` 去重；`cookies` 与 `localStorage` 均封装为 `UserScriptInjectionTime.AT_DOCUMENT_START` 的 `UserScript` 执行。

### 5.3 `WebviewHelper` 的当前状态与调用真相

[webview_helper.dart](../../../lib/screens/webview_helper.dart) 中 `WebviewHelper.loadUrl` 的函数签名预留了丰富的内嵌浏览器控制参数：

```dart
static Future<bool> loadUrl(
  BuildContext context,
  String url,
  String viewTag, {
  String? title,
  bool useInappWebViewForPC = false,
  bool inappWebViewOpenExternal = false,
  bool refreshWhenLoaded = false,
  Map<String, String>? headers,
  Map<String, String>? cookies,
  Map<String, String>? localStorage,
}) async {
  ReturnResultError? error = await UrlLauncherUtils.loadUrl(url);
  return error != null;
}
```

> [!WARNING]
> 在当前代码版本中，`WebviewHelper.loadUrl` **并未路由到 `InAppWebViewScreen`**，所有额外参数（如 `useInappWebViewForPC`、`headers`、`cookies`、`localStorage`）均未被消费，而是统一交由 `UrlLauncherUtils.loadUrl(url)` 唤起系统浏览器；且其布尔返回值语义为 **`error != null`（即出错时返回 `true`，成功时返回 `false`）**。目前全库仅 [login_step_provider_screen.dart](../../../lib/screens/login_step_provider_screen.dart) 直接调用 `InAppWebViewScreen`。

---

## 6. 常见坑点与开发注意事项

1. **`GroupScreen` 内部自动刷新与输入法焦点问题**：
   - `GroupItemTextField`（[group_item_widgets.dart](../../../lib/screens/group_item_widgets.dart)）在未传入外部 `controller` 时，每次 `build` 都会新建 `TextEditingController()` 并执行 `controller.value = controller.value.copyWith(text: options.text)`。若输入过程中意外触发了父级 `GroupScreen` 的 `setState`（例如同页其他控件刷新，或手动调用了 `setstate?.call()`），会导致光标位置重置或输入状态丢失。建议需要复杂联动校验的输入框显式持有并传入 `TextEditingController` 与 `FocusNode`。
2. **`GroupScreen` 回调包装范围限制**：
   - `getGroupOptions()` 仅对 `textOptions.onPush`、`switchOptions.onSwitch`、`pushOptions.onPush`、`timerIntervalPickerOptions.onPicker`、`stringPickerOptions.onPicker` 自动附加 `setState(() {})`，不会包装 `onLongPress` 或 `textFormFieldOptions.onChanged`。例如 `GroupHelper.showClashSettings` 中 `secret` 的 `onLongPress` 必须显式调用 `setstate?.call()` 才能在界面上刷新新生成的密钥。
3. **`InAppWebViewScreen` 构造前必须先初始化环境**：
   - `InAppWebViewScreen.build()` 通过 `InAppWebViewScreen.isInited()` 判断是否允许渲染 `InAppWebView`；而 `_inited` 仅在私有 `_init()` 内被置为 `true`，外部必须先调用 `await InAppWebViewScreen.makeSureEnvironmentCreated()`（或 `setProxy` / `setWebViewEnvironmentDebug`）完成初始化。
   - 此外，`InAppWebViewScreen` 构造函数中 `if (_inited != null && _notSupportSubmited)` 会打印 `"webview is not initialized:$title"`，在 Windows/Android 初始化成功（`_inited == true`）时也可能因判断条件写成 `!= null` 而触发一次日志输出，属于源码既有逻辑，排查日志时需注意甄别。
4. **Android WebView `ProxyController` 为应用级全局状态**：
   - `InAppWebViewScreen.setProxy` 设置的代理作用于整个 Android WebView 内核实例而非单个页面实例，若临时开启代理，需确保在对应流程结束后调用 `clearProxy()` 清理。
5. **macOS 截屏权限与 Windows 分享版本门控**：
   - 在 macOS 上调用 `AddProfileByScanQrcodeScanScreen.onPressScreenshot` 前若未获得屏幕录制权限，会主动中断截屏并打开系统隐私设置面板；需提醒用户授权后重新点击截屏。
   - 在 Windows 上，低于 Windows 10 RS5（1809）的系统会在 `QrcodeScreen` 中隐藏「分享图片」按钮，以避免系统 Share Contract API 兼容性异常。
6. **在 `UserScript` 中拼接外部字符串的转义风险**：
   - `InAppWebViewScreen.initState` 将 `widget.cookies` 与 `widget.localStorage` 直接通过字符串插值拼接到 `'''document.cookie = "$value"'''` 与 `'''localStorage.setItem("${entry.key}", "${entry.value}");'''` 中，调用方传入的键/值若包含双引号或换行符将破坏 JS 语法，传入前应确保已做编码或转义。
