import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/speed_test_screen.dart';

void main() {
  group('SpeedTestServer Tests', () {
    test('Presets contain expected default servers', () {
      final presets = SpeedTestServer.presets;
      expect(presets.length, greaterThanOrEqualTo(4));

      final cf = presets.firstWhere((s) => s.id == 'cloudflare');
      expect(cf.downloadUrl, contains('speed.cloudflare.com'));
      expect(cf.pingUrls, isNotEmpty);

      final fast = presets.firstWhere((s) => s.id == 'fast');
      expect(fast.name, contains('Fast.com'));

      final apple = presets.firstWhere((s) => s.id == 'apple');
      expect(apple.name, contains('Apple'));

      final cachefly = presets.firstWhere((s) => s.id == 'cachefly');
      expect(cachefly.name, contains('CacheFly'));
    });
  });

  group('NetworkGrade Rating Tests', () {
    test('Calculates S-Grade gaming and 8K streaming accurately', () {
      final grade = NetworkGrade.calculate(
        ping: 28.0,
        jitter: 3.0,
        download: 120.0,
        upload: 35.0,
      );

      expect(grade.gameGrade, 'S 级');
      expect(grade.streamGrade, '8K 超清');
      expect(grade.meetingGrade, '极佳');
    });

    test('Calculates A-Grade gaming and 4K streaming accurately', () {
      final grade = NetworkGrade.calculate(
        ping: 65.0,
        jitter: 12.0,
        download: 45.0,
        upload: 15.0,
      );

      expect(grade.gameGrade, 'A 级');
      expect(grade.streamGrade, '4K 臻彩');
      expect(grade.meetingGrade, '良好');
    });

    test('Calculates C-Grade gaming and standard streaming for degraded network', () {
      final grade = NetworkGrade.calculate(
        ping: 250.0,
        jitter: 50.0,
        download: 8.0,
        upload: 2.0,
      );

      expect(grade.gameGrade, 'C 级');
      expect(grade.streamGrade, '标清');
      expect(grade.meetingGrade, '一般');
    });
  });

  group('SpeedTestRecord Serialization Tests', () {
    test('Serializes to and deserializes from JSON with serverName intact', () {
      final now = DateTime.now();
      final record = SpeedTestRecord(
        time: now,
        nodeName: 'HK IPLC 01',
        ping: 32.5,
        jitter: 4.1,
        downloadSpeed: 156.8,
        uploadSpeed: 42.0,
        isProxy: true,
        serverName: 'Cloudflare Anycast',
      );

      final json = record.toJson();
      expect(json['nodeName'], 'HK IPLC 01');
      expect(json['serverName'], 'Cloudflare Anycast');
      expect(json['downloadSpeed'], 156.8);

      final restored = SpeedTestRecord.fromJson(json);
      expect(restored.nodeName, record.nodeName);
      expect(restored.serverName, record.serverName);
      expect(restored.ping, record.ping);
      expect(restored.jitter, record.jitter);
      expect(restored.downloadSpeed, record.downloadSpeed);
      expect(restored.uploadSpeed, record.uploadSpeed);
      expect(restored.isProxy, record.isProxy);
    });
  });

  group('SpeedTestEngine & Widget Tests', () {
    setUp(() async {
      await LocaleSettings.setLocale(AppLocale.zhCn);
    });

    test('computePingAndJitter discards cold handshake sample when computing steady stats', () {
      final single = SpeedTestScreen.computePingAndJitter([85.0]);
      expect(single.avg, 85.0);
      expect(single.jitter, 0.0);

      // Cold sample 180ms should be ignored; steady [40, 50, 44] -> avg 44.67, jitter (10+6)/2 = 8
      final multi = SpeedTestScreen.computePingAndJitter([180.0, 40.0, 50.0, 44.0]);
      expect(multi.avg, closeTo(44.666, 0.01));
      expect(multi.jitter, closeTo(8.0, 0.01));
    });

    testWidgets('SpeedTestScreen settles cleanly when idle without 120Hz perpetual rebuilds', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        TranslationProvider(
          child: const MaterialApp(
            home: SpeedTestScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 50),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 2),
      );

      final zh = AppLocale.zhCn.buildSync();
      expect(find.text(zh.SpeedTestScreen.title), findsOneWidget);
      expect(find.text(zh.SpeedTestScreen.startTest), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    });
  });

  group('SpeedtestDial Scale & Painter Tests', () {
    test('speedToProgress aligns major stops uniformly across [0, 1]', () {
      expect(speedToProgress(-10), 0.0);
      expect(speedToProgress(0), 0.0);
      expect(speedToProgress(1500), 1.0);

      final segmentCount = kSpeedtestDialTicks.length - 1;
      for (int i = 0; i < kSpeedtestDialTicks.length; i++) {
        final expected = i / segmentCount;
        expect(
          speedToProgress(kSpeedtestDialTicks[i].value),
          closeTo(expected, 1e-9),
          reason: 'Tick ${kSpeedtestDialTicks[i].label} should map to $expected',
        );
      }

      // 50 Mbps sits at exact 12 o'clock midpoint (0.5); 30 Mbps sits halfway between 10 (0.375) and 50 (0.5)
      expect(speedToProgress(50.0), closeTo(0.5, 1e-9));
      expect(speedToProgress(30.0), closeTo(0.4375, 1e-9));
    });

    testWidgets('SpeedtestDialPainter renders cleanly in light and dark modes', (tester) async {
      for (final isDark in [false, true]) {
        for (final p in [0.0, 0.5, 1.0, 1.2]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 270,
                    height: 270,
                    child: CustomPaint(
                      painter: SpeedtestDialPainter(
                        progress: p,
                        color: const Color(0xFF00BCDF),
                        isDark: isDark,
                        phase: p > 0 ? SpeedTestPhase.download : SpeedTestPhase.idle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
        }
      }
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
