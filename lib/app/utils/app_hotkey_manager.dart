// ignore_for_file: empty_catches

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:libclash_vpn_service/state.dart';
import 'package:window_manager/window_manager.dart';
import 'package:wmimo/app/clash/clash_config.dart';
import 'package:wmimo/app/local_services/vpn_service.dart';
import 'package:wmimo/app/modules/clash_setting_manager.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/log.dart';
import 'package:wmimo/app/utils/platform_utils.dart';
import 'package:wmimo/app/utils/vpn_action_handler.dart';

enum HotkeyActionId {
  toggleWindow('toggle_window'),
  toggleProxy('toggle_proxy'),
  toggleSystemProxy('toggle_system_proxy'),
  toggleTun('toggle_tun'),
  cycleProxyMode('cycle_proxy_mode');

  final String id;
  const HotkeyActionId(this.id);
}

enum HotkeyRegistrationStatus {
  registered,
  disabled,
  unbound,
  conflict,
  failed,
}

class AppHotkeyManager {
  static bool _initialized = false;
  static bool _isRecording = false;

  /// Incremented whenever a hotkey mutates system proxy, TUN, or routing mode,
  /// allowing Home UI and System Tray to refresh immediately.
  static final ValueNotifier<int> stateChangeTick = ValueNotifier<int>(0);

  /// Live OS registration status for each hotkey action.
  static final ValueNotifier<Map<HotkeyActionId, HotkeyRegistrationStatus>>
      registrationStatuses =
      ValueNotifier<Map<HotkeyActionId, HotkeyRegistrationStatus>>({});

  static void setRecording(bool recording) {
    _isRecording = recording;
  }

  /// Low-conflict default modifiers:
  /// - macOS: Cmd (meta) + Option (alt)
  /// - Windows / Linux: Ctrl + Alt
  static List<String> defaultModifierNames({bool? isMacOS}) {
    final mac = isMacOS ?? Platform.isMacOS;
    return mac ? const ['alt', 'meta'] : const ['control', 'alt'];
  }

  static HotkeyBindingSpec defaultBinding(
    HotkeyActionId action, {
    bool? isMacOS,
  }) {
    final mods = defaultModifierNames(isMacOS: isMacOS);
    final PhysicalKeyboardKey key = switch (action) {
      HotkeyActionId.toggleWindow => PhysicalKeyboardKey.keyW,
      HotkeyActionId.toggleProxy => PhysicalKeyboardKey.keyC,
      HotkeyActionId.toggleSystemProxy => PhysicalKeyboardKey.keyS,
      HotkeyActionId.toggleTun => PhysicalKeyboardKey.keyT,
      HotkeyActionId.cycleProxyMode => PhysicalKeyboardKey.keyM,
    };
    return HotkeyBindingSpec(keyId: key.usbHidUsage, modifiers: mods);
  }

  static bool isActionEnabled(
    SettingConfigItemHotkeys config,
    HotkeyActionId action,
  ) {
    return switch (action) {
      HotkeyActionId.toggleWindow => config.toggleWindow,
      HotkeyActionId.toggleProxy => config.toggleProxy,
      HotkeyActionId.toggleSystemProxy => config.toggleSystemProxy,
      HotkeyActionId.toggleTun => config.toggleTun,
      HotkeyActionId.cycleProxyMode => config.cycleProxyMode,
    };
  }

  static void setActionEnabled(
    SettingConfigItemHotkeys config,
    HotkeyActionId action,
    bool value,
  ) {
    switch (action) {
      case HotkeyActionId.toggleWindow:
        config.toggleWindow = value;
      case HotkeyActionId.toggleProxy:
        config.toggleProxy = value;
      case HotkeyActionId.toggleSystemProxy:
        config.toggleSystemProxy = value;
      case HotkeyActionId.toggleTun:
        config.toggleTun = value;
      case HotkeyActionId.cycleProxyMode:
        config.cycleProxyMode = value;
    }
  }

  static HotkeyBindingSpec getBinding(
    SettingConfigItemHotkeys config,
    HotkeyActionId action, {
    bool? isMacOS,
  }) {
    if (config.customBindings.containsKey(action.id)) {
      return config.customBindings[action.id]!;
    }
    return defaultBinding(action, isMacOS: isMacOS);
  }

