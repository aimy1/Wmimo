// SPDX-License-Identifier: GPL-3.0-or-later

/// Pure-Dart FOSS stub of `app_installer` for F-Droid builds.
abstract final class AppInstaller {
  static Future<void> installApk(String apkPath) async {
    throw UnsupportedError(
      'In-app APK installation is disabled in the F-Droid build.',
    );
  }
}
