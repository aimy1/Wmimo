import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/assets_utils.dart';
import 'package:wmimo/app/utils/move_to_background_utils.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/theme_define.dart';
import 'package:wmimo/screens/widgets/desktop_window_caption_bar.dart';
import 'package:wmimo/screens/widgets/framework.dart';

class _LanguageOption {
  final AppLocale locale;
  final String nativeName;
  final String englishName;
  final String flag;

  const _LanguageOption({
    required this.locale,
    required this.nativeName,
    required this.englishName,
    required this.flag,
  });
}

class WelcomeLanguageScreen extends LasyRenderingStatefulWidget {
  static RouteSettings routSettings() {
    return const RouteSettings(name: "WelcomeLanguageScreen");
  }

  /// 0 = Start from Language Selection -> Privacy Agreement.
  /// 1 = Start directly at Privacy Agreement (e.g. language already selected).
  final int initialStep;

  /// Optional loader override for agreement text (defaults to AssetsUtils).
  final Future<String> Function(AppLocale locale)? agreementLoader;

  /// Called when the user confirms language in Step 1.
  final Future<void> Function(AppLocale locale)? onLanguageConfirmed;

  /// Called when the user accepts the agreement in Step 2.
  final Future<void> Function()? onAgreementAccepted;

  /// Optional override for exit action on "Disagree & Exit".
  final Future<void> Function()? onExitApp;

  const WelcomeLanguageScreen({
    super.key,
    this.initialStep = 0,
    this.agreementLoader,
    this.onLanguageConfirmed,
    this.onAgreementAccepted,
    this.onExitApp,
  });

  @override
  State<WelcomeLanguageScreen> createState() => _WelcomeLanguageScreenState();
}

