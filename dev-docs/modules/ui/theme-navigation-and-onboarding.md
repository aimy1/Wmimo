# 主题系统、主导航架构与引导流程（Theme, Navigation, Onboarding, TV & Hotkeys）

> 本文档解析 Wmimo 的设计令牌与主题切换体系、`HomeScreen` 响应式主导航壳、首次启动双步引导（语言选择 + 用户协议）、Android TV 遥控器适配，以及桌面端全局快捷键实现。

---

## 1. 模块定位与边界

- **主题系统**：以 `ThemeDefine` 为中心集中管理品牌色、暗色表面层级、4 级圆角、动效时长/曲线令牌；由 `Themes`（`ChangeNotifier`）与 `ThemeDataLight` / `ThemeDataDark` 动态生成 Material 3 `ThemeData`，并在 Windows 上通过 `NativeThemeHelper` 同步原生标题栏/系统主题。
- **主导航架构**：`HomeScreen` 作为根页面容器，根据窗口宽度（`>= 640px`）自适应切换桌面端左侧边栏（`180px`）与移动端底部导航栏（`60px`），内部通过 `AnimatedIndexedStack(lazy: true)` 与 5 个独立的 `_TabNavigator` 维持各 Tab 路由栈与状态。
- **首次启动引导（Onboarding）**：`HomeScreen.afterFirstLayout` 触发 `showAgreement()`，若未完成语言选择或协议确认，全屏弹出 `WelcomeLanguageScreen`（双步向导：Step 1 语言网格 -> Step 2 隐私与用户协议）；设置页只读查看条款或隐私政策则复用 `UserAgreementScreen`。
- **TV 模式与全局快捷键**：
  - Android TV 模式由 `SettingManager.detectAndroidTvPlatform()` 通过 `MethodChannel('com.wmimo.app/native_helper')` 自动探测，并由 `TextFieldEx.popupEdit` 接管输入框焦点与 D-pad 弹窗输入。
  - 桌面端（Windows / macOS / Linux）全局快捷键由 `AppHotkeyManager` 封装 `hotkey_manager` 实现，支持窗口显隐、代理开关、系统代理开关、出站模式循环切换及 macOS `Cmd+W` 隐藏窗口。

---

## 2. 核心源码文件映射

| 模块职责 | 源码文件 | 核心类 / 符号 |
| :--- | :--- | :--- |
| 设计令牌与动效开关 | [theme_define.dart](../../../lib/screens/theme_define.dart) | `ThemeDefine` |
| 主题状态管理与平台同步 | [themes.dart](../../../lib/screens/themes.dart) | `Themes` |
| Windows 原生主题同步通道 | [native_theme_helper.dart](../../../lib/app/utils/native_theme_helper.dart) | `NativeThemeHelper` |
| 亮色 / 暗色 Material 3 主题 | [theme_data_light.dart](../../../lib/screens/theme_data_light.dart), [theme_data_dark.dart](../../../lib/screens/theme_data_dark.dart) | `ThemeDataLight`, `ThemeDataDark` |
| 列表与排版尺寸常量 | [theme_config.dart](../../../lib/screens/theme_config.dart) | `ThemeConfig` |
| 主框架与响应式导航壳 | [home_screen.dart](../../../lib/screens/home_screen.dart) | `HomeScreen`, `_HomeScreenState`, `_TabNavigator` |
| 懒加载渐变切换栈 | [animated_indexed_stack.dart](../../../lib/screens/widgets/animated_indexed_stack.dart) | `AnimatedIndexedStack` |
| 桌面无边框标题栏与拖拽区 | [desktop_window_caption_bar.dart](../../../lib/screens/widgets/desktop_window_caption_bar.dart) | `DesktopWindowCaptionBar`, `DesktopDragArea` |
| 窗口尺寸位置持久化 | [window_state_manager.dart](../../../lib/app/utils/window_state_manager.dart) | `WindowStateManager` |
| 首次启动语言 + 协议引导页 | [welcome_language_screen.dart](../../../lib/screens/welcome_language_screen.dart) | `WelcomeLanguageScreen` |
| 用户协议 / 隐私政策阅读页 | [user_agreement_screen.dart](../../../lib/screens/user_agreement_screen.dart) | `UserAgreementScreen` |
| TV 模式弹窗输入组件 | [text_field.dart](../../../lib/screens/widgets/text_field.dart) | `TextFieldEx` |
| 全局快捷键管理器与设置页 | [app_hotkey_manager.dart](../../../lib/app/utils/app_hotkey_manager.dart), [hotkey_settings_screen.dart](../../../lib/screens/hotkey_settings_screen.dart) | `AppHotkeyManager`, `HotkeySettingsScreen` |
| 应用入口与全局 Shortcut 注入 | [main.dart](../../../lib/main.dart) | `MyApp`, `MyAppState` |
| UI 与快捷键配置模型 | [setting_manager.dart](../../../lib/app/modules/setting_manager.dart) | `SettingConfigItemUI`, `SettingConfigItemHotkeys`, `SettingManager` |

