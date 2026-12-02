import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/theme_define.dart';
import 'package:wmimo/screens/widgets/framework.dart';
import 'package:wmimo/screens/widgets/wmimo_app_bar.dart';

class DonateChannel {
  final String id;
  final String currency;
  final String currencyName;
  final String networkName;
  final String walletAddress;
  final String qrAssetPath;
  final Color accentColor;

  const DonateChannel({
    required this.id,
    required this.currency,
    required this.currencyName,
    required this.networkName,
    required this.walletAddress,
    required this.qrAssetPath,
    this.accentColor = ThemeDefine.kColorGreenBright,
  });

  String get badgeLabel => '$currency · $networkName';
}

class DonateScreen extends LasyRenderingStatefulWidget {
  static RouteSettings routSettings() {
    return const RouteSettings(name: "DonateScreen");
  }

  static const List<DonateChannel> defaultChannels = [
    DonateChannel(
      id: 'usdt_aptos',
      currency: 'USDT',
      currencyName: 'Tether USD',
      networkName: 'APTOS',
      walletAddress:
          '0xce0c3a1d7d8547eb7effd887095da438b89e3edd70e7c7e7927c244c2dd7f345',
      qrAssetPath: 'assets/images/donate_qr.png',
      accentColor: ThemeDefine.kColorGreenBright,
    ),
  ];

  final List<DonateChannel> channels;

  const DonateScreen({
    super.key,
    this.channels = defaultChannels,
  });

  @override
  State<DonateScreen> createState() => _DonateScreenState();
}

class _DonateScreenState extends LasyRenderingState<DonateScreen> {
  static const double _kWideBreakpoint = 740.0;

  int _selectedIndex = 0;
  bool _copied = false;
  Timer? _copiedResetTimer;

  DonateChannel get _activeChannel {
    final list = widget.channels.isEmpty
        ? DonateScreen.defaultChannels
        : widget.channels;
    final safeIndex = _selectedIndex.clamp(0, list.length - 1);
    return list[safeIndex];
  }

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  void _selectChannel(int index) {
    if (_selectedIndex == index) return;
    _copiedResetTimer?.cancel();
    setState(() {
      _selectedIndex = index;
      _copied = false;
    });
  }

