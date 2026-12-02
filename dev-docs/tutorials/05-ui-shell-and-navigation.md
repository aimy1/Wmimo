# 第 5 步：搭建设计令牌（ThemeDefine）、桌面/移动双端导航壳层与首次两步引导流

## 1. 模块定位与架构边界

本教程承接核心网络服务与数据层初始化，从零搭建 Wmimo 的 **UI 视觉底座、自适应导航壳层与首次启动引导流**：

- **视觉与动效令牌（Design Tokens）**：由 `ThemeDefine` 统一声明品牌色、中性暗黑面层级、4 级圆角、3 档动效时长与曲线，并由 `Themes`（`ChangeNotifier`）与 `ThemeDataLight` / `ThemeDataDark` 编译为 Material 3 `ThemeData`，同时通过 `NativeThemeHelper` 同步原生窗口/状态栏外观。
- **自适应双端导航壳层（Responsive Shell）**：`HomeScreen` 以视口宽度 `640.0` 为断点（`MediaQuery.of(context).size.width >= 640`），在桌面/宽屏呈现 **左侧 180px 固定侧边栏 + 右侧工作区（`DesktopWindowCaptionBar` + `AnimatedIndexedStack`）**，在移动端/窄屏呈现 **无边框顶栏 + `AnimatedIndexedStack` + 底部 5 标签导航栏**。每个 Tab 内部挂载独立 `_TabNavigator`（各自拥有 `GlobalKey<NavigatorState>`），实现互不干扰的嵌套路由栈。
- **首次启动两步引导流（Two-Step Onboarding）**：`HomeScreen.afterFirstLayout` 异步检查 `LocalStorage` 中的 `first_launch_language_selected` 与 `userAgreementAgreedKey`，按需全屏弹出 `WelcomeLanguageScreen`，完成「第 1 步：10 国语言实时切换 -> 第 2 步：对应语种用户协议阅读与同意/退出」闭环。

> **架构边界**：`ThemeDefine` 与 `HomeScreen` 仅负责视觉定义、Tab 路由调度、全局生命周期与 VPN 状态展示，不直接执行核心代理启停（通过 `VpnActionHandler` 回调委托给仪表盘）或配置序列化（委托给 `SettingManager` 与 `LocalStorage`）。

---

## 2. 核心源码文件映射表

| 模块职责 | 源码路径 | 核心类型 / 符号 |
| :--- | :--- | :--- |
| 全局视觉与动效令牌 | [lib/screens/theme_define.dart](../../lib/screens/theme_define.dart) | `ThemeDefine` |
| 主题状态控制器 | [lib/screens/themes.dart](../../lib/screens/themes.dart) | `Themes` |
| 亮色 / 暗色 Material 3 主题 | [lib/screens/theme_data_light.dart](../../lib/screens/theme_data_light.dart)、[lib/screens/theme_data_dark.dart](../../lib/screens/theme_data_dark.dart) | `ThemeDataLight`、`ThemeDataDark` |
| 应用入口与主题/语言挂载 | [lib/main.dart](../../lib/main.dart) | `main`、`MyApp`、`MyAppState` |
| 桌面/移动自适应主壳层 | [lib/screens/home_screen.dart](../../lib/screens/home_screen.dart) | `HomeScreen`、`_HomeScreenState`、`_TabNavigator` |
| 桌面无边框标题栏与拖拽区 | [lib/screens/widgets/desktop_window_caption_bar.dart](../../lib/screens/widgets/desktop_window_caption_bar.dart) | `DesktopWindowCaptionBar`、`DesktopDragArea` |
| 带轻量过渡与懒加载的 Tab 容器 | [lib/screens/widgets/animated_indexed_stack.dart](../../lib/screens/widgets/animated_indexed_stack.dart) | `AnimatedIndexedStack` |
| 首次启动两步引导页 | [lib/screens/welcome_language_screen.dart](../../lib/screens/welcome_language_screen.dart) | `WelcomeLanguageScreen`、`_LanguageOption` |
| 引导页与主题验证测试 | [test/onboarding_flow_test.dart](../../test/onboarding_flow_test.dart)、[test/theme_test.dart](../../test/theme_test.dart) | Widget 自动化测试 |

---

## 3. 整体交互与状态流转图