  static void setBinding(
    SettingConfigItemHotkeys config,
    HotkeyActionId action,
    HotkeyBindingSpec spec,
  ) {
    config.customBindings[action.id] = spec;
  }

  static HotkeyActionId? findConflict(
    SettingConfigItemHotkeys config,
    HotkeyActionId target,
    HotkeyBindingSpec candidate, {
    bool? isMacOS,
  }) {
    if (candidate.isEmpty) return null;
    final candidateSig = candidate.signature;
    for (final other in HotkeyActionId.values) {
      if (other == target) continue;
      final otherBinding = getBinding(config, other, isMacOS: isMacOS);
      if (!otherBinding.isEmpty && otherBinding.signature == candidateSig) {
        return other;
      }
    }
    return null;
  }

  static bool isModifierKey(PhysicalKeyboardKey key) {
    return key == PhysicalKeyboardKey.controlLeft ||
        key == PhysicalKeyboardKey.controlRight ||
        key == PhysicalKeyboardKey.shiftLeft ||
        key == PhysicalKeyboardKey.shiftRight ||
        key == PhysicalKeyboardKey.altLeft ||
        key == PhysicalKeyboardKey.altRight ||
        key == PhysicalKeyboardKey.metaLeft ||
        key == PhysicalKeyboardKey.metaRight ||
        key == PhysicalKeyboardKey.capsLock;
  }

  static List<String> extractPressedModifiers(
    Set<PhysicalKeyboardKey> pressedKeys,
  ) {
    final mods = <String>[];
    if (pressedKeys.contains(PhysicalKeyboardKey.controlLeft) ||
        pressedKeys.contains(PhysicalKeyboardKey.controlRight)) {
      mods.add('control');
    }
    if (pressedKeys.contains(PhysicalKeyboardKey.altLeft) ||
        pressedKeys.contains(PhysicalKeyboardKey.altRight)) {
      mods.add('alt');
    }
    if (pressedKeys.contains(PhysicalKeyboardKey.shiftLeft) ||
        pressedKeys.contains(PhysicalKeyboardKey.shiftRight)) {
      mods.add('shift');
    }
    if (pressedKeys.contains(PhysicalKeyboardKey.metaLeft) ||
        pressedKeys.contains(PhysicalKeyboardKey.metaRight)) {
      mods.add('meta');
    }
    return HotkeyBindingSpec.normalizeModifiers(mods);
  }

  static List<HotKeyModifier> toHotKeyModifiers(List<String> modifierNames) {
    final result = <HotKeyModifier>[];
    for (final name in HotkeyBindingSpec.normalizeModifiers(modifierNames)) {
      switch (name) {
        case 'control':
          result.add(HotKeyModifier.control);
        case 'alt':
          result.add(HotKeyModifier.alt);
        case 'shift':
          result.add(HotKeyModifier.shift);
        case 'meta':
          result.add(HotKeyModifier.meta);
      }
    }
    return result;
  }

  static List<String> formatBindingLabels(
    HotkeyBindingSpec spec, {
    bool? isMacOS,
  }) {
    if (spec.isEmpty) return const [];
    final mac = isMacOS ?? Platform.isMacOS;
    final labels = <String>[];
    for (final mod in HotkeyBindingSpec.normalizeModifiers(spec.modifiers)) {
      switch (mod) {
        case 'control':
          labels.add(mac ? '⌃' : 'Ctrl');
        case 'alt':
          labels.add(mac ? '⌥' : 'Alt');
        case 'shift':
          labels.add(mac ? '⇧' : 'Shift');
        case 'meta':
          labels.add(mac ? '⌘' : 'Win');
      }
    }
    labels.add(formatPhysicalKeyLabel(PhysicalKeyboardKey(spec.keyId)));
    return labels;
  }

  static String formatPhysicalKeyLabel(PhysicalKeyboardKey key) {
    final known = _kSpecialKeyLabels[key];
    if (known != null) return known;

    final debug = key.debugName ?? '';
    if (debug.startsWith('Key ')) {
      return debug.substring(4).toUpperCase();
    }
    if (debug.startsWith('Digit ')) {
      return debug.substring(6);
    }
    if (debug.startsWith('Numpad ')) {
      return 'Num ${debug.substring(7)}';
    }
    if (debug.isNotEmpty) return debug;
    return '0x${key.usbHidUsage.toRadixString(16).toUpperCase()}';
  }