  void _copyAddress(BuildContext context, DonateChannel channel) {
    final tcontext = Translations.of(context);
    Clipboard.setData(ClipboardData(text: channel.walletAddress));
    HapticFeedback.lightImpact();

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
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tcontext.meta.donateAddressCopied,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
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

  Future<void> _showEnlargedQrDialog(
    BuildContext context,
    DonateChannel channel,
  ) async {
    final tcontext = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    final border = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);
    final onSurface = theme.colorScheme.onSurface;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: isDark ? 0.72 : 0.52),
      builder: (dialogContext) {
        final screenWidth = MediaQuery.sizeOf(dialogContext).width;
        final qrSize = (screenWidth - 112).clamp(200.0, 268.0);

        return Dialog(
          backgroundColor: surface,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _buildNetworkPill(channel, isDark),
                      const Spacer(),
                      IconButton(
                        key: const Key('donate_qr_dialog_close'),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        style: IconButton.styleFrom(
                          foregroundColor: onSurface.withValues(alpha: 0.65),
                          backgroundColor: onSurface.withValues(alpha: 0.06),
                          minimumSize: const Size(34, 34),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.28 : 0.06,
                          ),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        channel.qrAssetPath,
                        width: qrSize,
                        height: qrSize,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? ThemeDefine.kColorDarkInner
                          : ThemeDefine.kColorLightBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border),
                    ),
                    child: SelectableText(
                      channel.walletAddress,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.45,
                        fontFamily: 'monospace',
                        letterSpacing: 0.2,
                        color: onSurface.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton.icon(
                      onPressed: () {
                        _copyAddress(context, channel);
                        Navigator.of(dialogContext).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: ThemeDefine.kColorBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: Text(
                        tcontext.meta.copyAddressBtn,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tcontext = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final channel = _activeChannel;

    final cardBg = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    final stageBg = isDark
        ? ThemeDefine.kColorDarkInner
        : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);

    return Scaffold(
      appBar: WmimoAppBar(title: tcontext.meta.donate),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _kWideBreakpoint;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 28 : 16,
                vertical: isWide ? 24 : 14,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - (isWide ? 48 : 28))
                      .clamp(0.0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 840 : 480,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.channels.length > 1) ...[
                          _buildChannelSelector(isDark, borderColor),
                          const SizedBox(height: 14),
                        ],
                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor, width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.24 : 0.045,
                                ),
                                blurRadius: isDark ? 24 : 28,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(19),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Subtle cyan-to-emerald accent hairline
                                Container(
                                  height: 2.5,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        ThemeDefine.kColorBlue,
                                        channel.accentColor,
                                      ],
                                    ),
                                  ),
                                ),
                                if (isWide)
                                  _buildWideLayout(
                                    context,
                                    channel: channel,
                                    isDark: isDark,
                                    stageBg: stageBg,
                                    borderColor: borderColor,
                                  )
                                else
                                  _buildCompactLayout(
                                    context,
                                    channel: channel,
                                    isDark: isDark,
                                    stageBg: stageBg,
                                    borderColor: borderColor,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWideLayout(
    BuildContext context, {
    required DonateChannel channel,
    required bool isDark,
    required Color stageBg,
    required Color borderColor,
  }) {
    return IntrinsicHeight(
      key: const Key('donate_wide_layout'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 11,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, channel, isDark),
                  const SizedBox(height: 18),
                  _buildThankYouText(context),
                  const SizedBox(height: 24),
                  _buildSpecPanel(
                    context,
                    channel: channel,
                    isDark: isDark,
                    stageBg: stageBg,
                    borderColor: borderColor,
                  ),
                  const Spacer(),
                  const SizedBox(height: 20),
                  _buildTipBanner(context, isDark),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: borderColor),
          Expanded(
            flex: 10,
            child: Container(
              color: stageBg,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildQrStage(
                    context,
                    channel: channel,
                    isDark: isDark,
                    qrSize: 192,
                  ),
                  const SizedBox(height: 20),
                  _buildAddressCard(
                    context,
                    channel: channel,
                    isDark: isDark,
                    backgroundColor: isDark
                        ? ThemeDefine.kColorDarkCard
                        : Colors.white,
                    borderColor: borderColor,
                  ),
                  const SizedBox(height: 14),
                  _buildCopyButton(context, channel),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout(
    BuildContext context, {
    required DonateChannel channel,
    required bool isDark,
    required Color stageBg,
    required Color borderColor,
  }) {
    return Padding(
      key: const Key('donate_compact_layout'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, channel, isDark),
          const SizedBox(height: 12),
          _buildThankYouText(context),
          const SizedBox(height: 16),
          _buildSpecPanel(
            context,
            channel: channel,
            isDark: isDark,
            stageBg: stageBg,
            borderColor: borderColor,
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: stageBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: _buildQrStage(
              context,
              channel: channel,
              isDark: isDark,
              qrSize: 176,
            ),
          ),
          const SizedBox(height: 16),
          _buildAddressCard(
            context,
            channel: channel,
            isDark: isDark,
            backgroundColor: stageBg,
            borderColor: borderColor,
          ),
          const SizedBox(height: 12),
          _buildCopyButton(context, channel),
          const SizedBox(height: 14),
          _buildTipBanner(context, isDark),
        ],
      ),
    );
  }

  Widget _buildChannelSelector(bool isDark, Color borderColor) {
    final bg = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.channels.length, (index) {
            final item = widget.channels[index];
            final selected = index == _selectedIndex;
            return Padding(
              padding: EdgeInsets.only(
                right: index == widget.channels.length - 1 ? 0 : 4,
              ),
              child: InkWell(
                onTap: () => _selectChannel(index),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: ThemeDefine.durationState,
                  curve: ThemeDefine.kCurveStandard,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? ThemeDefine.kColorBlue.withValues(
                            alpha: isDark ? 0.18 : 0.12,
                          )
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.badgeLabel,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? ThemeDefine.kColorBlue
                          : Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    DonateChannel channel,
    bool isDark,
  ) {
    final tcontext = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: ThemeDefine.kColorBlue.withValues(
              alpha: isDark ? 0.16 : 0.10,
            ),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: ThemeDefine.kColorBlue.withValues(
                alpha: isDark ? 0.30 : 0.22,
              ),
            ),
          ),
          child: const Icon(
            Icons.volunteer_activism_rounded,
            color: ThemeDefine.kColorBlue,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tcontext.meta.donateTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 4),
              _buildNetworkPill(channel, isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNetworkPill(DonateChannel channel, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: channel.accentColor.withValues(alpha: isDark ? 0.15 : 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: channel.accentColor.withValues(alpha: isDark ? 0.30 : 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: channel.accentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            channel.badgeLabel,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: isDark
                  ? const Color(0xFF34D399)
                  : const Color(0xFF047857),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThankYouText(BuildContext context) {
    final tcontext = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Text(
      tcontext.meta.donateThankYou,
      style: TextStyle(
        fontSize: 13.5,
        height: 1.6,
        color: onSurface.withValues(alpha: 0.72),
      ),
    );
  }

  Widget _buildSpecPanel(
    BuildContext context, {
    required DonateChannel channel,
    required bool isDark,
    required Color stageBg,
    required Color borderColor,
  }) {
    final tcontext = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      decoration: BoxDecoration(
        color: stageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tcontext.meta.tokenCurrency,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: onSurface.withValues(alpha: 0.48),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: channel.accentColor.withValues(
                              alpha: isDark ? 0.20 : 0.14,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.currency_exchange_rounded,
                            size: 12,
                            color: isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF059669),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          channel.currency,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            color: onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      channel.currencyName,
                      style: TextStyle(
                        fontSize: 11,
                        color: onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: borderColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tcontext.meta.networkChain,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: onSurface.withValues(alpha: 0.48),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: ThemeDefine.kColorBlue.withValues(
                              alpha: isDark ? 0.20 : 0.12,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.hub_rounded,
                            size: 12,
                            color: ThemeDefine.kColorBlue,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          channel.networkName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            color: onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mainnet',
                      style: TextStyle(
                        fontSize: 11,
                        color: onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrStage(
    BuildContext context, {
    required DonateChannel channel,
    required bool isDark,
    required double qrSize,
  }) {
    final tcontext = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Semantics(
            button: true,
            label: tcontext.meta.tapQrToEnlarge,
            child: GestureDetector(
              key: const Key('donate_qr_stage'),
              onTap: () => _showEnlargedQrDialog(context, channel),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.14)
                        : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.28 : 0.06,
                      ),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    channel.qrAssetPath,
                    width: qrSize,
                    height: qrSize,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.zoom_in_rounded,
              size: 14,
              color: onSurface.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 5),
            Text(
              tcontext.meta.tapQrToEnlarge,
              style: TextStyle(
                fontSize: 11.5,
                color: onSurface.withValues(alpha: 0.50),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressCard(
    BuildContext context, {
    required DonateChannel channel,
    required bool isDark,
    required Color backgroundColor,
    required Color borderColor,
  }) {
    final tcontext = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const Key('donate_address_box'),
        onTap: () => _copyAddress(context, channel),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _copied
                  ? ThemeDefine.kColorGreenBright.withValues(alpha: 0.55)
                  : borderColor,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tcontext.meta.depositAddress,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: onSurface.withValues(alpha: 0.52),
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: ThemeDefine.durationState,
                    child: _copied
                        ? Row(
                            key: const ValueKey('copied_hint'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: ThemeDefine.kColorGreenBright,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                tcontext.meta.copySuccess,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: ThemeDefine.kColorGreenBright,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            key: const ValueKey('copy_hint'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.copy_rounded,
                                size: 12.5,
                                color: ThemeDefine.kColorBlue.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tcontext.meta.clickToCopy,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: ThemeDefine.kColorBlue,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                channel.walletAddress,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.48,
                  fontFamily: 'monospace',
                  letterSpacing: 0.2,
                  color: onSurface.withValues(alpha: 0.9),
                ),
                onTap: () => _copyAddress(context, channel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCopyButton(BuildContext context, DonateChannel channel) {
    final tcontext = Translations.of(context);

    return SizedBox(
      width: double.infinity,
      height: 44,
      child: AnimatedContainer(
        duration: ThemeDefine.durationState,
        curve: ThemeDefine.kCurveStandard,
        decoration: BoxDecoration(
          color: _copied
              ? ThemeDefine.kColorGreenBright
              : ThemeDefine.kColorBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('donate_copy_button'),
            onTap: () => _copyAddress(context, channel),
            borderRadius: BorderRadius.circular(12),
            child: Center(
              child: AnimatedSwitcher(
                duration: ThemeDefine.durationState,
                child: _copied
                    ? Row(
                        key: const ValueKey('btn_copied'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            tcontext.meta.copySuccess,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        key: const ValueKey('btn_copy'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.copy_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            tcontext.meta.copyAddressBtn,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipBanner(BuildContext context, bool isDark) {
    final tcontext = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.22 : 0.16),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 15,
              color: ThemeDefine.kColorBlue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tcontext.meta.donateTip,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.5,
                color: onSurface.withValues(alpha: 0.70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