```mermaid
flowchart TD
    Boot["main() 启动初始化"] --> InitCfg["SettingManager.init() + NativeThemeHelper.syncTheme()"]
    InitCfg --> AppRoot["TranslationProvider -> MyApp (Provider<Themes>)"]
    AppRoot --> Home["HomeScreen 挂载 5 个 _TabNavigator"]
    Home --> FirstLayout["afterFirstLayout() 触发"]
    FirstLayout --> CheckLS{"检查 LocalStorage 双 Key"}
    CheckLS -- "均为 true" --> MainUI["直接进入主壳层"]
    CheckLS -- "缺少 language 或 agreement" --> Onboard["Navigator.push(WelcomeLanguageScreen)"]
    Onboard --> Step1["Step 1: 10 语言卡片实时切换 LocaleSettings.setLocale"]
    Step1 -- "点击下一步 (保存 languageTag + first_launch_language_selected)" --> Step2["Step 2: AssetsUtils.loadUserAgreement(locale)"]
    Step2 -- "点击同意 (写入 userAgreementAgreedKey)" --> MainUI
    Step2 -- "点击不同意并退出" --> ExitApp["ServicesBinding.exitApplication + exit(0)"]

    MainUI --> Viewport{"width >= 640 ?"}
    Viewport -- "是 (桌面/宽屏)" --> DesktopShell["180px 侧边栏 + SidebarTrafficCard + Footer + DesktopWindowCaptionBar"]
    Viewport -- "否 (移动/窄屏)" --> MobileShell["AnimatedIndexedStack(lazy: true) + 60px BottomNavBar"]
```

---

## 4. 从零搭建步骤

### 第 1 步：创建设计令牌 `ThemeDefine` 与主题控制器

1. 在 [lib/screens/theme_define.dart](../../lib/screens/theme_define.dart) 中定义集中式设计令牌，涵盖以下 4 组常量：
   - **色彩系统**：品牌青蓝（`kColorBlue = Color(0xFF00BCDF)`、`kColorBlueLight`、`kColorBlueDark`）、状态色（`kColorGreenBright`、`kColorAmber`、`kColorRed`）以及 Neutral Dark 分层表面色（从底层的 `kColorDarkBg = 0xFF121212`、`kColorDarkInner = 0xFF141416`、`kColorDarkSidebar = 0xFF161618`、`kColorDarkCard = 0xFF1C1C1E` 到浮层 `kColorDarkElevated = 0xFF262629` 与边框 `kColorDarkBorder = 0xFF2C2C2E`）。
   - **4 级圆角阶梯**：`kRadiusLarge = 16.0`、`kRadiusMedium = 12.0`、`kRadiusSmall = 8.0`、`kRadiusMicro = 4.0`，并派生 `kBorderRadius`、`kCardBorderRadius`、`kButtonBorderRadius`。
   - **统一动效令牌**：`enableAnimations` 全局开关配合 `durationMicro`（150ms）、`durationState`（200ms）、`durationView`（220ms）与 `duration(Duration d)` 辅助方法，当关闭动画时直接返回 `Duration.zero`。
   - **缓动曲线**：`kCurveStandard`（`Curves.easeOutCubic`）、`kCurveEmphasized`（`Curves.easeOutQuart`）、`kCurveView`（`Curves.fastOutSlowIn`）。

```dart
// lib/screens/theme_define.dart 核心结构
class ThemeDefine {
  static const kColorBlue = Color(0xFF00BCDF);
  static const kColorGreenBright = Color(0xFF10B981);
  static const kColorDarkBg = Color(0xFF121212);
  static const kColorDarkSidebar = Color(0xFF161618);
  static const kColorDarkCard = Color(0xFF1C1C1E);
  static const kColorDarkBorder = Color(0xFF2C2C2E);

  static const String kThemeSystem = "system";
  static const String kThemeLight = "light";
  static const String kThemeDark = "dark";

  static bool enableAnimations = true;
  static const Duration kDurationMicro = Duration(milliseconds: 150);
  static Duration get durationMicro =>
      enableAnimations ? kDurationMicro : Duration.zero;
  static Duration duration(Duration d) =>
      enableAnimations ? d : Duration.zero;
  static const Curve kCurveStandard = Curves.easeOutCubic;
}
```

2. 创建 [lib/screens/themes.dart](../../lib/screens/themes.dart) 中的 `Themes`（混入 `ChangeNotifier`），负责：
   - `setTheme(String theme, bool notify)`：校验 `kThemeSystem` / `kThemeLight` / `kThemeDark`，调用 `NativeThemeHelper.syncTheme(_theme)` 同步原生窗口（如 Windows DWM 暗色标题栏），按需调用 `notifyListeners()`。
   - `themeMode()`、`themeData(BuildContext)`：供 `MaterialApp` 使用。
   - `getStatusBarBrightness`（iOS）与 `getStatusBarIconBrightness`（Android）：适配移动端状态栏图标明暗对比。

3. 在 [lib/main.dart](../../lib/main.dart) 中用 `MultiProvider` 注入 `_themes`，并通过 `Consumer<Themes>` 驱动 `MaterialApp`，同时在 `MaterialApp.builder` 中按 `SettingManager.getConfig().ui.disableFontScaler` 和 `ui.enableAnimations` 覆写 `MediaQueryData`（`textScaler` 与 `disableAnimations`）。

---