  static final Map<PhysicalKeyboardKey, String> _kSpecialKeyLabels = {
    PhysicalKeyboardKey.space: 'Space',
    PhysicalKeyboardKey.tab: 'Tab',
    PhysicalKeyboardKey.enter: 'Enter',
    PhysicalKeyboardKey.arrowUp: '↑',
    PhysicalKeyboardKey.arrowDown: '↓',
    PhysicalKeyboardKey.arrowLeft: '←',
    PhysicalKeyboardKey.arrowRight: '→',
    PhysicalKeyboardKey.minus: '-',
    PhysicalKeyboardKey.equal: '=',
    PhysicalKeyboardKey.bracketLeft: '[',
    PhysicalKeyboardKey.bracketRight: ']',
    PhysicalKeyboardKey.backslash: '\\',
    PhysicalKeyboardKey.semicolon: ';',
    PhysicalKeyboardKey.quote: "'",
    PhysicalKeyboardKey.backquote: '`',
    PhysicalKeyboardKey.comma: ',',
    PhysicalKeyboardKey.period: '.',
    PhysicalKeyboardKey.slash: '/',
    PhysicalKeyboardKey.f1: 'F1',
    PhysicalKeyboardKey.f2: 'F2',
    PhysicalKeyboardKey.f3: 'F3',
    PhysicalKeyboardKey.f4: 'F4',
    PhysicalKeyboardKey.f5: 'F5',
    PhysicalKeyboardKey.f6: 'F6',
    PhysicalKeyboardKey.f7: 'F7',
    PhysicalKeyboardKey.f8: 'F8',
    PhysicalKeyboardKey.f9: 'F9',
    PhysicalKeyboardKey.f10: 'F10',
    PhysicalKeyboardKey.f11: 'F11',
    PhysicalKeyboardKey.f12: 'F12',
  };

  static Future<void> init() async {
    if (!PlatformUtils.isPC()) return;
    if (_initialized) return;
    _initialized = true;

    await registerAll();
  }

  static Future<void> registerAll() async {
    if (!PlatformUtils.isPC()) return;

    try {
      await hotKeyManager.unregisterAll();
    } catch (e) {
      Log.w("hotKeyManager unregisterAll error: $e");
    }

    final hotkeyConfig = SettingManager.getConfig().hotkeys;
    final statuses = <HotkeyActionId, HotkeyRegistrationStatus>{};

    if (!hotkeyConfig.enabled) {
      for (final action in HotkeyActionId.values) {
        statuses[action] = HotkeyRegistrationStatus.disabled;
      }
      registrationStatuses.value = statuses;
      _registerMacInAppClose();
      return;
    }

    final usedSignatures = <String>{};

    for (final action in HotkeyActionId.values) {
      if (!isActionEnabled(hotkeyConfig, action)) {
        statuses[action] = HotkeyRegistrationStatus.disabled;
        continue;
      }
      final binding = getBinding(hotkeyConfig, action);
      if (binding.isEmpty) {
        statuses[action] = HotkeyRegistrationStatus.unbound;
        continue;
      }
      if (!usedSignatures.add(binding.signature)) {
        statuses[action] = HotkeyRegistrationStatus.conflict;
        continue;
      }

      final hotKey = HotKey(
        identifier: 'wmimo_${action.id}',
        key: PhysicalKeyboardKey(binding.keyId),
        modifiers: toHotKeyModifiers(binding.modifiers),
        scope: HotKeyScope.system,
      );

      try {
        await hotKeyManager.register(
          hotKey,
          keyDownHandler: (_) => _dispatchAction(action),
        );
        statuses[action] = HotkeyRegistrationStatus.registered;
      } catch (e) {
        Log.w("Failed to register hotkey ${action.id}: $e");
        statuses[action] = HotkeyRegistrationStatus.failed;
      }
    }

    registrationStatuses.value = statuses;
    _registerMacInAppClose();
  }

