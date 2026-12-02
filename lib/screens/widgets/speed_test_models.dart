import 'dart:math';
import 'package:flutter/material.dart';
import 'package:wmimo/i18n/strings.g.dart';

enum SpeedTestPhase {
  idle,
  ping,
  download,
  upload,
  completed,
  stopped,
}

class SpeedTestServer {
  final String id;
  final String name;
  final String region;
  final String regionEn;
  final String icon;
  final List<String> pingUrls;
  final String downloadUrl;
  final String uploadUrl;

  const SpeedTestServer({
    required this.id,
    required this.name,
    required this.region,
    this.regionEn = '',
    required this.icon,
    required this.pingUrls,
    required this.downloadUrl,
    required this.uploadUrl,
  });

  String getDisplayRegion(bool isZh, [Translations? t]) {
    if (t != null) {
      switch (id) {
        case 'cloudflare':
          return t.SpeedTestScreen.serverRegionCloudflare;
        case 'fast':
          return t.SpeedTestScreen.serverRegionFast;
        case 'apple':
          return t.SpeedTestScreen.serverRegionApple;
        case 'cachefly':
          return t.SpeedTestScreen.serverRegionCachefly;
      }
    }
    return isZh || regionEn.isEmpty ? region : regionEn;
  }

  static const List<SpeedTestServer> presets = [
    SpeedTestServer(
      id: 'cloudflare',
      name: 'Cloudflare Anycast',
      region: '全球边缘加速 (Anycast)',
      regionEn: 'Global Anycast CDN',
      icon: '⚡',
      pingUrls: [
        'https://speed.cloudflare.com/__down?bytes=0',
        'https://cp.cloudflare.com/generate_204',
        'https://1.1.1.1/cdn-cgi/trace',
      ],
      downloadUrl: 'https://speed.cloudflare.com/__down?bytes=25000000',
      uploadUrl: 'https://speed.cloudflare.com/__up',
    ),
    SpeedTestServer(
      id: 'fast',
      name: 'Fast.com / Netflix',
      region: '流媒体专属加速骨干',
      regionEn: 'Media Streaming Backbone',
      icon: '🎬',
      pingUrls: [
        'https://api.fast.com/netflix/speedtest/v2',
        'https://speed.cloudflare.com/__down?bytes=0',
      ],
      downloadUrl: 'https://ipv4-c001-sjc001-ix.1.oca.nflxvideo.net/speedtest?size=25000000',
      uploadUrl: 'https://speed.cloudflare.com/__up',
    ),
    SpeedTestServer(
      id: 'apple',
      name: 'Apple / Akamai CDN',
      region: '全球高可用边缘节点',
      regionEn: 'Apple / Akamai Edge CDN',
      icon: '🍎',
      pingUrls: [
        'https://captive.apple.com/hotspot-detect.html',
        'https://speed.cloudflare.com/__down?bytes=0',
      ],
      downloadUrl: 'https://speed.cloudflare.com/__down?bytes=25000000',
      uploadUrl: 'https://speed.cloudflare.com/__up',
    ),
    SpeedTestServer(
      id: 'cachefly',
      name: 'CacheFly CDN',
      region: '国际骨干 CDN 节点',
      regionEn: 'Global Backbone CDN',
      icon: '🚀',
      pingUrls: [
        'https://testfile.cachefly.net/10mb.test',
        'https://speed.cloudflare.com/__down?bytes=0',
      ],
      downloadUrl: 'https://testfile.cachefly.net/100mb.test',
      uploadUrl: 'https://speed.cloudflare.com/__up',
    ),
  ];
}

class NetworkGrade {
  final String gameGrade;
  final String gameDesc;
  final Color gameColor;
  final String streamGrade;
  final String streamDesc;
  final Color streamColor;
  final String meetingGrade;
  final String meetingDesc;
  final Color meetingColor;

  const NetworkGrade({
    required this.gameGrade,
    required this.gameDesc,
    required this.gameColor,
    required this.streamGrade,
    required this.streamDesc,
    required this.streamColor,
    required this.meetingGrade,
    required this.meetingDesc,
    required this.meetingColor,
  });

