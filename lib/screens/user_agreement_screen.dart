import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wmimo/app/utils/assets_utils.dart';
import 'package:wmimo/app/utils/move_to_background_utils.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/theme_define.dart';
import 'package:wmimo/screens/widgets/desktop_window_caption_bar.dart';
import 'package:wmimo/screens/widgets/framework.dart';

class UserAgreementScreen extends LasyRenderingStatefulWidget {
  static RouteSettings routSettings() {
    return const RouteSettings(name: "UserAgreementScreen");
  }

  final bool isViewingOnly;
  final bool isPrivacyPolicy;
  final Future<String> Function()? contentLoader;

  const UserAgreementScreen({
    super.key,
    this.isViewingOnly = false,
    this.isPrivacyPolicy = false,
    this.contentLoader,
  });

  @override
  State<UserAgreementScreen> createState() => _UserAgreementScreenState();
}

class _UserAgreementScreenState
    extends LasyRenderingState<UserAgreementScreen> {
  final ScrollController _scrollController = ScrollController();
  Future<String>? _contentFuture;
  bool _copied = false;
  Timer? _copiedResetTimer;

  @override
  void initState() {
    super.initState();
    _contentFuture = _loadContent();
  }

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<String> _loadContent() {
    if (widget.contentLoader != null) {
      return widget.contentLoader!();
    }
    return widget.isPrivacyPolicy
        ? AssetsUtils.loadPrivacyPolicy()
        : AssetsUtils.loadUserAgreement();
  }

  Future<void> _onCopyContent(BuildContext context) async {
    final tcontext = Translations.of(context);
    final text = await (_contentFuture ?? _loadContent());
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();

    if (!mounted) return;
    _copiedResetTimer?.cancel();
    setState(() {
      _copied = true;
    });
    _copiedResetTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(tcontext.UserAgreementScreen.copied),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: ThemeDefine.kColorDarkElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _onDisagreeAndExit() async {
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
    final cardBg = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    final stageBg = isDark
        ? ThemeDefine.kColorDarkInner
        : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);

    return PopScope(
      canPop: widget.isViewingOnly,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (!widget.isViewingOnly && (Platform.isAndroid || Platform.isIOS)) {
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
                    final isWide = constraints.maxWidth >= 740;
                    final maxCardHeight = (constraints.maxHeight -
                            (isWide ? 44 : 24))
                        .clamp(420.0, 680.0);

                    return Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 28 : 16,
                          vertical: isWide ? 20 : 12,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWide ? 780 : 520,
                            maxHeight: maxCardHeight,
                          ),
                          child: Container(
                            key: const Key('user_agreement_card'),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: borderColor, width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.24 : 0.045,
                                  ),
                                  blurRadius: isDark ? 24 : 26,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(19),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    height: 2.5,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          ThemeDefine.kColorBlue,
                                          ThemeDefine.kColorBlueDark,
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      isWide ? 24 : 18,
                                      isWide ? 20 : 16,
                                      isWide ? 24 : 18,
                                      14,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildHeader(context, tcontext, isDark),
                                        const SizedBox(height: 12),
                                        _buildHighlightsRow(tcontext, isDark),
                                      ],
                                    ),
                                  ),
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: borderColor,
                                  ),
                                  Expanded(
                                    child: Container(
                                      color: stageBg,
                                      padding: EdgeInsets.fromLTRB(
                                        isWide ? 24 : 16,
                                        14,
                                        isWide ? 14 : 10,
                                        14,
                                      ),
                                      child: Scrollbar(
                                        controller: _scrollController,
                                        thumbVisibility: true,
                                        child: SingleChildScrollView(
                                          controller: _scrollController,
                                          physics:
                                              const BouncingScrollPhysics(),
                                          padding: const EdgeInsets.only(
                                            right: 10,
                                          ),
                                          child: FutureBuilder<String>(
                                            future: _contentFuture,
                                            builder: (context, snapshot) {
                                              final text = snapshot.data ??
                                                  tcontext
                                                      .UserAgreementScreen
                                                      .loading;
                                              return SelectableText(
                                                text,
                                                style: TextStyle(
                                                  fontSize: 13,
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
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.fromLTRB(
                                      isWide ? 24 : 18,
                                      12,
                                      isWide ? 24 : 18,
                                      16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cardBg,
                                      border: Border(
                                        top: BorderSide(
                                          color: borderColor,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: widget.isViewingOnly
                                        ? _buildViewingActions(
                                            context,
                                            tcontext,
                                            borderColor,
                                          )
                                        : _buildConsentActions(
                                            tcontext,
                                            isDark,
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildHeader(
    BuildContext context,
    Translations tcontext,
    bool isDark,
  ) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.isViewingOnly) ...[
          IconButton(
            onPressed: () => Navigator.pop(context),
            tooltip: tcontext.meta.close,
            icon: const Icon(Icons.arrow_back_rounded, size: 19),
            style: IconButton.styleFrom(
              foregroundColor: onSurface.withValues(alpha: 0.78),
              backgroundColor: isDark
                  ? ThemeDefine.kColorDarkInner
                  : ThemeDefine.kColorLightBg,
              side: BorderSide(color: borderColor),
              minimumSize: const Size(34, 34),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isDark ? ThemeDefine.kColorDarkElevated : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Image.asset(
            'assets/images/app_icon_256.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const Icon(
              Icons.verified_user_outlined,
              color: ThemeDefine.kColorBlue,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isPrivacyPolicy
                    ? tcontext.meta.privacyPolicy
                    : tcontext.UserAgreementScreen.privacyFirst,
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.isPrivacyPolicy
                    ? tcontext.UserAgreementScreen.privacySubtitle
                    : tcontext.UserAgreementScreen.subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: onSurface.withValues(alpha: 0.56),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightsRow(Translations tcontext, bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildHighlightBadge(
          icon: Icons.shield_outlined,
          label: tcontext.UserAgreementScreen.zeroData,
          isDark: isDark,
        ),
        _buildHighlightBadge(
          icon: Icons.offline_bolt_outlined,
          label: tcontext.UserAgreementScreen.localExecution,
          isDark: isDark,
        ),
        _buildHighlightBadge(
          icon: Icons.verified_user_outlined,
          label: tcontext.UserAgreementScreen.zeroTelemetry,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildHighlightBadge({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
          Icon(icon, size: 13, color: ThemeDefine.kColorBlue),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewingActions(
    BuildContext context,
    Translations tcontext,
    Color borderColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              key: const Key('user_agreement_copy_button'),
              onPressed: () => _onCopyContent(context),
              icon: Icon(
                _copied ? Icons.check_rounded : Icons.copy_rounded,
                size: 16,
                color: _copied ? ThemeDefine.kColorGreenBright : null,
              ),
              label: Text(
                _copied ? tcontext.meta.copySuccess : tcontext.meta.copy,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: _copied ? ThemeDefine.kColorGreenBright : null,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: _copied
                      ? ThemeDefine.kColorGreenBright.withValues(alpha: 0.6)
                      : borderColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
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
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: ThemeDefine.kColorBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                tcontext.meta.close,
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

  Widget _buildConsentActions(Translations tcontext, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton(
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
              onPressed: () => Navigator.pop(context),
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
