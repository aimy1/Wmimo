import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/widgets/sidebar_traffic_card.dart';

void main() {
  setUpAll(() async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
  });

  tearDown(() {
    SidebarTrafficController.reset();
  });

  Widget buildSidebarHost({
    required Widget child,
    Brightness brightness = Brightness.dark,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        theme: ThemeData(brightness: brightness, useMaterial3: true),
        home: Scaffold(
          body: SizedBox(width: 180, child: child),
        ),
      ),
    );
  }

  testWidgets('renders compact traffic card and updates live values', (
    tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      buildSidebarHost(
        child: SidebarTrafficCard(
          isConnected: true,
          onTap: () => tapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sidebar_traffic_card')), findsOneWidget);
    expect(find.byKey(const Key('sidebar_upload_speed')), findsOneWidget);
    expect(find.byKey(const Key('sidebar_download_speed')), findsOneWidget);
    expect(find.text('0 B/s'), findsNWidgets(2));

    SidebarTrafficController.update(
      uploadSpeed: 2048,
      downloadSpeed: 1048576,
      uploadTotal: 512 * 1024,
      downloadTotal: 10 * 1024 * 1024,
    );
    await tester.pump();

    expect(find.text('2.0 KB/s'), findsOneWidget);
    expect(find.text('1.0 MB/s'), findsOneWidget);
    expect(find.text('512.0 KB'), findsOneWidget);
    expect(find.text('10.0 MB'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sidebar_traffic_card')));
    expect(tapped, isTrue);

    SidebarTrafficController.reset();
    await tester.pump();
    expect(find.text('0 B/s'), findsNWidgets(2));
  });

  testWidgets('renders cleanly in light mode within 180px sidebar', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSidebarHost(
        brightness: Brightness.light,
        child: const SidebarTrafficCard(isConnected: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sidebar_traffic_card')), findsOneWidget);
    expect(find.text('0 B/s'), findsNWidgets(2));
  });
}
