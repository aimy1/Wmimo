// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/foundation.dart';

/// Build-time distribution channel helper.
///
/// Official F-Droid builds pass `--dart-define=FDROID=true` (and `--flavor fdroid`),
/// disabling in-app self-update checks, APK auto-installation, and remote config polling.
abstract final class AppDistribution {
  static const bool _fdroidDefine = bool.fromEnvironment(
    'FDROID',
    defaultValue: false,
  );
  static const String _flavorDefine = String.fromEnvironment(
    'FLAVOR',
    defaultValue: '',
  );

  static bool? _debugOverrideIsFdroid;

  static bool get isFdroid {
    final override = _debugOverrideIsFdroid;
    if (override != null) {
      return override;
    }
    return _fdroidDefine || _flavorDefine.trim().toLowerCase() == 'fdroid';
  }

  @visibleForTesting
  static void setDebugOverrideForTest(bool? value) {
    _debugOverrideIsFdroid = value;
  }
}