---

## 3. 主题系统与设计令牌

### 3.1 设计令牌体系（`ThemeDefine`）

`ThemeDefine` 定义了跨页面共享的视觉与动效常量：

- **品牌与状态色**：`kColorBlue` (`0xFF00BCDF`)、`kColorBlueLight` (`0xFF38BDF8`)、`kColorBlueDark` (`0xFF0284C7`)；状态色 `kColorGreenBright` (`0xFF10B981`)、`kColorAmber` (`0xFFF59E0B`)、`kColorRed` (`0xFFEF4444`)。
- **表面层级色**：
  - 亮色：`kColorLightBg` (`0xFFF8FAFC`)、`kColorLightCard` (`0xFFFFFFFF`)。
  - 暗色（中性深灰阶）：`kColorDarkBg` (`0xFF121212`) → `kColorDarkInner` (`0xFF141416`) → `kColorDarkSidebar` (`0xFF161618`) → `kColorDarkCard` (`0xFF1C1C1E`) → `kColorDarkElevated` (`0xFF262629`)，边框色 `kColorDarkBorder` (`0xFF2C2C2E`)。
- **4 级圆角层级**：`kRadiusLarge = 16.0`、`kRadiusMedium = 12.0`、`kRadiusSmall = 8.0`、`kRadiusMicro = 4.0`。
- **全局动效门控**：静态开关 `ThemeDefine.enableAnimations` 与 `SettingConfigItemUI.enableAnimations` 联动；`durationMicro`（150ms）、`durationState`（200ms）、`durationView`（220ms）及 `duration(Duration d)` 在关闭动效时统一退化为 `Duration.zero`。此外，`MyApp.build()` 还会在 `!ui.enableAnimations` 或 `ui.disableFontScaler` 时通过 `MediaQuery.copyWith` 注入 `disableAnimations: true` 与 `TextScaler.noScaling`。

### 3.2 主题模式与原生同步

`Themes` 维护 `_theme` 字符串状态（`kThemeSystem = "system"`、`kThemeLight = "light"`、`kThemeDark = "dark"`）：
- 调用 `Themes.setTheme(theme, notify)` 时，会立即调用 `NativeThemeHelper.syncTheme(_theme)`（仅 Windows 平台通过 `MethodChannel('wmimo/native_theme')` 调用 `setAppTheme`）。
- `ThemeDataLight` 与 `ThemeDataDark` 均开启 `useMaterial3: true` 且统一指定 `platform: TargetPlatform.iOS`（以获得一致的右滑返回/弹性滚动体验），卡片采用 0 阴影 + 0.8px 细描边（`BorderRadius.circular(18)`）。
- 配置持久化方面，`SettingManager` 采用原子写（`.tmp` + `.bak` 备份回退）并在 Windows 上额外读写注册表 `Theme` 键值（见 `test/theme_test.dart` 验证）。

---

## 4. `HomeScreen` 主导航与响应式布局

### 4.1 布局分流与导航栈设计

