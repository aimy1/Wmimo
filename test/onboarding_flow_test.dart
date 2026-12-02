import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/user_agreement_screen.dart';
import 'package:wmimo/screens/welcome_language_screen.dart';

void main() {
  setUpAll(() async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
  });

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  }

  Widget buildApp({
    required Size size,
    required Widget child,
    Brightness brightness = Brightness.dark,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        theme: ThemeData(brightness: brightness, useMaterial3: true),
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: child,
        ),
      ),
    );
  }

  testWidgets('desktop wide onboarding flows Step 1 -> Step 2 -> Back -> Agree', (
    tester,
  ) async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
    await tester.binding.setSurfaceSize(const Size(1100, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    AppLocale? confirmedLocale;
    bool accepted = false;

    await tester.pumpWidget(
      buildApp(
        size: const Size(1100, 760),
        child: WelcomeLanguageScreen(
          agreementLoader: (locale) async => 'Terms for ${locale.languageTag}',
          onLanguageConfirmed: (locale) async {
            confirmedLocale = locale;
          },
          onAgreementAccepted: () async {
            accepted = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onboarding_wide_layout')), findsOneWidget);
    expect(find.text('🇨🇳'), findsOneWidget);
    expect(find.text('简体中文'), findsOneWidget);

    // Switch language live to English
    await tester.tap(find.byKey(const Key('lang_option_en')));
    await tester.pumpAndSettle();
    expect(LocaleSettings.currentLocale, AppLocale.en);

    // Advance to Step 2
    await tester.tap(find.byKey(const Key('onboarding_next_button')));
    await tester.pumpAndSettle();

    expect(confirmedLocale, AppLocale.en);
    expect(find.text('Terms for en'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_agree_button')), findsOneWidget);

    // Return to Step 1 via back button
    await tester.tap(find.byKey(const Key('onboarding_back_to_language')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding_next_button')), findsOneWidget);

    // Switch back to zh-CN and advance again
    await tester.tap(find.byKey(const Key('lang_option_zh-CN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next_button')));
    await tester.pumpAndSettle();

    expect(find.text('Terms for zh-CN'), findsOneWidget);

    // Agree & Continue
    await tester.tap(find.byKey(const Key('onboarding_agree_button')));
    await tester.pumpAndSettle();
    expect(accepted, isTrue);

    await disposeScreen(tester);
  });

  testWidgets('mobile compact onboarding transitions cleanly in light mode', (
    tester,
  ) async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildApp(
        size: const Size(390, 844),
        brightness: Brightness.light,
        child: WelcomeLanguageScreen(
          agreementLoader: (_) async => 'Sample Privacy & Terms Body',
          onLanguageConfirmed: (_) async {},
          onAgreementAccepted: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onboarding_compact_layout')), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next_button')));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Sample Privacy & Terms Body'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('initialStep 1 opens directly on Privacy Agreement step', (
    tester,
  ) async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildApp(
        size: const Size(1024, 720),
        child: WelcomeLanguageScreen(
          initialStep: 1,
          agreementLoader: (_) async => 'Direct Step 2 Agreement',
          onAgreementAccepted: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Direct Step 2 Agreement'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_agree_button')), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('UserAgreementScreen viewing-only mode renders and copies text', (
    tester,
  ) async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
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

    await tester.binding.setSurfaceSize(const Size(960, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildApp(
        size: const Size(960, 720),
        child: UserAgreementScreen(
          isViewingOnly: true,
          isPrivacyPolicy: true,
          contentLoader: () async => 'Privacy Policy Content',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('user_agreement_card')), findsOneWidget);
    expect(find.text('Privacy Policy Content'), findsOneWidget);

    await tester.tap(find.byKey(const Key('user_agreement_copy_button')));
    await tester.pump();
    expect(copiedText, 'Privacy Policy Content');

    await tester.pump(const Duration(milliseconds: 2300));
    await disposeScreen(tester);
  });
}