  factory NetworkGrade.calculate({
    required double ping,
    required double jitter,
    required double download,
    required double upload,
    bool isZh = true,
    Translations? t,
  }) {
    final st = t?.SpeedTestScreen;
    String gGrade;
    String gDesc;
    Color gColor;
    if (ping > 0 && ping <= 45 && jitter <= 10) {
      gGrade = st?.gradeS ?? (isZh ? 'S 级' : 'S Tier');
      gDesc = st?.gradeSDesc ?? (isZh ? '职业电竞级 / 极速丝滑' : 'Pro Esports / Ultra Smooth');
      gColor = const Color(0xFF10B981);
    } else if (ping > 0 && ping <= 85 && jitter <= 20) {
      gGrade = st?.gradeA ?? (isZh ? 'A 级' : 'A Tier');
      gDesc = st?.gradeADesc ?? (isZh ? '稳定顺畅 / 主流竞技无压力' : 'Stable & Smooth / Flawless');
      gColor = const Color(0xFF00E5FF);
    } else if (ping > 0 && ping <= 160) {
      gGrade = st?.gradeB ?? (isZh ? 'B 级' : 'B Tier');
      gDesc = st?.gradeBDesc ?? (isZh ? '略有延迟 / 轻度休闲可用' : 'Minor Latency / Casual Gaming');
      gColor = const Color(0xFFF59E0B);
    } else {
      gGrade = st?.gradeC ?? (isZh ? 'C 级' : 'C Tier');
      gDesc = st?.gradeCDesc ?? (isZh ? '延迟偏高 / 建议切换优质节点' : 'High Latency / Better Node Needed');
      gColor = const Color(0xFFEF4444);
    }

    String sGrade;
    String sDesc;
    Color sColor;
    if (download >= 80) {
      sGrade = st?.stream8k ?? (isZh ? '8K 超清' : '8K Ultra HD');
      sDesc = st?.stream8kDesc ?? (isZh ? '极速秒开 / 蓝光无损画质' : 'Instant Load / Lossless Quality');
      sColor = const Color(0xFF8B5CF6);
    } else if (download >= 30) {
      sGrade = st?.stream4k ?? (isZh ? '4K 臻彩' : '4K UHD');
      sDesc = st?.stream4kDesc ?? (isZh ? '秒播无阻 / 杜比视界' : 'Smooth Playback / Dolby Vision');
      sColor = const Color(0xFF00E5FF);
    } else if (download >= 12) {
      sGrade = '1080P';
      sDesc = st?.stream1080pDesc ?? (isZh ? '高清流畅 / 无缝播放' : 'Full HD / Seamless Playback');
      sColor = const Color(0xFF10B981);
    } else {
      sGrade = st?.streamSd ?? (isZh ? '标清' : 'SD');
      sDesc = st?.streamSdDesc ?? (isZh ? '轻微缓冲 / 适合基础网页' : 'Minor Buffering / Basic Web');
      sColor = const Color(0xFFF59E0B);
    }

    String mGrade;
    String mDesc;
    Color mColor;
    if (upload >= 20 && jitter <= 15) {
      mGrade = st?.meetingExcellent ?? (isZh ? '极佳' : 'Excellent');
      mDesc = st?.meetingExcellentDesc ?? (isZh ? '高清多方视讯 / 桌面演示无延迟' : 'HD Video Calling / Zero Lag');
      mColor = const Color(0xFF10B981);
    } else if (upload >= 6 && jitter <= 30) {
      mGrade = st?.meetingGood ?? (isZh ? '良好' : 'Good');
      mDesc = st?.meetingGoodDesc ?? (isZh ? '日常语音视频清晰连贯' : 'Clear & Consistent Voice/Video');
      mColor = const Color(0xFF00E5FF);
    } else {
      mGrade = st?.meetingFair ?? (isZh ? '一般' : 'Fair');
      mDesc = st?.meetingFairDesc ?? (isZh ? '上行较慢 / 建议优先音频' : 'Slow Upload / Audio Preferred');
      mColor = const Color(0xFFF59E0B);
    }

    return NetworkGrade(
      gameGrade: gGrade,
      gameDesc: gDesc,
      gameColor: gColor,
      streamGrade: sGrade,
      streamDesc: sDesc,
      streamColor: sColor,
      meetingGrade: mGrade,
      meetingDesc: mDesc,
      meetingColor: mColor,
    );
  }
}

class SpeedTestRecord {
  final DateTime time;
  final String nodeName;
  final double ping;
  final double jitter;
  final double downloadSpeed;
  final double uploadSpeed;
  final bool isProxy;
  final String serverName;

  SpeedTestRecord({
    required this.time,
    required this.nodeName,
    required this.ping,
    required this.jitter,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.isProxy,
    this.serverName = 'Cloudflare',
  });

  Map<String, dynamic> toJson() => {
    'time': time.millisecondsSinceEpoch,
    'nodeName': nodeName,
    'ping': ping,
    'jitter': jitter,
    'downloadSpeed': downloadSpeed,
    'uploadSpeed': uploadSpeed,
    'isProxy': isProxy,
    'serverName': serverName,
  };