```mermaid
flowchart TD
    Root["HomeScreen.build (width >= 640 ?)"]
    Root -->|"isDesktop = true (>= 640px)"| DesktopRow["Row: 左侧边栏 (180px) + 右侧工作区"]
    Root -->|"isDesktop = false (< 640px)"| MobileCol["Column: 顶部栏 + 内容区 + BottomNavBar (60px)"]

    DesktopRow --> Sidebar["Sidebar: Brand Header + 5 NavItems + SidebarTrafficCard + SidebarFooter"]
    DesktopRow --> RightPane["RightPane: DesktopWindowCaptionBar + AnimatedIndexedStack (lazy: true)"]
    MobileCol --> MobileStack["AnimatedIndexedStack (lazy: true)"]

    RightPane --> Tabs["5 个独立 _TabNavigator (Navigator + AppRouteObserver)"]
    MobileStack --> Tabs

    Tabs --> T0["Index 0: HomeScreenWidgetPart1 (概览)"]
    Tabs --> T1["Index 1: ProxyBoardScreen (代理)"]
    Tabs --> T2["Index 2: ProfilesBoardScreen (配置)"]
    Tabs --> T3["Index 3: ConnectionsScreen (连接)"]
    Tabs --> T4["Index 4: SettingsScreen (设置)"]
```

关键实现细节：
1. **独立子路由栈（`_TabNavigator`）**：每个 Tab 拥有专属 `GlobalKey<NavigatorState>` 并挂载 `AppRouteObserver.instance`。当用户再次点击已选中的 Tab 时，若当前子 `NavigatorState.canPop()` 为真，会调用 `popUntil((route) => route.isFirst)` 回到该 Tab 根页面；切换至 Index 2（配置页）时会顺带调用 `ProfileManager.load()` 刷新订阅列表。
2. **懒加载状态保持（`AnimatedIndexedStack`）**：`HomeScreen` 以 `lazy: true` 构造 `AnimatedIndexedStack`。未激活过的 Tab 占位为 `SizedBox.shrink()`，首次访问后记录在 `_activatedIndices` 中并常驻 `IndexedStack`，切换时执行 `180ms` 淡入 + 轻微纵向位移（`Offset(0.0, 0.014) -> Offset.zero`）。
3. **全局返回键拦截（`PopScope`）**：拦截物理/手势返回键，优先弹出一级子路由栈（`currentNavigator.pop()`）；若已在某 Tab 根页且 `_currentNavIndex != 0`，则回切到概览 Tab；若已在概览根页且为 Android/iOS，则调用 `MoveToBackgroundUtils.moveToBackground()` 退至后台。
4. **桌面窗口标题栏与状态管理**：
   - `DesktopWindowCaptionBar`（高 `30.0px`）在非 macOS 桌面平台自绘 Minimize / Maximize-Restore / Close 按钮（通过 `_CaptionIconPainter` 绘制矢量图标），macOS 左侧预留 `72px` 给原生红绿灯按钮。
   - `WindowStateManager` 负责恢复与防抖持久化窗口宽高、位置和最大化状态（默认 `800×560`，最小 `360×480`），启动前通过 `screenRetriever.getAllDisplays()` 校验上次窗口位置是否仍在有效显示器范围内（防止外接屏拔除后窗口飞出屏幕）。

---

## 5. 首次启动引导与用户协议流程

`HomeScreen.afterFirstLayout` 调度 `showAgreement()`，读取 `LocalStorage` 中的 `first_launch_language_selected` 与 `userAgreementAgreedKey`：

```mermaid
stateDiagram-v2
    [*] --> CheckStorage: "HomeScreen.afterFirstLayout -> showAgreement()"
    CheckStorage --> HomeReady: "languageSelected != null && agreement != null"
    CheckStorage --> Step1Language: "languageSelected == null (initialStep = 0)"
    CheckStorage --> Step2Agreement: "languageSelected != null && agreement == null (initialStep = 1)"

    Step1Language --> Step1Language: "_onSelectLocale(): 实时调用 LocaleSettings.setLocale"
    Step1Language --> Step2Agreement: "_onNextToAgreement(): 保存 languageTag & 写入 firstLaunchLanguageKey"
    Step2Agreement --> Step1Language: "_onBackToLanguage() / 返回键 (仅 initialStep == 0)"
    Step2Agreement --> ExitApp: "_onDisagreeAndExit(): exitApplication / exit(0)"
    Step2Agreement --> HomeReady: "_onAgreeAndContinue(): 写入 userAgreementAgreedIdKey -> Navigator.pop(true)"
```

