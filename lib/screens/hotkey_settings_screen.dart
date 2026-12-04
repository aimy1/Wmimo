import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wmimo/app/modules/setting_manager.dart';
import 'package:wmimo/app/utils/app_hotkey_manager.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/theme_define.dart';
import 'package:wmimo/screens/widgets/wmimo_app_bar.dart';

class HotkeySettingsScreen extends StatefulWidget {
  /// Optional override for persisting & re-registering hotkeys (used in tests).
  final Future<void> Function()? onApplySettings;

  const HotkeySettingsScreen({
    super.key,
    this.onApplySettings,
  });

  static RouteSettings routSettings() {
    return const RouteSettings(name: "HotkeySettingsScreen");
  }

  @override
  State<HotkeySettingsScreen> createState() => _HotkeySettingsScreenState();
}

class _HotkeySettingsScreenState extends State<HotkeySettingsScreen> {
  HotkeyActionId? _recordingAction;

  SettingConfigItemHotkeys get _hotkeys => SettingManager.getConfig().hotkeys;

  @override
  void dispose() {
    if (_recordingAction != null) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
      AppHotkeyManager.setRecording(false);
    }
    super.dispose();
  }

  Future<void> _updateSettings() async {
    if (widget.onApplySettings != null) {
      await widget.onApplySettings!();
    } else {
      await SettingManager.save();
      await AppHotkeyManager.registerAll();
    }
    if (mounted) setState(() {});
  }

  void _startRecording(HotkeyActionId action) {
    if (!_hotkeys.enabled) return;
    if (_recordingAction == action) {
      _stopRecording();
      return;
    }
    if (_recordingAction == null) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
      AppHotkeyManager.setRecording(true);
    }
    setState(() {
      _recordingAction = action;
    });
  }

  void _stopRecording() {
    if (_recordingAction == null) return;
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    AppHotkeyManager.setRecording(false);
    setState(() {
      _recordingAction = null;
    });
  }

  bool _handleKeyEvent(KeyEvent event) {
    final target = _recordingAction;
    if (target == null) return false;
    if (event is! KeyDownEvent) return true;

    final key = event.physicalKey;
    if (key == PhysicalKeyboardKey.escape) {
      _stopRecording();
      return true;
    }

    if (AppHotkeyManager.isModifierKey(key)) {
      return true;
    }

    final pressedMods = AppHotkeyManager.extractPressedModifiers(
      HardwareKeyboard.instance.physicalKeysPressed,
    );

    if ((key == PhysicalKeyboardKey.backspace ||
            key == PhysicalKeyboardKey.delete) &&
        pressedMods.isEmpty) {
      _stopRecording();
      AppHotkeyManager.setBinding(_hotkeys, target, HotkeyBindingSpec.empty);
      _updateSettings();
      return true;
    }

    if (pressedMods.isEmpty) {
      _showSnack(Translations.of(context).hotkeys.modifierRequired);
      return true;
    }

    final candidate = HotkeyBindingSpec(
      keyId: key.usbHidUsage,
      modifiers: pressedMods,
    );
    final conflict = AppHotkeyManager.findConflict(_hotkeys, target, candidate);
    if (conflict != null) {
      final t = Translations.of(context);
      _showSnack(
        t.hotkeys.conflictTip(action: _actionTitle(t, conflict)),
      );
      return true;
    }

    _stopRecording();
    AppHotkeyManager.setBinding(_hotkeys, target, candidate);
    AppHotkeyManager.setActionEnabled(_hotkeys, target, true);
    _updateSettings();
    return true;
  }

  void _showSnack(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 13, color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: ThemeDefine.kColorDarkElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _clearBinding(HotkeyActionId action) async {
    _stopRecording();
    AppHotkeyManager.setBinding(_hotkeys, action, HotkeyBindingSpec.empty);
    await _updateSettings();
  }

  Future<void> _resetToDefaults() async {
    _stopRecording();
    _hotkeys.resetToDefaults();
    await _updateSettings();
  }

  String _actionTitle(Translations t, HotkeyActionId action) {
    return switch (action) {
      HotkeyActionId.toggleWindow => t.hotkeys.toggleWindow,
      HotkeyActionId.toggleProxy => t.hotkeys.toggleProxy,
      HotkeyActionId.toggleSystemProxy => t.hotkeys.toggleSystemProxy,
      HotkeyActionId.toggleTun => t.hotkeys.toggleTun,
      HotkeyActionId.cycleProxyMode => t.hotkeys.cycleMode,
    };
  }

  String _actionSubtitle(Translations t, HotkeyActionId action) {
    return switch (action) {
      HotkeyActionId.toggleWindow => t.hotkeys.toggleWindowTip,
      HotkeyActionId.toggleProxy => t.hotkeys.toggleProxyTip,
      HotkeyActionId.toggleSystemProxy => t.hotkeys.toggleSystemProxyTip,
      HotkeyActionId.toggleTun => t.hotkeys.toggleTunTip,
      HotkeyActionId.cycleProxyMode => t.hotkeys.cycleModeTip,
    };
  }

  IconData _actionIcon(HotkeyActionId action) {
    return switch (action) {
      HotkeyActionId.toggleWindow => Icons.desktop_windows_outlined,
      HotkeyActionId.toggleProxy => Icons.power_settings_new_rounded,
      HotkeyActionId.toggleSystemProxy => Icons.lan_outlined,
      HotkeyActionId.toggleTun => Icons.shield_outlined,
      HotkeyActionId.cycleProxyMode => Icons.alt_route_rounded,
    };
  }

  Widget _buildKeyBadge(String text, bool isDark, bool isDimmed) {
    final bg = isDark ? ThemeDefine.kColorDarkElevated : const Color(0xFFF1F5F9);
    final border = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFCBD5E1);
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          fontFamily: Platform.isMacOS ? '.SF Pro Text' : 'monospace',
          color: fg.withValues(alpha: isDimmed ? 0.4 : 0.9),
        ),
      ),
    );
  }

  Widget _buildRecorderPill(
    BuildContext context, {
    required HotkeyActionId action,
    required HotkeyBindingSpec binding,
    required bool isDark,
    required bool isInteractive,
  }) {
    final t = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final isRecording = _recordingAction == action;
    final labels = AppHotkeyManager.formatBindingLabels(binding);
    final isDimmed = !isInteractive;

    final pillBg = isRecording
        ? ThemeDefine.kColorBlue.withValues(alpha: isDark ? 0.16 : 0.10)
        : (isDark ? ThemeDefine.kColorDarkInner : ThemeDefine.kColorLightBg);
    final pillBorder = isRecording
        ? ThemeDefine.kColorBlue
        : (isDark ? ThemeDefine.kColorDarkBorder : const Color(0xFFE2E8F0));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('hotkey_recorder_${action.id}'),
        onTap: isInteractive ? () => _startRecording(action) : null,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: ThemeDefine.durationState,
          curve: ThemeDefine.kCurveStandard,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: pillBorder,
              width: isRecording ? 1.5 : 1.0,
            ),
          ),
          child: isRecording
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.fiber_manual_record_rounded,
                      size: 10,
                      color: ThemeDefine.kColorBlue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      t.hotkeys.pressShortcut,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ThemeDefine.kColorBlue,
                      ),
                    ),
                  ],
                )
              : labels.isEmpty
                  ? Text(
                      t.hotkeys.unbound,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: onSurface.withValues(alpha: 0.42),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < labels.length; i++) ...[
                          _buildKeyBadge(labels[i], isDark, isDimmed),
                          if (i < labels.length - 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Text(
                                '+',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface.withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildStatusWarning(
    Translations t,
    HotkeyRegistrationStatus? status,
    bool isDark,
  ) {
    if (status != HotkeyRegistrationStatus.failed &&
        status != HotkeyRegistrationStatus.conflict) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 13.5,
            color: ThemeDefine.kColorAmber,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              t.hotkeys.registerFailed,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFFB45309),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;
    final cardBg = isDark ? ThemeDefine.kColorDarkCard : Colors.white;
    final borderColor = isDark
        ? ThemeDefine.kColorDarkBorder
        : const Color(0xFFE2E8F0);

    return Scaffold(
      appBar: WmimoAppBar(title: t.hotkeys.title),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Master Switch Card
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: Column(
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
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: ThemeDefine.kColorBlue.withValues(
                                      alpha: isDark ? 0.16 : 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: ThemeDefine.kColorBlue.withValues(
                                        alpha: isDark ? 0.30 : 0.20,
                                      ),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.keyboard_outlined,
                                    color: ThemeDefine.kColorBlue,
                                    size: 21,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.hotkeys.enableGlobal,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          color: onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        t.hotkeys.enableGlobalTip,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: onSurface.withValues(
                                            alpha: 0.56,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  key: const Key('hotkey_master_switch'),
                                  value: _hotkeys.enabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: ThemeDefine.kColorBlue,
                                  onChanged: (v) {
                                    _stopRecording();
                                    _hotkeys.enabled = v;
                                    _updateSettings();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Section Header + Recording Hint
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.hotkeys.shortcutsList,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: onSurface.withValues(alpha: 0.72),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t.hotkeys.recordHint,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: onSurface.withValues(alpha: 0.48),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Unified Shortcuts List Card
                  ValueListenableBuilder<
                    Map<HotkeyActionId, HotkeyRegistrationStatus>
                  >(
                    valueListenable: AppHotkeyManager.registrationStatuses,
                    builder: (context, statuses, _) {
                      return Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor, width: 1),
                        ),
                        child: Column(
                          children: [
                            for (
                              int i = 0;
                              i < HotkeyActionId.values.length;
                              i++
                            ) ...[
                              _buildActionRow(
                                context,
                                action: HotkeyActionId.values[i],
                                status: statuses[HotkeyActionId.values[i]],
                                isDark: isDark,
                              ),
                              if (i < HotkeyActionId.values.length - 1)
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: borderColor,
                                ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 18),

                  // Reset Button
                  Center(
                    child: OutlinedButton.icon(
                      key: const Key('hotkey_reset_button'),
                      onPressed: _resetToDefaults,
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: Text(
                        t.hotkeys.resetDefault,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: onSurface.withValues(alpha: 0.72),
                        side: BorderSide(color: borderColor),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionRow(
    BuildContext context, {
    required HotkeyActionId action,
    required HotkeyRegistrationStatus? status,
    required bool isDark,
  }) {
    final t = Translations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final masterOn = _hotkeys.enabled;
    final actionOn = AppHotkeyManager.isActionEnabled(_hotkeys, action);
    final binding = AppHotkeyManager.getBinding(_hotkeys, action);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: onSurface.withValues(alpha: isDark ? 0.06 : 0.045),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _actionIcon(action),
              size: 17,
              color: masterOn && actionOn
                  ? ThemeDefine.kColorBlue
                  : onSurface.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _actionTitle(t, action),
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: masterOn
                        ? onSurface
                        : onSurface.withValues(alpha: 0.42),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _actionSubtitle(t, action),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: onSurface.withValues(alpha: 0.52),
                  ),
                ),
                _buildStatusWarning(t, status, isDark),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _buildRecorderPill(
            context,
            action: action,
            binding: binding,
            isDark: isDark,
            isInteractive: masterOn,
          ),
          if (masterOn && !binding.isEmpty) ...[
            const SizedBox(width: 4),
            IconButton(
              key: Key('hotkey_clear_${action.id}'),
              tooltip: t.hotkeys.clearShortcut,
              onPressed: () => _clearBinding(action),
              icon: const Icon(Icons.close_rounded, size: 15),
              style: IconButton.styleFrom(
                foregroundColor: onSurface.withValues(alpha: 0.45),
                minimumSize: const Size(28, 28),
                padding: EdgeInsets.zero,
              ),
            ),
          ],
          const SizedBox(width: 6),
          Switch.adaptive(
            key: Key('hotkey_switch_${action.id}'),
            value: masterOn && actionOn,
            activeThumbColor: Colors.white,
            activeTrackColor: ThemeDefine.kColorBlue,
            onChanged: masterOn
                ? (v) {
                    _stopRecording();
                    AppHotkeyManager.setActionEnabled(_hotkeys, action, v);
                    _updateSettings();
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