  factory SpeedTestRecord.fromJson(Map<String, dynamic> map) {
    return SpeedTestRecord(
      time: DateTime.fromMillisecondsSinceEpoch(
        map['time'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
      nodeName: map['nodeName'] as String? ?? '',
      ping: (map['ping'] as num?)?.toDouble() ?? 0.0,
      jitter: (map['jitter'] as num?)?.toDouble() ?? 0.0,
      downloadSpeed: (map['downloadSpeed'] as num?)?.toDouble() ?? 0.0,
      uploadSpeed: (map['uploadSpeed'] as num?)?.toDouble() ?? 0.0,
      isProxy: map['isProxy'] as bool? ?? true,
      serverName: map['serverName'] as String? ?? 'Cloudflare',
    );
  }
}

/// Uniformly-spaced major dial stops (in Mbps) across the 270° gauge arc.
///
/// Using equal angular intervals (`1 / 8` per segment) keeps the dial balanced
/// left-to-right (with `50` Mbps centered at 12 o'clock) and lets minor ticks
/// subdivide every segment cleanly without colliding with major ticks.
const List<({double value, String label})> kSpeedtestDialTicks = [
  (value: 0.0, label: '0'),
  (value: 1.0, label: '1'),
  (value: 5.0, label: '5'),
  (value: 10.0, label: '10'),
  (value: 50.0, label: '50'),
  (value: 100.0, label: '100'),
  (value: 250.0, label: '250'),
  (value: 500.0, label: '500'),
  (value: 1000.0, label: '1G'),
];

/// Piecewise linear mapping from speed (Mbps) to normalized dial progress `[0, 1]`,
/// aligned strictly to [kSpeedtestDialTicks].
double speedToProgress(double speed) {
  if (speed <= 0) return 0.0;
  final lastIndex = kSpeedtestDialTicks.length - 1;
  if (speed >= kSpeedtestDialTicks[lastIndex].value) return 1.0;

  final segmentSpan = 1.0 / lastIndex;
  for (int i = 0; i < lastIndex; i++) {
    final low = kSpeedtestDialTicks[i].value;
    final high = kSpeedtestDialTicks[i + 1].value;
    if (speed <= high) {
      final localT = (speed - low) / (high - low);
      return i * segmentSpan + localT * segmentSpan;
    }
  }
  return 1.0;
}

/// The Authentic Speedtest Dial & Needle Painter
class SpeedtestDialPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isDark;
  final SpeedTestPhase phase;

  SpeedtestDialPainter({
    required this.progress,
    required this.color,
    required this.isDark,
    required this.phase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 14;
    const startAngle = 135.0 * (pi / 180.0);
    const sweepTotalAngle = 270.0 * (pi / 180.0);
    final clampedProgress = progress.clamp(0.0, 1.0);
    final hasActiveProgress = clampedProgress > 0.005;

    final baseInk = isDark ? Colors.white : Colors.black;

    // 1. Background Track Arc
    final bgPaint = Paint()
      ..color = baseInk.withValues(alpha: isDark ? 0.10 : 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotalAngle,
      false,
      bgPaint,
    );

    // 2. Active Filled Arc (with subtle glow)
    final activeAngle = sweepTotalAngle * clampedProgress;
    if (hasActiveProgress && activeAngle > 0.005) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: isDark ? 0.30 : 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeAngle,
        false,
        glowPaint,
      );

      final activeArcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeAngle,
        false,
        activeArcPaint,
      );
    }

    // 3. Minor Ticks — strictly aligned inside each major segment (no overlap with major ticks)
    final majorCount = kSpeedtestDialTicks.length;
    final segmentCount = majorCount - 1;
    const subDivisionsPerSegment = 5;