### 5.1 `WelcomeLanguageScreen` 双模式自适应布局

- **断点**：`constraints.maxWidth >= 760.0`（`_kWideBreakpoint`）。
- **宽屏模式（`_buildWideShell`）**：最大 `920px` 双栏卡片，左侧 `flex: 9` 展示品牌 Logo、垂直两步指示器（`_buildVerticalStepper`）与上下文提示卡；右侧 `flex: 13` 展示交互舞台（2 列语言网格或条款阅读器）。
- **紧凑模式（`_buildCompactShell`）**：最大 `520px` 单栏卡片，顶部横向步进条与步骤徽章（`1 / 2`、`2 / 2`），底部固定操作栏。
- **10 种内建语言**：`zh-CN`、`zh-TW`、`en`、`ja`、`ko`、`ru`、`es`、`de`、`fa`、`ar`。点击任意卡片立即调用 `LocaleSettings.setLocale(item.locale)` 实现引导页实时翻译切换，并按当前所选语言加载对应的协议文本（`AssetsUtils.loadUserAgreement(_selectedLocale)`）。

### 5.2 `UserAgreementScreen` 复用场景

在设置页查看《用户协议》或《隐私政策》时打开 `UserAgreementScreen(isViewingOnly: true, isPrivacyPolicy: ...)`：
- **只读模式（`isViewingOnly: true`）**：允许返回（`PopScope(canPop: true)`），顶部展示返回按钮，底部提供 **复制全文**（`Clipboard.setData` + 2.2 秒绿色成功状态反馈）与 **关闭** 按钮。
- **同意模式（`isViewingOnly: false`）**：禁止物理返回（移动平台退至后台），顶部展示三枚隐私徽章（Zero Data、Local Execution、Zero Telemetry），底部为 **不同意并退出** 与 **同意并继续**。

---

## 6. Android TV 模式与遥控器适配

Wmimo 对 Android TV 与 D-pad 遥控器做了多层专门适配：

1. **自动探测与持久化覆盖（`SettingManager`）**：
   - `SettingManager.init()` 先调用 `detectAndroidTvPlatform()`，在 Android 上通过 `MethodChannel('com.wmimo.app/native_helper')` 查询 `'isAndroidTv'`，同时 `SettingConfigItemUI.maybeTv()` 还会回退检查 ABI（仅含单一 `armeabi` 或 `x86`）。
   - 若用户未显式配置过 `tv_mode`（`!hasExplicitTvMode`）且探测为 TV，则自动开启 `tvMode = true`，并同步 `TextFieldEx.setPopupEdit(tvMode)`。
2. **全局 `Select` 键映射（`lib/main.dart`）**：
   - `MaterialApp` 外层包裹 `Shortcuts`，将 `LogicalKeyboardKey.select` 绑定至 `ActivateIntent()`，使遥控器中心确认键能够激活标准按钮与列表项。
3. **防焦点卡死与弹窗输入（`TextFieldEx`）**：
   - 普通 `TextField` 在 TV 上获得焦点后会拦截方向键（导致无法移出输入框）且可能意外唤起输入法遮挡界面。
   - 当 `TextFieldEx.popupEdit == true` 时，`TextFieldEx` 将内层 `TextField` 设为 `readOnly: true`、`showCursor: false`、`ignorePointers: true`，改由外层 `_tvFocusNode` 接管键盘事件：
     - 按下 `isTvConfirmKey`（`select`、`enter`、`numpadEnter`、`gameButtonA`、`space`）或点击外层 `InkWell` 时，仅弹出一个 `AlertDialog` 进行文本编辑（支持 Cancel 恢复原值 `originalText` 与 OK 提交 `onSubmitted`）。
     - 按下方向键（`arrowUp/Down/Left/Right`）时，直接调用 `FocusScope.of(context).focusInDirection(direction)` 并返回 `KeyEventResult.handled`，彻底防止焦点陷在输入框内。
     - 获得焦点时外层 `AnimatedContainer` 绘制 `2.0px` 蓝色高对比度焦点边框与微弱阴影。