### 第 2 步：实现懒加载与微动效 Tab 容器 `AnimatedIndexedStack`

传统 `IndexedStack` 会在首帧一次性构建全部 5 个页面导致冷启动卡顿，而普通条件渲染又会丢失页面滚动与搜索状态。在 [lib/screens/widgets/animated_indexed_stack.dart](../../lib/screens/widgets/animated_indexed_stack.dart) 中采用「首次激活集合 `_activatedIndices` + 180ms Fade/Slide 过渡」方案：

```dart
// lib/screens/widgets/animated_indexed_stack.dart 关键逻辑
class _AnimatedIndexedStackState extends State<AnimatedIndexedStack>
    with SingleTickerProviderStateMixin {
  final Set<int> _activatedIndices = {};

  @override
  void initState() {
    super.initState();
    _activatedIndices.add(widget.index); // 首屏仅激活默认 Tab
    // 初始化 180ms AnimationController 与 (0, 0.014) -> Offset.zero 的 SlideTransition
  }

  @override
  void didUpdateWidget(covariant AnimatedIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _activatedIndices.add(widget.index);
    if (oldWidget.index != widget.index) {
      final disableAnimations = !ThemeDefine.enableAnimations ||
          (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
      if (disableAnimations) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }
}
```

当 `lazy: true` 时，未访问过的 Tab 暂以 `const SizedBox.shrink()` 占位；一旦访问过便永久保留在 `IndexedStack` 中，既降低启动开销，又保证切换回来时列表位置、延迟测试状态不丢失。

---

### 第 3 步：搭建 `HomeScreen` 双端自适应壳层与独立嵌套路由

在 [lib/screens/home_screen.dart](../../lib/screens/home_screen.dart) 中完成以下核心组装：

1. **定义 5 个顶级 Tab 与独立 `NavigatorState`**：
   - 索引 `0`：首页仪表盘（`HomeScreenWidgetPart1`）
   - 索引 `1`：代理节点（`ProxyBoardScreen`）
   - 索引 `2`：配置管理（`ProfilesBoardScreen`，切换至此 Tab 时主动触发 `ProfileManager.load()`）
   - 索引 `3`：连接监控（`ConnectionsScreen`）
   - 索引 `4`：应用设置（`SettingsScreen`）
   每个 Tab 包裹在 `_TabNavigator(navigatorKey: _navigatorKeys[i], child: ...)` 中，挂载全局 `AppRouteObserver.instance`。

2. **响应式壳层切换（`isDesktop = MediaQuery.of(context).size.width >= 640`）**：
   - **桌面 / 宽屏模式（`isDesktop == true`）**：
     - 左侧 180px 侧边栏：顶部为可拖拽品牌区 `DesktopDragArea`（macOS 预留 `34px` 顶部空间避让红绿灯按钮）、中间为 `_buildNavItem` 列表（支持 hover 高亮、右侧 3x14px 指示条、设置项红点更新徽标 `AutoUpdateManager.getVersionCheck().newVersion`）、底部固定挂载 `SidebarTrafficCard`（点击跳转至连接监控 Tab `3`）与 `_buildSidebarFooter`（一键连接/断开按钮）。
     - 右侧工作区：PC 平台顶部展示 `DesktopWindowCaptionBar()`（提供无边框窗口的拖拽与最小化/最大化/关闭按钮），下方为 `AnimatedIndexedStack(index: _currentNavIndex, lazy: true, children: _tabPages)`。
   - **移动 / 窄屏模式（`isDesktop == false`）**：
     - 主体为 `AnimatedIndexedStack`，若运行在 PC 窄窗下会在顶部补充 `DesktopWindowCaptionBar(showLeadingLogo: true)`。
     - 底部通过 `Scaffold.bottomNavigationBar` 渲染 60px 高的 `_buildBottomNavBar`（选中态药丸背景动画 + 图标交叉切换 + 设置红点）。

3. **返回键逐级回退拦截（`PopScope`）**：
   - 先尝试弹出当前 Tab 内部子路由（`currentNavigator.canPop()` -> `pop()`）；
   - 若在子 Tab 根路由且 `_currentNavIndex != 0`，先回到首页 Tab `0`；
   - 若已在首页根路由且为 Android / iOS，调用 `MoveToBackgroundUtils.moveToBackground()` 退至后台保活。

4. **再次点击当前 Tab 回退根路由**：在侧边栏 `_buildNavItem` 与底部栏 `_buildBottomNavBar` 的 `onTap` 中，如果点击当前已选中的 Tab，会调用 `navState.popUntil((route) => route.isFirst)` 一键回到该 Tab 首页。

---

### 第 4 步：实现首次启动两步引导流 `WelcomeLanguageScreen`

