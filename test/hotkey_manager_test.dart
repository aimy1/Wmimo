import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wmimo/app/clash/clash_config.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/app_hotkey_manager.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/hotkey_settings_screen.dart';

void main() {
  setUpAll(() async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
  });

  setUp(() {
    SettingManager.getConfig().hotkeys.resetToDefaults();
    AppHotkeyManager.registrationStatuses.value = {};
  });

  group('HotkeyBindingSpec & SettingConfigItemHotkeys', () {
    test('normalizes modifier order and computes stable signature', () {
      final a = HotkeyBindingSpec(
        keyId: PhysicalKeyboardKey.keyK.usbHidUsage,
        modifiers: ['shift', 'control'],
      );
      final b = HotkeyBindingSpec(
        keyId: PhysicalKeyboardKey.keyK.usbHidUsage,
        modifiers: ['control', 'shift'],
      );
      expect(a, equals(b));
      expect(a.signature, b.signature);

      final roundTrip = HotkeyBindingSpec.fromJson(a.toJson());
      expect(roundTrip, equals(a));
    });

    test('SettingConfigItemHotkeys is backwards-compatible with legacy JSON', () {
      final legacy = SettingConfigItemHotkeys.fromJson({
        'enabled': true,
        'toggle_window': false,
        'toggle_proxy': true,
        'toggle_system_proxy': true,
        'cycle_proxy_mode': true,
      });
      expect(legacy.enabled, isTrue);
      expect(legacy.toggleWindow, isFalse);
      expect(legacy.toggleTun, isTrue);
      expect(legacy.customBindings, isEmpty);
    });

    test('default bindings use low-conflict modifiers per platform', () {
      final winWin = AppHotkeyManager.defaultBinding(
        HotkeyActionId.toggleWindow,
        isMacOS: false,
      );
      expect(
        AppHotkeyManager.formatBindingLabels(winWin, isMacOS: false),
        ['Ctrl', 'Alt', 'W'],
      );

      final macTun = AppHotkeyManager.defaultBinding(
        HotkeyActionId.toggleTun,
        isMacOS: true,
      );
      expect(
        AppHotkeyManager.formatBindingLabels(macTun, isMacOS: true),
        ['⌥', '⌘', 'T'],
      );
    });

    test('findConflict detects duplicate bindings across actions', () {
      final cfg = SettingConfigItemHotkeys();
      final proxyDefault = AppHotkeyManager.defaultBinding(
        HotkeyActionId.toggleProxy,
        isMacOS: false,
      );
      final conflict = AppHotkeyManager.findConflict(
        cfg,
        HotkeyActionId.toggleWindow,
        proxyDefault,
        isMacOS: false,
      );
      expect(conflict, HotkeyActionId.toggleProxy);
    });

    test('getNextProxyMode cycles Rule -> Global -> Direct -> Rule', () {
      expect(
        AppHotkeyManager.getNextProxyMode(ClashConfigsMode.rule),
        ClashConfigsMode.global,
      );
      expect(
        AppHotkeyManager.getNextProxyMode(ClashConfigsMode.global),
        ClashConfigsMode.direct,
      );
      expect(
        AppHotkeyManager.getNextProxyMode(ClashConfigsMode.direct),
        ClashConfigsMode.rule,
      );
    });
  });

  group('HotkeySettingsScreen widget tests', () {
    Widget buildScreen({Future<void> Function()? onApply}) {
      return TranslationProvider(
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
          home: HotkeySettingsScreen(onApplySettings: onApply),
        ),
      );
    }

    testWidgets('renders all 5 actions, records custom binding, clears, and resets', (
      tester,
    ) async {
      int applyCount = 0;
      await tester.binding.setSurfaceSize(const Size(960, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildScreen(onApply: () async => applyCount++),
      );
      await tester.pumpAndSettle();

      // All 5 recorder pills exist (including toggle_tun)
      for (final action in HotkeyActionId.values) {
        expect(
          find.byKey(Key('hotkey_recorder_${action.id}')),
          findsOneWidget,
        );
      }

      // Start inline recording on toggle_tun
      await tester.tap(find.byKey(const Key('hotkey_recorder_toggle_tun')));
      await tester.pumpAndSettle();
      expect(find.text('请按下组合键…'), findsOneWidget);

      // Press Ctrl + Shift + K
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(applyCount, 1);
      final updated = AppHotkeyManager.getBinding(
        SettingManager.getConfig().hotkeys,
        HotkeyActionId.toggleTun,
      );
      expect(updated.keyId, PhysicalKeyboardKey.keyK.usbHidUsage);
      expect(updated.modifiers, containsAll(['control', 'shift']));

      // Clear toggle_tun binding
      await tester.tap(find.byKey(const Key('hotkey_clear_toggle_tun')));
      await tester.pumpAndSettle();
      expect(
        AppHotkeyManager.getBinding(
          SettingManager.getConfig().hotkeys,
          HotkeyActionId.toggleTun,
        ).isEmpty,
        isTrue,
      );
      expect(find.text('未设置'), findsOneWidget);

      // Reset to defaults
      await tester.tap(find.byKey(const Key('hotkey_reset_button')));
      await tester.pumpAndSettle();
      expect(
        SettingManager.getConfig().hotkeys.customBindings,
        isEmpty,
      );
    });

    testWidgets('shows warning badge when OS registration fails', (
      tester,
    ) async {
      AppHotkeyManager.registrationStatuses.value = {
        HotkeyActionId.toggleWindow: HotkeyRegistrationStatus.failed,
      };
      await tester.binding.setSurfaceSize(const Size(960, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildScreen(onApply: () async {}));
      await tester.pumpAndSettle();

      expect(find.text('注册失败，可能已被占用'), findsOneWidget);
    });
  });
}