---

## 7. 桌面端全局快捷键（`AppHotkeyManager`）

`AppHotkeyManager` 仅在 PC 平台（`PlatformUtils.isPC()`）生效，由 `HomeScreen.afterFirstLayout` 调用 `AppHotkeyManager.init()` 注册，并在 `HotkeySettingsScreen` 修改配置后调用 `registerAll()` 热重载：

| 配置字段（`SettingConfigItemHotkeys`） | 默认按键组合（Windows/Linux） | 默认按键组合（macOS） | 触发行为 |
| :--- | :--- | :--- | :--- |
| `toggleWindow` | `Ctrl + Shift + W` | `Cmd + Shift + W` | 若窗口可见且已聚焦则隐藏；否则显示、恢复最小化并聚焦 |
| `toggleProxy` | `Ctrl + Shift + C` | `Cmd + Shift + C` | 检查 `VpnActionHandler.uiStatus.value.state`，已连接则断开，未连接则连接（来源标记 `"hotkey"`） |
| `toggleSystemProxy` | `Ctrl + Shift + S` | `Cmd + Shift + S` | 翻转 `autoSetSystemProxy` 并持久化，调用 `VPNService.setSystemProxy(next)` |
| `cycleProxyMode` | `Ctrl + Shift + M` | `Cmd + Shift + M` | 按 `rule -> global -> direct -> rule` 循环切换（`getNextProxyMode`）并写入 `ClashSettingManager.setConfigsMode` |
| macOS 应用内关闭（内置） | — | `Cmd + W`（`HotKeyScope.inapp`） | 无论全局快捷键总开关 `enabled` 是否开启，均注册隐藏窗口行为 |

---

## 8. 跨平台注意点与验证命令

### 常见坑点
1. **单实例与冷启动参数**：`main.dart` 的 `_ensureSingleInstanceOrExit()` 仅在 Release 模式（`bool.fromEnvironment("dart.vm.product")`）启用；Linux 上因启动路径差异（如 AppImage/`xdg-open`），特意将 `FlutterSingleInstance.processName` 固定为 `AppUtils.getId()` 并设 `maxRetries: 5`。
2. **Linux 屏幕倒置兼容**：部分 Linux 设备存在 Flutter 渲染倒置问题，可通过环境变量 `WMIMO_ROTATE_180=1` 在 `MyApp.build()` 外层包裹 `RotatedBox(quarterTurns: 2)`。
3. **TV 模式下双弹窗陷阱**：`TextFieldEx` 在 `popupEdit` 模式必须设置 `ignorePointers: true` 且内层 `onTap: null`，否则触摸屏幕点击输入框时会先后触发内层 `TextField` 与外层 `InkWell` 导致弹出两个叠加的 `AlertDialog`（由 `test/tv_mode_test.dart` 覆盖防回归）。
4. **Windows 无边框窗口与系统托盘**：`MyAppState.initState` 设置 `windowManager.setPreventClose(true)`，点击标题栏关闭按钮仅隐藏窗口到系统托盘，真正退出需通过托盘菜单 `kMenuExit` 或应用退出事件调用 `_quit()`。

### 调试与验证命令

```bash
# 主题令牌、原子配置写回滚与 WmimoAppBar 测试
flutter test test/theme_test.dart

# 首次启动双步引导（宽屏/窄屏）与用户协议查看模式测试
flutter test test/onboarding_flow_test.dart test/user_agreement_screen_test.dart

# TV 模式按键映射、弹窗防重入与多语言文案完整性测试
flutter test test/tv_mode_test.dart

# 全局快捷键序列化与出站模式循环切换测试
flutter test test/app_hotkey_manager_test.dart

# 桌面标题栏与窗口组件测试
flutter test test/desktop_window_caption_bar_test.dart
```
