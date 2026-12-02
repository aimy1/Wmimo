import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/donate_screen.dart';

void main() {
  setUpAll(() async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
  });

  Widget buildTestApp({
    required Size size,
    Brightness brightness = Brightness.dark,
    List<DonateChannel> channels = DonateScreen.defaultChannels,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        theme: ThemeData(brightness: brightness, useMaterial3: true),
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: DonateScreen(channels: channels),
        ),
      ),
    );
  }

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  }

  testWidgets('renders wide two-column layout on desktop viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildTestApp(size: const Size(1024, 720), brightness: Brightness.dark),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('donate_wide_layout')), findsOneWidget);
    expect(find.byKey(const Key('donate_compact_layout')), findsNothing);
    expect(find.text('USDT · APTOS'), findsOneWidget);
    expect(
      find.text(DonateScreen.defaultChannels.first.walletAddress),
      findsOneWidget,
    );
    await disposeScreen(tester);
  });

  testWidgets('renders compact single-column layout on mobile viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildTestApp(size: const Size(390, 844), brightness: Brightness.light),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('donate_compact_layout')), findsOneWidget);
    expect(find.byKey(const Key('donate_wide_layout')), findsNothing);
    expect(find.text('USDT · APTOS'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('copy button copies address and shows copied state', (
    tester,
  ) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildTestApp(size: const Size(1024, 720)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('donate_copy_button')));
    await tester.pump();

    expect(copiedText, DonateScreen.defaultChannels.first.walletAddress);
    expect(find.byKey(const ValueKey('btn_copied')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    expect(find.byKey(const ValueKey('btn_copy')), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('tapping QR stage opens enlarged QR preview dialog', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildTestApp(size: const Size(1024, 720)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('donate_qr_stage')));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byKey(const Key('donate_qr_dialog_close')), findsOneWidget);

    await tester.tap(find.byKey(const Key('donate_qr_dialog_close')));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    await disposeScreen(tester);
  });

  testWidgets('multi-channel configuration renders selector and switches', (
    tester,
  ) async {
    const customChannels = [
      DonateChannel(
        id: 'usdt_aptos',
        currency: 'USDT',
        currencyName: 'Tether USD',
        networkName: 'APTOS',
        walletAddress: '0xaptos_test_address',
        qrAssetPath: 'assets/images/donate_qr.png',
      ),
      DonateChannel(
        id: 'usdt_trc20',
        currency: 'USDT',
        currencyName: 'Tether USD',
        networkName: 'TRC20',
        walletAddress: 'T_trc20_test_address',
        qrAssetPath: 'assets/images/donate_qr.png',
      ),
    ];

    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildTestApp(size: const Size(1024, 720), channels: customChannels),
    );
    await tester.pumpAndSettle();

    expect(find.text('0xaptos_test_address'), findsOneWidget);
    await tester.tap(find.text('USDT · TRC20'));
    await tester.pumpAndSettle();

    expect(find.text('T_trc20_test_address'), findsOneWidget);
    await disposeScreen(tester);
  });
}
