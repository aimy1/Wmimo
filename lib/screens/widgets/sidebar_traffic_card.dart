import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wmimo/app/clash/clash_http_api.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/theme_define.dart';

class SidebarTrafficSnapshot {
  final num uploadSpeed;
  final num downloadSpeed;
  final num uploadTotal;
  final num downloadTotal;

  const SidebarTrafficSnapshot({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.uploadTotal,
    required this.downloadTotal,
  });

  static const SidebarTrafficSnapshot zero = SidebarTrafficSnapshot(
    uploadSpeed: 0,
    downloadSpeed: 0,
    uploadTotal: 0,
    downloadTotal: 0,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SidebarTrafficSnapshot &&
        other.uploadSpeed == uploadSpeed &&
        other.downloadSpeed == downloadSpeed &&
        other.uploadTotal == uploadTotal &&
        other.downloadTotal == downloadTotal;
  }

  @override
  int get hashCode =>
      Object.hash(uploadSpeed, downloadSpeed, uploadTotal, downloadTotal);
}

class SidebarTrafficController {
  static final ValueNotifier<SidebarTrafficSnapshot> notifier =
      ValueNotifier<SidebarTrafficSnapshot>(SidebarTrafficSnapshot.zero);

  static void update({
    required num uploadSpeed,
    required num downloadSpeed,
    required num uploadTotal,
    required num downloadTotal,
  }) {
    final next = SidebarTrafficSnapshot(
      uploadSpeed: uploadSpeed,
      downloadSpeed: downloadSpeed,
      uploadTotal: uploadTotal,
      downloadTotal: downloadTotal,
    );
    if (notifier.value != next) {
      notifier.value = next;
    }
  }

  static void reset() {
    if (notifier.value != SidebarTrafficSnapshot.zero) {
      notifier.value = SidebarTrafficSnapshot.zero;
    }
  }
}

class SidebarTrafficCard extends StatelessWidget {
  final ValueListenable<SidebarTrafficSnapshot>? listenable;
  final bool isConnected;
  final VoidCallback? onTap;

  const SidebarTrafficCard({
    super.key,
    this.listenable,
    required this.isConnected,
    this.onTap,
  });

  String _formatSpeed(num bytesPerSec) {
    return '${ClashHttpApi.convertTrafficToStringDouble(bytesPerSec)}/s';
  }

  String _formatTotal(num bytes) {
    return ClashHttpApi.convertTrafficToStringDouble(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final tcontext = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;
    final cardBg = isDark
        ? ThemeDefine.kColorDarkCard
        : const Color(0xFFE2E8F0).withValues(alpha: 0.45);
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : theme.dividerColor.withValues(alpha: 0.4);

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const Key('sidebar_traffic_card'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 0.8),
            ),
            child: ValueListenableBuilder<SidebarTrafficSnapshot>(
              valueListenable: listenable ?? SidebarTrafficController.notifier,
              builder: (context, data, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      children: [
                        Icon(
                          Icons.swap_vert_rounded,
                          size: 13.5,
                          color: isConnected
                              ? ThemeDefine.kColorBlue
                              : onSurface.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            tcontext.meta.trafficStats,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: onSurface.withValues(alpha: 0.62),
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: onSurface.withValues(alpha: 0.35),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    // Real-time Upload & Download Speed
                    _buildSpeedRow(
                      context,
                      icon: Icons.arrow_upward_rounded,
                      accentColor: ThemeDefine.kColorAmber,
                      label: tcontext.meta.realtimeUpload,
                      value: _formatSpeed(data.uploadSpeed),
                      valueKey: const Key('sidebar_upload_speed'),
                    ),
                    const SizedBox(height: 5),
                    _buildSpeedRow(
                      context,
                      icon: Icons.arrow_downward_rounded,
                      accentColor: ThemeDefine.kColorBlue,
                      label: tcontext.meta.realtimeDownload,
                      value: _formatSpeed(data.downloadSpeed),
                      valueKey: const Key('sidebar_download_speed'),
                    ),
                    const SizedBox(height: 8),
                    Divider(
                      height: 1,
                      thickness: 0.8,
                      color: borderColor.withValues(alpha: isDark ? 0.7 : 0.8),
                    ),
                    const SizedBox(height: 8),
                    // Cumulative Session Totals
                    Row(
                      children: [
                        Expanded(
                          child: _buildTotalCell(
                            context,
                            icon: Icons.north_rounded,
                            accentColor: ThemeDefine.kColorAmber,
                            tooltip: tcontext.meta.sessionUpload,
                            value: _formatTotal(data.uploadTotal),
                            valueKey: const Key('sidebar_upload_total'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildTotalCell(
                            context,
                            icon: Icons.south_rounded,
                            accentColor: ThemeDefine.kColorBlue,
                            tooltip: tcontext.meta.sessionDownload,
                            value: _formatTotal(data.downloadTotal),
                            valueKey: const Key('sidebar_download_total'),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedRow(
    BuildContext context, {
    required IconData icon,
    required Color accentColor,
    required String label,
    required String value,
    required Key valueKey,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Icon(icon, size: 12, color: accentColor),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: onSurface.withValues(alpha: 0.52),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          key: valueKey,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: onSurface.withValues(alpha: 0.90),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalCell(
    BuildContext context, {
    required IconData icon,
    required Color accentColor,
    required String tooltip,
    required String value,
    required Key valueKey,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.5, color: accentColor.withValues(alpha: 0.85)),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              value,
              key: valueKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: onSurface.withValues(alpha: 0.65),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
