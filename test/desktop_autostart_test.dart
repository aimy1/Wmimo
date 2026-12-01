import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:wmimo/app/utils/app_args.dart';
import 'package:wmimo/app/utils/desktop_autostart_manager.dart';

void main() {
  group('DesktopAutoStartManager - macOS Tests', () {
    test('Resolves .app bundle path from executable inside bundle and handles bare binaries', () {
      expect(
        DesktopAutoStartManager.resolveMacOSAppBundlePath(
          '/Applications/Wmimo.app/Contents/MacOS/wmimo',
        ),
        '/Applications/Wmimo.app',
      );
      expect(
        DesktopAutoStartManager.resolveMacOSAppBundlePath(
          '/Users/alice/Applications/My Wmimo.app/Contents/MacOS/Wmimo',
        ),
        '/Users/alice/Applications/My Wmimo.app',
      );
      expect(
        DesktopAutoStartManager.resolveMacOSAppBundlePath('/usr/local/bin/wmimo'),
        isNull,
      );
    });

    test('Generates valid XML-escaped LaunchAgent plist for .app bundle and parses it back', () {
      final plist = DesktopAutoStartManager.buildMacOSPlistContent(
        executablePath: '/Applications/Wmimo & Friends.app/Contents/MacOS/wmimo',
      );

      expect(plist, contains('<string>${DesktopAutoStartManager.kMacOSLaunchAgentLabel}</string>'));
      expect(plist, contains('<string>${DesktopAutoStartManager.kMacOSBundleId}</string>'));
      expect(plist, contains('<string>/usr/bin/open</string>'));
      expect(plist, contains('<string>-g</string>'));
      expect(plist, contains('<string>-a</string>'));
      expect(plist, contains('<string>/Applications/Wmimo &amp; Friends.app</string>'));
      expect(plist, contains('<string>--args</string>'));
      expect(plist, contains('<string>${AppArgs.launchStartup}</string>'));
      expect(plist, contains('<key>LimitLoadToSessionType</key>'));
      expect(plist, contains('<string>Aqua</string>'));

      expect(
        DesktopAutoStartManager.parseMacOSPlistTargetPath(plist),
        '/Applications/Wmimo & Friends.app',
      );
      expect(DesktopAutoStartManager.isMacOSPlistDisabled(plist), isFalse);
    });

    test('Rejects macOS App Translocation paths cleanly', () async {
      final tempDir = Directory.systemTemp.createTempSync('wmimo_mac_transloc_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final translocExe = File(
        path.posix.join(
          tempDir.path,
          'AppTranslocation',
          '1234',
          'd',
          'Wmimo.app',
          'Contents',
          'MacOS',
          'wmimo',
        ),
      );
      translocExe.parent.createSync(recursive: true);
      translocExe.writeAsStringSync('#!/bin/sh\n');

      final env = {'HOME': tempDir.path};
      final err = await DesktopAutoStartManager.enableMacOS(
        executablePath: translocExe.path,
        env: env,
      );
      expect(err, isNotNull);
      expect(err!.message, contains('App Translocation'));
      expect(DesktopAutoStartManager.isMacOSEnabled(env: env), isFalse);
    });

    test('enableMacOS / isMacOSEnabled / disableMacOS round-trip, cleans legacy plists, and detects stale or Disabled state', () async {
      final tempDir = Directory.systemTemp.createTempSync('wmimo_mac_autostart_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final appBundle = Directory(path.posix.join(tempDir.path, 'Applications', 'Wmimo.app'));
      final exeFile = File(path.posix.join(appBundle.path, 'Contents', 'MacOS', 'wmimo'));
      exeFile.parent.createSync(recursive: true);
      exeFile.writeAsStringSync('#!/bin/sh\n');

      final env = {'HOME': tempDir.path};
      final launchAgentsDir = Directory(
        DesktopAutoStartManager.resolveMacOSLaunchAgentsDir(env),
      );
      launchAgentsDir.createSync(recursive: true);

      // Seed legacy Wmimo.plist
      final legacyPlist = File(path.posix.join(launchAgentsDir.path, 'Wmimo.plist'));
      legacyPlist.writeAsStringSync(
        DesktopAutoStartManager.buildMacOSPlistContent(executablePath: exeFile.path),
      );
      expect(DesktopAutoStartManager.isMacOSEnabled(env: env, legacyAppName: 'Wmimo'), isTrue);

      // Enabling creates canonical plist and cleans up legacy plist
      final enableErr = await DesktopAutoStartManager.enableMacOS(
        executablePath: exeFile.path,
        env: env,
        legacyAppName: 'Wmimo',
      );
      expect(enableErr, isNull);
      final canonicalPlist = File(
        path.posix.join(launchAgentsDir.path, DesktopAutoStartManager.kMacOSPlistFileName),
      );
      expect(canonicalPlist.existsSync(), isTrue);
      expect(legacyPlist.existsSync(), isFalse);
      expect(DesktopAutoStartManager.isMacOSEnabled(env: env), isTrue);

      // Disabled key marks LaunchAgent disabled even if plist still exists
      final originalContent = canonicalPlist.readAsStringSync();
      canonicalPlist.writeAsStringSync(
        originalContent.replaceFirst(
          '<key>RunAtLoad</key>',
          '<key>Disabled</key>\n  <true/>\n  <key>RunAtLoad</key>',
        ),
      );
      expect(DesktopAutoStartManager.isMacOSEnabled(env: env), isFalse);

      // Deleting the .app bundle causes stale plist to report false
      canonicalPlist.writeAsStringSync(originalContent);
      expect(DesktopAutoStartManager.isMacOSEnabled(env: env), isTrue);
      appBundle.deleteSync(recursive: true);
      expect(DesktopAutoStartManager.isMacOSEnabled(env: env), isFalse);

      // Disable removes plist cleanly
      final disableErr = await DesktopAutoStartManager.disableMacOS(
        env: env,
        legacyAppName: 'Wmimo',
        runLaunchctl: false,
      );
      expect(disableErr, isNull);
      expect(canonicalPlist.existsSync(), isFalse);
    });
  });

  group('DesktopAutoStartManager - Linux Tests', () {
    test('Prefers valid absolute XDG_CONFIG_HOME and falls back to HOME/.config/autostart', () {
      expect(
        DesktopAutoStartManager.resolveLinuxAutostartDir({
          'HOME': '/home/alice',
          'XDG_CONFIG_HOME': '/home/alice/.xdg-cfg',
        }),
        '/home/alice/.xdg-cfg/autostart',
      );
      expect(
        DesktopAutoStartManager.resolveLinuxAutostartDir({
          'HOME': '/home/alice',
          'XDG_CONFIG_HOME': 'relative/path',
        }),
        '/home/alice/.config/autostart',
      );
    });

    test('Prefers APPIMAGE binary when APPIMAGE exists on disk', () {
      final tempDir = Directory.systemTemp.createTempSync('wmimo_linux_appimage_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final appImageFile = File(path.posix.join(tempDir.path, 'Wmimo-x86_64.AppImage'));
      appImageFile.writeAsStringSync('#!/bin/sh\n');

      expect(
        DesktopAutoStartManager.resolveLinuxExecutablePath(
          resolvedExecutable: '/tmp/.mount_Wmimo123/wmimo',
          env: {'APPIMAGE': appImageFile.path},
        ),
        appImageFile.path,
      );
      expect(
        DesktopAutoStartManager.resolveLinuxExecutablePath(
          resolvedExecutable: '/opt/wmimo/wmimo',
          env: {'APPIMAGE': '/nonexistent/Wmimo.AppImage'},
        ),
        '/opt/wmimo/wmimo',
      );
    });

    test('Quotes FreeDesktop Exec arguments and round-trips special characters and spaces', () {
      const trickyPath = r'/opt/My Apps/wmimo$test"100%';
      final content = DesktopAutoStartManager.buildLinuxDesktopContent(
        executablePath: trickyPath,
      );

      expect(content, contains('X-GNOME-Autostart-enabled=true'));
      expect(content, contains('X-GNOME-Autostart-Delay=3'));
      expect(content, contains('X-KDE-autostart-after=panel'));
      expect(content, isNot(contains('TryExec=')));

      final execLine = content
          .split('\n')
          .firstWhere((l) => l.startsWith('Exec='))
          .substring(5);
      expect(
        DesktopAutoStartManager.parseLinuxDesktopExecExecutable(execLine),
        trickyPath,
      );
      expect(
        DesktopAutoStartManager.isLinuxDesktopContentEnabled(
          content,
          fileExists: (p) => p == trickyPath,
        ),
        isTrue,
      );
    });

    test('Detects Hidden=true, X-GNOME-Autostart-enabled=false, and missing executables', () {
      const baseExe = '/opt/wmimo/wmimo';
      final validDesktop = DesktopAutoStartManager.buildLinuxDesktopContent(
        executablePath: baseExe,
      );

      expect(
        DesktopAutoStartManager.isLinuxDesktopContentEnabled(
          validDesktop,
          fileExists: (p) => p == baseExe,
        ),
        isTrue,
      );
      expect(
        DesktopAutoStartManager.isLinuxDesktopContentEnabled(
          validDesktop,
          fileExists: (_) => false,
        ),
        isFalse,
      );
      expect(
        DesktopAutoStartManager.isLinuxDesktopContentEnabled(
          validDesktop.replaceFirst('Hidden=false', 'Hidden=true'),
          fileExists: (_) => true,
        ),
        isFalse,
      );
      expect(
        DesktopAutoStartManager.isLinuxDesktopContentEnabled(
          validDesktop.replaceFirst(
            'X-GNOME-Autostart-enabled=true',
            'X-GNOME-Autostart-enabled=false',
          ),
          fileExists: (_) => true,
        ),
        isFalse,
      );
    });

    test('enableLinux / isLinuxEnabled / disableLinux round-trip and migrates legacy wmimo.desktop', () async {
      final tempDir = Directory.systemTemp.createTempSync('wmimo_linux_autostart_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final exeFile = File(path.posix.join(tempDir.path, 'opt', 'wmimo'));
      exeFile.parent.createSync(recursive: true);
      exeFile.writeAsStringSync('#!/bin/sh\n');

      final env = {'HOME': tempDir.path};
      final autostartDir = Directory(
        DesktopAutoStartManager.resolveLinuxAutostartDir(env),
      );
      autostartDir.createSync(recursive: true);

      // Legacy wmimo.desktop
      final legacyDesktop = File(path.posix.join(autostartDir.path, 'wmimo.desktop'));
      legacyDesktop.writeAsStringSync(
        DesktopAutoStartManager.buildLinuxDesktopContent(executablePath: exeFile.path),
      );
      expect(DesktopAutoStartManager.isLinuxEnabled(env: env, legacyAppName: 'wmimo'), isTrue);

      // Enable creates com.wmimo.app.desktop and removes legacy file
      final err = await DesktopAutoStartManager.enableLinux(
        resolvedExecutable: exeFile.path,
        env: env,
        legacyAppName: 'wmimo',
      );
      expect(err, isNull);
      final canonicalDesktop = File(
        path.posix.join(autostartDir.path, DesktopAutoStartManager.kLinuxDesktopFileName),
      );
      expect(canonicalDesktop.existsSync(), isTrue);
      expect(legacyDesktop.existsSync(), isFalse);
      expect(DesktopAutoStartManager.isLinuxEnabled(env: env), isTrue);

      // Disable deletes canonical desktop file
      final disableErr = await DesktopAutoStartManager.disableLinux(
        env: env,
        legacyAppName: 'wmimo',
      );
      expect(disableErr, isNull);
      expect(canonicalDesktop.existsSync(), isFalse);
      expect(DesktopAutoStartManager.isLinuxEnabled(env: env), isFalse);
    });
  });
}