    final minorInactivePaint = Paint()
      ..color = baseInk.withValues(alpha: isDark ? 0.18 : 0.14)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final minorActivePaint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.78 : 0.72)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    for (int seg = 0; seg < segmentCount; seg++) {
      for (int sub = 1; sub < subDivisionsPerSegment; sub++) {
        final fraction = (seg + sub / subDivisionsPerSegment) / segmentCount;
        final angle = startAngle + sweepTotalAngle * fraction;
        final isReached = hasActiveProgress && fraction <= clampedProgress;

        final innerR = radius - 10.0;
        final outerR = radius - 5.5;

        final p1 = Offset(
          center.dx + innerR * cos(angle),
          center.dy + innerR * sin(angle),
        );
        final p2 = Offset(
          center.dx + outerR * cos(angle),
          center.dy + outerR * sin(angle),
        );
        canvas.drawLine(
          p1,
          p2,
          isReached ? minorActivePaint : minorInactivePaint,
        );
      }
    }

    // 4. Major Radial Ticks & Crisp Tabular Labels
    final majorInactivePaint = Paint()
      ..color = baseInk.withValues(alpha: isDark ? 0.42 : 0.34)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final majorActivePaint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < majorCount; i++) {
      final tick = kSpeedtestDialTicks[i];
      final fraction = i / segmentCount;
      final angle = startAngle + sweepTotalAngle * fraction;
      final isReached =
          hasActiveProgress && fraction <= clampedProgress + 0.0001;

      final innerR = radius - 15.0;
      final outerR = radius - 5.5;

      final p1 = Offset(
        center.dx + innerR * cos(angle),
        center.dy + innerR * sin(angle),
      );
      final p2 = Offset(
        center.dx + outerR * cos(angle),
        center.dy + outerR * sin(angle),
      );
      canvas.drawLine(
        p1,
        p2,
        isReached ? majorActivePaint : majorInactivePaint,
      );

      final textSpan = TextSpan(
        text: tick.label,
        style: TextStyle(
          color: isReached
              ? (isDark ? color.withValues(alpha: 0.95) : color)
              : baseInk.withValues(alpha: isDark ? 0.60 : 0.54),
          fontSize: 10.5,
          fontWeight: isReached ? FontWeight.w700 : FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final textR = radius - 28.5;
      final textX = center.dx + textR * cos(angle) - textPainter.width / 2;
      final textY = center.dy + textR * sin(angle) - textPainter.height / 2;
      textPainter.paint(canvas, Offset(textX, textY));
    }

    // 5. The Authentic Speedtest Needle (clears the inner label ring cleanly)
    final needleAngle = startAngle + sweepTotalAngle * clampedProgress;
    final needleLength = radius - 38.0;

    final needleTip = Offset(
      center.dx + needleLength * cos(needleAngle),
      center.dy + needleLength * sin(needleAngle),
    );

    final perpAngle = needleAngle + pi / 2;
    const baseWidth = 3.2;

    final pLeft = Offset(
      center.dx + baseWidth * cos(perpAngle),
      center.dy + baseWidth * sin(perpAngle),
    );
    final pRight = Offset(
      center.dx - baseWidth * cos(perpAngle),
      center.dy - baseWidth * sin(perpAngle),
    );

    // Counterweight tail
    const tailLength = 12.0;
    final tailPoint = Offset(
      center.dx - tailLength * cos(needleAngle),
      center.dy - tailLength * sin(needleAngle),
    );

    final needlePath = Path()
      ..moveTo(needleTip.dx, needleTip.dy)
      ..lineTo(pLeft.dx, pLeft.dy)
      ..lineTo(tailPoint.dx, tailPoint.dy)
      ..lineTo(pRight.dx, pRight.dy)
      ..close();

    final needlePaint = Paint()
      ..color = hasActiveProgress
          ? color
          : (isDark ? Colors.white70 : Colors.black45)
      ..style = PaintingStyle.fill;
    canvas.drawPath(needlePath, needlePaint);

    // 6. Center Hub Disc
    final hubOuterPaint = Paint()
      ..color = isDark ? const Color(0xFF262629) : const Color(0xFFF1F5F9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 9, hubOuterPaint);

    final hubBorderPaint = Paint()
      ..color = baseInk.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, 9, hubBorderPaint);

    final hubCenterPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3.5, hubCenterPaint);
  }

  @override
  bool shouldRepaint(covariant SpeedtestDialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.isDark != isDark ||
        oldDelegate.phase != phase;
  }
}

class SpeedChartPainter extends CustomPainter {
  final List<double> downloadSamples;
  final List<double> uploadSamples;
  final bool isDark;

  SpeedChartPainter({
    required this.downloadSamples,
    required this.uploadSamples,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08)
      ..strokeWidth = 0.8;

    for (final ratio in [0.25, 0.5, 0.75, 1.0]) {
      final y = size.height * ratio;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    double maxVal = 10.0;
    for (final v in downloadSamples) {
      if (v > maxVal) maxVal = v;
    }
    for (final v in uploadSamples) {
      if (v > maxVal) maxVal = v;
    }

    _drawSeries(canvas, size, downloadSamples, maxVal, const Color(0xFF00E5FF));
    _drawSeries(canvas, size, uploadSamples, maxVal, const Color(0xFF8B5CF6));
  }

  void _drawSeries(
    Canvas canvas,
    Size size,
    List<double> samples,
    double maxVal,
    Color color,
  ) {
    if (samples.length < 2) return;

    final path = Path();
    final fillPath = Path();
    final stepX = size.width / max(samples.length - 1, 1);

    for (int i = 0; i < samples.length; i++) {
      final x = i * stepX;
      final normalized = (samples[i] / maxVal).clamp(0.0, 1.0);
      final y = size.height - normalized * (size.height - 6) - 3;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo((samples.length - 1) * stepX, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.25),
          color.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant SpeedChartPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.downloadSamples.length != downloadSamples.length ||
        oldDelegate.uploadSamples.length != uploadSamples.length;
  }
}