class _WelcomeLanguageScreenState
    extends LasyRenderingState<WelcomeLanguageScreen> {
  static const double _kWideBreakpoint = 760.0;

  static const List<_LanguageOption> _languages = [
    _LanguageOption(
      locale: AppLocale.zhCn,
      nativeName: '简体中文',
      englishName: 'Simplified Chinese',
      flag: '🇨🇳',
    ),
    _LanguageOption(
      locale: AppLocale.zhTw,
      nativeName: '繁體中文',
      englishName: 'Traditional Chinese',
      flag: '🇹🇼',
    ),
    _LanguageOption(
      locale: AppLocale.en,
      nativeName: 'English',
      englishName: 'English (US)',
      flag: '🇺🇸',
    ),
    _LanguageOption(
      locale: AppLocale.ja,
      nativeName: '日本語',
      englishName: 'Japanese',
      flag: '🇯🇵',
    ),
    _LanguageOption(
      locale: AppLocale.ko,
      nativeName: '한국어',
      englishName: 'Korean',
      flag: '🇰🇷',
    ),
    _LanguageOption(
      locale: AppLocale.ru,
      nativeName: 'Русский',
      englishName: 'Russian',
      flag: '🇷🇺',
    ),
    _LanguageOption(
      locale: AppLocale.es,
      nativeName: 'Español',
      englishName: 'Spanish',
      flag: '🇪🇸',
    ),
    _LanguageOption(
      locale: AppLocale.de,
      nativeName: 'Deutsch',
      englishName: 'German',
      flag: '🇩🇪',
    ),
    _LanguageOption(
      locale: AppLocale.fa,
      nativeName: 'فارسی',
      englishName: 'Persian',
      flag: '🇮🇷',
    ),
    _LanguageOption(
      locale: AppLocale.ar,
      nativeName: 'العربية',
      englishName: 'Arabic',
      flag: '🇸🇦',
    ),
  ];

  final ScrollController _termsScrollController = ScrollController();

  late AppLocale _selectedLocale;
  late int _currentStep;
  Future<String>? _agreementFuture;
  AppLocale? _loadedAgreementLocale;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep.clamp(0, 1);
    _selectedLocale = LocaleSettings.currentLocale;
    if (!_languages.any((l) => l.locale == _selectedLocale)) {
      final tag = SettingManager.getConfig().languageTag;
      final matched = _languages.where((l) => l.locale.languageTag == tag);
      if (matched.isNotEmpty) {
        _selectedLocale = matched.first.locale;
      } else {
        _selectedLocale = AppLocale.zhCn;
      }
    }
    if (_currentStep == 1) {
      _ensureAgreementLoaded();
    }
  }

  @override
  void dispose() {
    _termsScrollController.dispose();
    super.dispose();
  }

  _LanguageOption get _selectedOption {
    return _languages.firstWhere(
      (item) => item.locale == _selectedLocale,
      orElse: () => _languages.first,
    );
  }

  void _ensureAgreementLoaded() {
    if (_agreementFuture != null && _loadedAgreementLocale == _selectedLocale) {
      return;
    }
    _loadedAgreementLocale = _selectedLocale;
    final loader = widget.agreementLoader;
    _agreementFuture = loader != null
        ? loader(_selectedLocale)
        : AssetsUtils.loadUserAgreement(_selectedLocale);
  }

  Future<void> _onSelectLocale(_LanguageOption item) async {
    setState(() {
      _selectedLocale = item.locale;
    });
    await LocaleSettings.setLocale(item.locale);
  }

  Future<void> _onNextToAgreement() async {
    if (widget.onLanguageConfirmed != null) {
      await widget.onLanguageConfirmed!(_selectedLocale);
    } else {
      SettingManager.getConfig().languageTag = _selectedLocale.languageTag;
      SettingManager.save();
    }
    if (!mounted) return;
    setState(() {
      _currentStep = 1;
      _ensureAgreementLoaded();
    });
  }

  void _onBackToLanguage() {
    if (_currentStep == 0) return;
    setState(() {
      _currentStep = 0;
    });
  }

  Future<void> _onAgreeAndContinue() async {
    if (widget.onAgreementAccepted != null) {
      await widget.onAgreementAccepted!();
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _onDisagreeAndExit() async {
    if (widget.onExitApp != null) {
      await widget.onExitApp!();
      return;
    }
    try {
      await ServicesBinding.instance.exitApplication(AppExitType.required);
    } catch (_) {}
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    final tcontext = Translations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? ThemeDefine.kColorDarkBg
        : ThemeDefine.kColorLightBg;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentStep == 1 && widget.initialStep == 0) {
          _onBackToLanguage();
          return;
        }
        if (Platform.isAndroid || Platform.isIOS) {
          MoveToBackgroundUtils.moveToBackground();
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: PreferredSize(
          preferredSize: Size.zero,
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        body: Column(
          children: [
            if (PlatformUtils.isPC())
              const DesktopWindowCaptionBar(showLeadingLogo: true),
            Expanded(
              child: SafeArea(
                top: !PlatformUtils.isPC(),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= _kWideBreakpoint;
                    if (isWide) {
                      return _buildWideShell(
                        context,
                        tcontext: tcontext,
                        isDark: isDark,
                        constraints: constraints,
                      );
                    }
                    return _buildCompactShell(
                      context,
                      tcontext: tcontext,
                      isDark: isDark,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWideShell(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required BoxConstraints constraints,
  }) {
    final cardBg = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    final stageBg = isDark
        ? ThemeDefine.kColorDarkInner
        : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);
    final cardHeight = (constraints.maxHeight - 44).clamp(480.0, 620.0);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 920,
            maxHeight: cardHeight,
          ),
          child: Container(
            key: const Key('onboarding_wide_layout'),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDark ? 0.24 : 0.05,
                  ),
                  blurRadius: isDark ? 24 : 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Column(
                children: [
                  _buildTopAccentBar(),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left Pane: Brand + Stepper + Context
                        Expanded(
                          flex: 9,
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildBrandHeader(tcontext, isDark),
                                const SizedBox(height: 28),
                                _buildVerticalStepper(
                                  context,
                                  tcontext: tcontext,
                                  isDark: isDark,
                                  borderColor: borderColor,
                                ),
                                const Spacer(),
                                AnimatedSwitcher(
                                  duration: ThemeDefine.durationView,
                                  child: _currentStep == 0
                                      ? _buildLanguageInfoCard(
                                          context,
                                          tcontext: tcontext,
                                          isDark: isDark,
                                          stageBg: stageBg,
                                          borderColor: borderColor,
                                        )
                                      : _buildPrivacyChecklistCard(
                                          context,
                                          tcontext: tcontext,
                                          isDark: isDark,
                                          stageBg: stageBg,
                                          borderColor: borderColor,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: borderColor,
                        ),
                        // Right Pane: Interactive Stage
                        Expanded(
                          flex: 13,
                          child: Container(
                            color: stageBg,
                            padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
                            child: AnimatedSwitcher(
                              duration: ThemeDefine.durationView,
                              switchInCurve: ThemeDefine.kCurveStandard,
                              switchOutCurve: Curves.easeInCubic,
                              child: _currentStep == 0
                                  ? _buildWideLanguageStep(
                                      context,
                                      tcontext: tcontext,
                                      isDark: isDark,
                                      borderColor: borderColor,
                                    )
                                  : _buildWideAgreementStep(
                                      context,
                                      tcontext: tcontext,
                                      isDark: isDark,
                                      borderColor: borderColor,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactShell(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
  }) {
    final cardBg = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    final stageBg = isDark
        ? ThemeDefine.kColorDarkInner
        : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Container(
            key: const Key('onboarding_compact_layout'),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDark ? 0.22 : 0.045,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Column(
                children: [
                  _buildTopAccentBar(),
                  // Compact Header + Horizontal Stepper
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildAppLogo(isDark, size: 38),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Wmimo',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  Text(
                                    tcontext.WelcomeLanguageScreen.welcomeTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.52),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildCompactStepBadge(isDark, borderColor),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildHorizontalStepBar(
                          context,
                          tcontext: tcontext,
                          isDark: isDark,
                          borderColor: borderColor,
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: borderColor),
                  // Middle Interactive Content
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: ThemeDefine.durationView,
                      switchInCurve: ThemeDefine.kCurveStandard,
                      switchOutCurve: Curves.easeInCubic,
                      child: _currentStep == 0
                          ? _buildCompactLanguageStep(
                              context,
                              tcontext: tcontext,
                              isDark: isDark,
                              borderColor: borderColor,
                            )
                          : _buildCompactAgreementStep(
                              context,
                              tcontext: tcontext,
                              isDark: isDark,
                              stageBg: stageBg,
                              borderColor: borderColor,
                            ),
                    ),
                  ),
                  // Fixed Bottom Action Bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      border: Border(
                        top: BorderSide(color: borderColor, width: 1),
                      ),
                    ),
                    child: _currentStep == 0
                        ? _buildNextButton(tcontext)
                        : _buildAgreementActionRow(tcontext, isDark),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopAccentBar() {
    return Container(
      height: 2.5,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeDefine.kColorBlue,
            ThemeDefine.kColorBlueDark,
          ],
        ),
      ),
    );
  }

  Widget _buildAppLogo(bool isDark, {double size = 44}) {
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: isDark ? ThemeDefine.kColorDarkElevated : Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Image.asset(
        'assets/images/app_icon_128.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => const Icon(
          Icons.language_rounded,
          color: ThemeDefine.kColorBlue,
        ),
      ),
    );
  }

  Widget _buildBrandHeader(Translations tcontext, bool isDark) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        _buildAppLogo(isDark, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Wmimo',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tcontext.WelcomeLanguageScreen.welcomeTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalStepper(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color borderColor,
  }) {
    final step1Done = _currentStep > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildVerticalStepTile(
          key: const Key('onboarding_step_language'),
          stepNumber: '1',
          title: tcontext.meta.language,
          subtitle: '${_selectedOption.flag} ${_selectedOption.nativeName}',
          isActive: _currentStep == 0,
          isCompleted: step1Done,
          isDark: isDark,
          onTap: step1Done ? _onBackToLanguage : null,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: AnimatedContainer(
            duration: ThemeDefine.durationState,
            width: 1.5,
            height: 22,
            color: step1Done
                ? ThemeDefine.kColorBlue.withValues(alpha: 0.6)
                : borderColor,
          ),
        ),
        _buildVerticalStepTile(
          key: const Key('onboarding_step_agreement'),
          stepNumber: '2',
          title: tcontext.UserAgreementScreen.privacyFirst,
          subtitle: tcontext.meta.privacyPolicy,
          isActive: _currentStep == 1,
          isCompleted: false,
          isDark: isDark,
          onTap: null,
        ),
      ],
    );
  }

  Widget _buildVerticalStepTile({
    Key? key,
    required String stepNumber,
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isCompleted,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final circleBg = isCompleted
        ? ThemeDefine.kColorGreenBright
        : (isActive
            ? ThemeDefine.kColorBlue
            : (isDark
                ? ThemeDefine.kColorDarkElevated
                : const Color(0xFFF1F5F9)));

    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            AnimatedContainer(
              duration: ThemeDefine.durationState,
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: circleBg,
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : Text(
                      stepNumber,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isActive
                            ? Colors.white
                            : onSurface.withValues(alpha: 0.55),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isActive || isCompleted
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isActive || isCompleted
                          ? onSurface
                          : onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: onSurface.withValues(alpha: 0.48),
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.edit_outlined,
                size: 15,
                color: ThemeDefine.kColorBlue.withValues(alpha: 0.85),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStepBadge(bool isDark, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.30 : 0.22),
        ),
      ),
      child: Text(
        '${_currentStep + 1} / 2',
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: ThemeDefine.kColorBlue,
        ),
      ),
    );
  }

  Widget _buildHorizontalStepBar(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color borderColor,
  }) {
    final step1Done = _currentStep > 0;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: const Key('onboarding_step_language'),
            onTap: step1Done ? _onBackToLanguage : null,
            borderRadius: BorderRadius.circular(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      step1Done
                          ? Icons.check_circle_rounded
                          : Icons.language_rounded,
                      size: 14,
                      color: step1Done
                          ? ThemeDefine.kColorGreenBright
                          : ThemeDefine.kColorBlue,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        tcontext.meta.language,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: step1Done
                              ? Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.72)
                              : ThemeDefine.kColorBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: ThemeDefine.durationState,
                  height: 3,
                  decoration: BoxDecoration(
                    color: step1Done
                        ? ThemeDefine.kColorGreenBright
                        : ThemeDefine.kColorBlue,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: _currentStep == 1
                        ? ThemeDefine.kColorBlue
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      tcontext.meta.privacyPolicy,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: _currentStep == 1
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: _currentStep == 1
                            ? ThemeDefine.kColorBlue
                            : Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: ThemeDefine.durationState,
                height: 3,
                decoration: BoxDecoration(
                  color: _currentStep == 1
                      ? ThemeDefine.kColorBlue
                      : borderColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageInfoCard(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color stageBg,
    required Color borderColor,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Container(
      key: const ValueKey('left_lang_info'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: stageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.translate_rounded,
              size: 16,
              color: ThemeDefine.kColorBlue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tcontext.WelcomeLanguageScreen.subtitle,
              style: TextStyle(
                fontSize: 12,
                height: 1.55,
                color: onSurface.withValues(alpha: 0.68),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyChecklistCard(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color stageBg,
    required Color borderColor,
  }) {
    return Container(
      key: const ValueKey('left_privacy_checklist'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: stageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChecklistItem(
            context,
            icon: Icons.shield_outlined,
            label: tcontext.UserAgreementScreen.zeroData,
          ),
          const SizedBox(height: 10),
          _buildChecklistItem(
            context,
            icon: Icons.offline_bolt_outlined,
            label: tcontext.UserAgreementScreen.localExecution,
          ),
          const SizedBox(height: 10),
          _buildChecklistItem(
            context,
            icon: Icons.verified_user_outlined,
            label: tcontext.UserAgreementScreen.zeroTelemetry,
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Icon(icon, size: 15, color: ThemeDefine.kColorBlue),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: onSurface.withValues(alpha: 0.82),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWideLanguageStep(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color borderColor,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      key: const ValueKey('wide_step_language'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tcontext.WelcomeLanguageScreen.selectLanguage,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
            color: onSurface,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _buildLanguageGrid(
            isDark: isDark,
            cardBaseBg: isDark ? ThemeDefine.kColorDarkCard : Colors.white,
            borderColor: borderColor,
            forceTwoColumns: true,
          ),
        ),
        const SizedBox(height: 16),
        _buildNextButton(tcontext),
      ],
    );
  }

  Widget _buildWideAgreementStep(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color borderColor,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      key: const ValueKey('wide_step_agreement'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              key: const Key('onboarding_back_to_language'),
              onPressed: _onBackToLanguage,
              icon: const Icon(Icons.arrow_back_rounded, size: 19),
              style: IconButton.styleFrom(
                foregroundColor: onSurface.withValues(alpha: 0.78),
                backgroundColor: isDark
                    ? ThemeDefine.kColorDarkCard
                    : Colors.white,
                side: BorderSide(color: borderColor),
                minimumSize: const Size(34, 34),
                padding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tcontext.UserAgreementScreen.privacyFirst,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tcontext.UserAgreementScreen.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: onSurface.withValues(alpha: 0.56),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _buildTermsReader(
            context,
            tcontext: tcontext,
            isDark: isDark,
            backgroundColor: isDark ? ThemeDefine.kColorDarkCard : Colors.white,
            borderColor: borderColor,
          ),
        ),
        const SizedBox(height: 16),
        _buildAgreementActionRow(tcontext, isDark),
      ],
    );
  }

  Widget _buildCompactLanguageStep(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color borderColor,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final tileBg = isDark
        ? ThemeDefine.kColorDarkInner
        : const Color(0xFFF8FAFC);

    return Padding(
      key: const ValueKey('compact_step_language'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tcontext.WelcomeLanguageScreen.selectLanguage,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
              color: onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tcontext.WelcomeLanguageScreen.subtitle,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: onSurface.withValues(alpha: 0.58),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _buildLanguageGrid(
              isDark: isDark,
              cardBaseBg: tileBg,
              borderColor: borderColor,
              forceTwoColumns: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactAgreementStep(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color stageBg,
    required Color borderColor,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Padding(
      key: const ValueKey('compact_step_agreement'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('onboarding_back_to_language'),
                onPressed: _onBackToLanguage,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                style: IconButton.styleFrom(
                  foregroundColor: onSurface.withValues(alpha: 0.78),
                  backgroundColor: stageBg,
                  side: BorderSide(color: borderColor),
                  minimumSize: const Size(32, 32),
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tcontext.UserAgreementScreen.privacyFirst,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 1.5),
                    Text(
                      tcontext.UserAgreementScreen.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: onSurface.withValues(alpha: 0.58),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildPrivacyPill(
                icon: Icons.shield_outlined,
                label: tcontext.UserAgreementScreen.zeroData,
                isDark: isDark,
              ),
              _buildPrivacyPill(
                icon: Icons.offline_bolt_outlined,
                label: tcontext.UserAgreementScreen.localExecution,
                isDark: isDark,
              ),
              _buildPrivacyPill(
                icon: Icons.verified_user_outlined,
                label: tcontext.UserAgreementScreen.zeroTelemetry,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _buildTermsReader(
              context,
              tcontext: tcontext,
              isDark: isDark,
              backgroundColor: stageBg,
              borderColor: borderColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyPill({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.24 : 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: ThemeDefine.kColorBlue),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageGrid({
    required bool isDark,
    required Color cardBaseBg,
    required Color borderColor,
    required bool forceTwoColumns,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            forceTwoColumns || constraints.maxWidth >= 420 ? 2 : 1;
        final mainAxisExtent = crossAxisCount == 2 ? 64.0 : 60.0;

        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 2),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: mainAxisExtent,
          ),
          itemCount: _languages.length,
          itemBuilder: (context, index) {
            final item = _languages[index];
            final isSelected = item.locale == _selectedLocale;
            final onSurface = Theme.of(context).colorScheme.onSurface;

            final tileBg = isSelected
                ? ThemeDefine.kColorBlue.withValues(
                    alpha: isDark ? 0.15 : 0.08,
                  )
                : cardBaseBg;

            final tileBorder = isSelected
                ? ThemeDefine.kColorBlue
                : borderColor;

            return Material(
              color: Colors.transparent,
              child: InkWell(
                key: Key('lang_option_${item.locale.languageTag}'),
                onTap: () => _onSelectLocale(item),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: ThemeDefine.durationState,
                  curve: ThemeDefine.kCurveStandard,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: tileBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: tileBorder,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.black.withValues(alpha: 0.04),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          item.flag,
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: Platform.isWindows ? 'Emoji' : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nativeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? (isDark
                                        ? ThemeDefine.kColorBlueLight
                                        : ThemeDefine.kColorBlueDark)
                                    : onSurface,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              item.englishName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: onSurface.withValues(alpha: 0.48),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      AnimatedContainer(
                        duration: ThemeDefine.durationState,
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ThemeDefine.kColorBlue
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? ThemeDefine.kColorBlue
                                : onSurface.withValues(alpha: 0.22),
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 13.5,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTermsReader(
    BuildContext context, {
    required Translations tcontext,
    required bool isDark,
    required Color backgroundColor,
    required Color borderColor,
  }) {
    _ensureAgreementLoaded();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Scrollbar(
        controller: _termsScrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _termsScrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(right: 10),
          child: FutureBuilder<String>(
            future: _agreementFuture,
            builder: (context, snapshot) {
              final text =
                  snapshot.data ?? tcontext.UserAgreementScreen.loading;
              return SelectableText(
                text,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.65,
                  color: isDark
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF334155),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(Translations tcontext) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: FilledButton(
        key: const Key('onboarding_next_button'),
        onPressed: _onNextToAgreement,
        style: FilledButton.styleFrom(
          backgroundColor: ThemeDefine.kColorBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tcontext.meta.next,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 7),
            const Icon(Icons.arrow_forward_rounded, size: 17),
          ],
        ),
      ),
    );
  }

  Widget _buildAgreementActionRow(Translations tcontext, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton(
              key: const Key('onboarding_disagree_button'),
              onPressed: _onDisagreeAndExit,
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark
                    ? const Color(0xFFF87171)
                    : const Color(0xFFDC2626),
                backgroundColor: isDark
                    ? const Color(0xFF1F1414)
                    : const Color(0xFFFEF2F2),
                side: BorderSide(
                  color: isDark
                      ? const Color(0xFF452222)
                      : const Color(0xFFFECACA),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                tcontext.UserAgreementScreen.disagreeAndExit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 44,
            child: FilledButton(
              key: const Key('onboarding_agree_button'),
              onPressed: _onAgreeAndContinue,
              style: FilledButton.styleFrom(
                backgroundColor: ThemeDefine.kColorBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                tcontext.UserAgreementScreen.agreeAndContinue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