在 `HomeScreen.afterFirstLayout` 中调用 `showAgreement()`，读取 `LocalStorage` 持久化标记：
- `firstLaunchLanguageKey`（`'first_launch_language_selected'`）
- `userAgreementAgreedIdKey`（`'userAgreementAgreedKey'`）

若任一标记缺失，则通过 `Navigator.push` 以 `fullscreenDialog: true` 弹出 [lib/screens/welcome_language_screen.dart](../../lib/screens/welcome_language_screen.dart)：

```dart
await Navigator.push(
  context,
  MaterialPageRoute(
    settings: WelcomeLanguageScreen.routSettings(),
    fullscreenDialog: true,
    builder: (context) => WelcomeLanguageScreen(
      initialStep: languageSelected == null ? 0 : 1,
      onLanguageConfirmed: (locale) async {
        SettingManager.getConfig().languageTag = locale.languageTag;
        SettingManager.save();
        await LocalStorage.write(firstLaunchLanguageKey, "true");
      },
      onAgreementAccepted: () async {
        await LocalStorage.write(userAgreementAgreedIdKey, "true");
      },
    ),
  ),
);
```

`WelcomeLanguageScreen` 内部以 `_kWideBreakpoint = 760.0` 区分宽屏双栏（左侧品牌 + 垂直双步 Stepper + 隐私摘要卡片，右侧交互舞台）与窄屏紧凑布局（顶部 `1 / 2` 胶囊徽标 + 水平进度条，底部固定操作栏）：
1. **Step 1（`_currentStep == 0`）**：渲染 10 国语言网格（`zh-CN`、`zh-TW`、`en`、`ja`、`ko`、`ru`、`es`、`de`、`fa`、`ar`），点击卡片立即调用 `LocaleSettings.setLocale(item.locale)` 实现引导界面实时热切换；点击下一步（`Key('onboarding_next_button')`）持久化语言并进入 Step 2。
2. **Step 2（`_currentStep == 1`）**：调用 `AssetsUtils.loadUserAgreement(_selectedLocale)` 按当前选中语言加载 `assets/txts/user_agreement_*.txt`；提供返回上一步（`Key('onboarding_back_to_language')`）、不同意并退出（`Key('onboarding_disagree_button')`，触发 `ServicesBinding.instance.exitApplication` + `exit(0)`）以及同意并继续（`Key('onboarding_agree_button')`）。

---

## 5. 跨平台注意点与常见坑点

1. **Windows Emoji 字体回退**：Windows 平台下部分国旗 Emoji 在默认字体中无法彩色渲染，[lib/screens/welcome_language_screen.dart](../../lib/screens/welcome_language_screen.dart) 在旗帜文本上显式设置了 `fontFamily: Platform.isWindows ? 'Emoji' : null`，节点标签处同样使用了 `fontFamilyFallback: Platform.isWindows ? const ['Emoji'] : null`。
2. **macOS 红绿灯安全边距**：macOS 启用隐藏标题栏时，侧边栏顶部品牌 Logo 必须预留 `Platform.isMacOS ? 34 : 14` 的上内边距，避免与系统窗口控制按钮重叠。
3. **无障碍与低性能设备兼容**：任何新增动画都必须使用 `ThemeDefine.duration(...)` / `ThemeDefine.durationMicro` 等包装方法，同时在 `AnimatedIndexedStack` 中额外检查 `MediaQuery.maybeDisableAnimationsOf(context)`，避免在开启系统「减弱动画」时出现状态不同步。
4. **测试可注入性**：`WelcomeLanguageScreen` 通过构造函数暴露了 `agreementLoader`、`onLanguageConfirmed`、`onAgreementAccepted`、`onExitApp` 四个可选回调，单元测试无需依赖真实磁盘 `LocalStorage` 或 `rootBundle` 即可完整覆盖两步流程。

---

## 6. 调试与验证命令

在仓库根目录执行以下命令验证主题定义、首次引导流及静态分析：

```bash
# 1. 验证桌面宽屏 & 移动窄屏两步引导流、语言实时切换与协议查看
flutter test test/onboarding_flow_test.dart

# 2. 验证亮色/暗色主题与 ThemeDefine 令牌配置
flutter test test/theme_test.dart

# 3. 验证桌面无边框标题栏与侧边栏 VPN 状态联动
flutter test test/desktop_window_caption_bar_test.dart test/vpn_sidebar_status_test.dart

# 4. 运行静态代码分析
flutter analyze lib/screens/theme_define.dart lib/screens/home_screen.dart lib/screens/welcome_language_screen.dart lib/screens/widgets/animated_indexed_stack.dart
```

<!-- tutorial-nav -->

---

← 上一篇：[04 · 订阅解析与链式代理引擎](04-profile-subscription-engine.md) · [教程目录](README.md) · 下一篇：[06 · 仪表盘、测速与网络诊断](06-proxy-dashboard-and-tools.md) →