  static Future<void> _dispatchAction(HotkeyActionId action) async {
    if (_isRecording) return;
    switch (action) {
      case HotkeyActionId.toggleWindow:
        await toggleWindow();
      case HotkeyActionId.toggleProxy:
        await toggleProxy();
      case HotkeyActionId.toggleSystemProxy:
        await toggleSystemProxy();
      case HotkeyActionId.toggleTun:
        await toggleTun();
      case HotkeyActionId.cycleProxyMode:
        await cycleProxyMode();
    }
  }

  static void _notifyStateChanged() {
    stateChangeTick.value++;
  }

  static void _registerMacInAppClose() {
    if (Platform.isMacOS) {
      try {
        final macClose = HotKey(
          identifier: 'wmimo_mac_inapp_close',
          key: PhysicalKeyboardKey.keyW,
          modifiers: [HotKeyModifier.meta],
          scope: HotKeyScope.inapp,
        );
        hotKeyManager.register(
          macClose,
          keyDownHandler: (_) {
            if (_isRecording) return;
            windowManager.hide();
          },
        );
      } catch (_) {}
    }
  }

  static Future<void> toggleWindow() async {
    if (!PlatformUtils.isPC()) return;
    try {
      final isVisible = await windowManager.isVisible();
      final isMinimized = await windowManager.isMinimized();
      if (isVisible && !isMinimized) {
        final isFocused = await windowManager.isFocused();
        if (isFocused) {
          await windowManager.hide();
        } else {
          await windowManager.show();
          await windowManager.focus();
        }
      } else {
        await windowManager.show();
        if (isMinimized) {
          await windowManager.restore();
        }
        await windowManager.focus();
      }
    } catch (e) {
      Log.w("toggleWindow error: $e");
    }
  }

  static Future<void> toggleProxy() async {
    try {
      final uiState = VpnActionHandler.uiStatus.value.state;
      if (uiState == FlutterVpnServiceState.connected) {
        VpnActionHandler.vpnDisconnect?.call("hotkey", false);
      } else if (uiState == FlutterVpnServiceState.disconnected) {
        VpnActionHandler.vpnConnect?.call("hotkey", false);
      }
    } catch (e) {
      Log.w("toggleProxy error: $e");
    }
  }

  static Future<void> toggleSystemProxy() async {
    if (!PlatformUtils.isPC()) return;
    try {
      final cur = SettingManager.getConfig().autoSetSystemProxy;
      final next = !cur;
      SettingManager.getConfig().autoSetSystemProxy = next;
      await SettingManager.save();

      final isConnected =
          VpnActionHandler.uiStatus.value.state ==
              FlutterVpnServiceState.connected ||
          await VPNService.getStarted();
      if (isConnected || !next) {
        await VPNService.setSystemProxy(next);
      }
      _notifyStateChanged();
    } catch (e) {
      Log.w("toggleSystemProxy error: $e");
    }
  }

  static Future<void> toggleTun() async {
    if (!PlatformUtils.isPC()) return;
    try {
      final config = ClashSettingManager.getConfig();
      final currentTun = config.Tun?.Enable ?? false;
      config.Tun?.OverWrite = true;
      config.Tun?.Enable = !currentTun;
      await ClashSettingManager.save();

      final isConnected =
          VpnActionHandler.uiStatus.value.state ==
              FlutterVpnServiceState.connected ||
          await VPNService.getStarted();
      if (isConnected) {
        VpnActionHandler.vpnReconnect?.call("hotkey_tun", false);
      }
      _notifyStateChanged();
    } catch (e) {
      Log.w("toggleTun error: $e");
    }
  }

  static Future<void> cycleProxyMode() async {
    try {
      final currentMode = ClashSettingManager.getConfigsMode();
      final nextMode = getNextProxyMode(currentMode);
      await ClashSettingManager.setConfigsMode(nextMode);
      _notifyStateChanged();
    } catch (e) {
      Log.w("cycleProxyMode error: $e");
    }
  }

  static ClashConfigsMode getNextProxyMode(ClashConfigsMode currentMode) {
    if (currentMode == ClashConfigsMode.rule) {
      return ClashConfigsMode.global;
    } else if (currentMode == ClashConfigsMode.global) {
      return ClashConfigsMode.direct;
    } else {
      return ClashConfigsMode.rule;
    }
  }

  static Future<void> dispose() async {
    if (!PlatformUtils.isPC()) return;
    _isRecording = false;
    try {
      await hotKeyManager.unregisterAll();
    } catch (_) {}
  }
}
