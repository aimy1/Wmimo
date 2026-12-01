// ignore_for_file: empty_catches

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:wmimo/app/runtime/return_result.dart';
import 'package:wmimo/app/utils/app_args.dart';
import 'package:wmimo/app/utils/file_utils.dart';
import 'package:wmimo/app/utils/log.dart';
import 'package:wmimo/i18n/strings.g.dart';

/// Manages native Launch at Startup entries on macOS (`~/Library/LaunchAgents`)
/// and Linux (`$XDG_CONFIG_HOME/autostart` / `~/.config/autostart`), replacing
/// the limited behavior of `launch_at_startup` on those platforms.
class DesktopAutoStartManager {
  static const String kMacOSBundleId = 'com.wmimo.app';
  static const String kMacOSLaunchAgentLabel = 'com.wmimo.app.autostart';
  static const String kMacOSPlistFileName = '$kMacOSLaunchAgentLabel.plist';
  static const String kLinuxDesktopFileName = 'com.wmimo.app.desktop';

  static Future<ReturnResultError?> setEnabled(
    bool enable, {
    String? legacyAppName,
  }) async {
    if (Platform.isMacOS) {
      if (enable) {
        return await enableMacOS(
          executablePath: Platform.resolvedExecutable,
          env: Platform.environment,
          legacyAppName: legacyAppName,
          translocationErrorMessage: t.meta.launchAtStartupMacTranslocationError,
        );
      } else {
        return await disableMacOS(
          env: Platform.environment,
          legacyAppName: legacyAppName,
        );
      }
    }

    if (Platform.isLinux) {
      if (enable) {
        return await enableLinux(
          resolvedExecutable: Platform.resolvedExecutable,
          env: Platform.environment,
          legacyAppName: legacyAppName,
        );
      } else {
        return await disableLinux(
          env: Platform.environment,
          legacyAppName: legacyAppName,
        );
      }
    }

    return null;
  }

  static Future<bool> isEnabled({String? legacyAppName}) async {
    try {
      if (Platform.isMacOS) {
        return isMacOSEnabled(
          env: Platform.environment,
          legacyAppName: legacyAppName,
        );
      }
      if (Platform.isLinux) {
        return isLinuxEnabled(
          env: Platform.environment,
          legacyAppName: legacyAppName,
        );
      }
    } catch (e) {
      Log.w('DesktopAutoStartManager.isEnabled error: $e');
    }
    return false;
  }

  /// Ensures any existing legacy/stale autostart entry stays pointing at the
  /// current application path (e.g. after moving Wmimo.app or updating AppImage).
  static Future<void> syncIfEnabled({String? legacyAppName}) async {
    try {
      if (Platform.isMacOS) {
        final env = Platform.environment;
        if (!isMacOSEnabled(env: env, legacyAppName: legacyAppName)) return;
        final exe = Platform.resolvedExecutable;
        final bundle = resolveMacOSAppBundlePath(exe);
        if (isMacOSAppTranslocated(exe) ||
            (bundle != null && isMacOSAppTranslocated(bundle))) {
          return;
        }
        await enableMacOS(
          executablePath: exe,
          env: env,
          legacyAppName: legacyAppName,
        );
      } else if (Platform.isLinux) {
        final env = Platform.environment;
        if (!isLinuxEnabled(env: env, legacyAppName: legacyAppName)) return;
        await enableLinux(
          resolvedExecutable: Platform.resolvedExecutable,
          env: env,
          legacyAppName: legacyAppName,
        );
      }
    } catch (e) {
      Log.w('DesktopAutoStartManager.syncIfEnabled error: $e');
    }
  }

  /// Opens macOS Login Items (with LaunchAgents folder fallback) or Linux
  /// XDG autostart directory so users can inspect or manage system permission.
  static Future<void> openSystemAutostartSettings() async {
    try {
      if (Platform.isMacOS) {
        final res = await Process.run('open', [
          'x-apple.systempreferences:com.apple.LoginItems-Settings.extension',
        ]);
        if (res.exitCode == 0) {
          return;
        }
        final dir = Directory(resolveMacOSLaunchAgentsDir(Platform.environment));
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        await FileUtils.openDirectory(dir.path);
      } else if (Platform.isLinux) {
        final dir = Directory(resolveLinuxAutostartDir(Platform.environment));
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        await FileUtils.openDirectory(dir.path);
      }
    } catch (e) {
      Log.w('DesktopAutoStartManager.openSystemAutostartSettings error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // macOS Helpers
  // ---------------------------------------------------------------------------

  static String resolveMacOSLaunchAgentsDir(Map<String, String> env) {
    final home = env['HOME']?.trim() ?? '';
    if (home.isEmpty) {
      throw StateError('HOME environment variable is not set');
    }
    return path.posix.join(home, 'Library', 'LaunchAgents');
  }

  static String? resolveMacOSAppBundlePath(String executablePath) {
    var current = executablePath.trim();
    if (current.isEmpty) return null;
    while (current.isNotEmpty) {
      final base = path.posix.basename(current);
      if (base.toLowerCase().endsWith('.app') && base.length > 4) {
        return current;
      }
      final parent = path.posix.dirname(current);
      if (parent == current) break;
      current = parent;
    }
    return null;
  }

  static bool isMacOSAppTranslocated(String targetPath) {
    return targetPath.contains('/AppTranslocation/');
  }

  static String escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String unescapeXml(String input) {
    return input
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&');
  }

  static String buildMacOSPlistContent({
    required String executablePath,
    List<String> args = const [AppArgs.launchStartup],
    String label = kMacOSLaunchAgentLabel,
    String bundleId = kMacOSBundleId,
  }) {
    final bundlePath = resolveMacOSAppBundlePath(executablePath);
    final progArgs = <String>[];
    if (bundlePath != null) {
      progArgs.addAll(['/usr/bin/open', '-g', '-a', bundlePath]);
      if (args.isNotEmpty) {
        progArgs.add('--args');
        progArgs.addAll(args);
      }
    } else {
      progArgs.add(executablePath);
      progArgs.addAll(args);
    }

    final argsXml = progArgs
        .map((a) => '    <string>${escapeXml(a)}</string>')
        .join('\n');

    return '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${escapeXml(label)}</string>
  <key>AssociatedBundleIdentifiers</key>
  <array>
    <string>${escapeXml(bundleId)}</string>
  </array>
  <key>ProgramArguments</key>
  <array>
$argsXml
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <false/>
  <key>LimitLoadToSessionType</key>
  <string>Aqua</string>
  <key>ProcessType</key>
  <string>Interactive</string>
  <key>StandardOutPath</key>
  <string>/dev/null</string>
  <key>StandardErrorPath</key>
  <string>/dev/null</string>
</dict>
</plist>
''';
  }

  static bool isMacOSPlistDisabled(String plistContent) {
    return RegExp(
      r'<key>\s*Disabled\s*</key>\s*<true\s*/>',
      multiLine: true,
    ).hasMatch(plistContent);
  }

  static String parseMacOSPlistTargetPath(String plistContent) {
    final arrayMatch = RegExp(
      r'<key>\s*ProgramArguments\s*</key>\s*<array>([\s\S]*?)</array>',
      multiLine: true,
    ).firstMatch(plistContent);
    if (arrayMatch == null) return '';

    final body = arrayMatch.group(1) ?? '';
    final itemMatches = RegExp(
      r'<string>([\s\S]*?)</string>',
      multiLine: true,
    ).allMatches(body);
    final items = itemMatches
        .map((m) => unescapeXml(m.group(1) ?? '').trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (items.isEmpty) return '';

    if (items.first == '/usr/bin/open') {
      final aIndex = items.indexOf('-a');
      if (aIndex >= 0 && aIndex + 1 < items.length) {
        return items[aIndex + 1];
      }
    }
    return items.first;
  }

  static List<File> _legacyMacOSFiles(String launchAgentsDir, String? legacyAppName) {
    final names = <String>{'Wmimo.plist', 'wmimo.plist'};
    final extra = legacyAppName?.trim() ?? '';
    if (extra.isNotEmpty) {
      names.add('$extra.plist');
    }
    names.remove(kMacOSPlistFileName);
    return names.map((n) => File(path.posix.join(launchAgentsDir, n))).toList();
  }

  static Future<ReturnResultError?> enableMacOS({
    required String executablePath,
    required Map<String, String> env,
    String? legacyAppName,
    List<String> args = const [AppArgs.launchStartup],
    String? translocationErrorMessage,
  }) async {
    try {
      final trimmedExe = executablePath.trim();
      final bundlePath = resolveMacOSAppBundlePath(trimmedExe);
      final targetPath = bundlePath ?? trimmedExe;

      if (trimmedExe.isEmpty ||
          (!File(trimmedExe).existsSync() &&
              (bundlePath == null || !Directory(bundlePath).existsSync()))) {
        return ReturnResultError('Executable not found: $executablePath');
      }
      if (isMacOSAppTranslocated(trimmedExe) ||
          isMacOSAppTranslocated(targetPath)) {
        return ReturnResultError(
          translocationErrorMessage ??
              'Wmimo is running from a temporary macOS App Translocation path. Move Wmimo.app to Applications first.',
        );
      }

      final dirPath = resolveMacOSLaunchAgentsDir(env);
      final plistFile = File(path.posix.join(dirPath, kMacOSPlistFileName));
      final content = buildMacOSPlistContent(
        executablePath: trimmedExe,
        args: args,
      );
      _writeFileAtomic(plistFile, content);
      _deleteFiles(_legacyMacOSFiles(dirPath, legacyAppName));
      return null;
    } catch (e) {
      return ReturnResultError(e.toString());
    }
  }

  static Future<ReturnResultError?> disableMacOS({
    required Map<String, String> env,
    String? legacyAppName,
    bool runLaunchctl = true,
  }) async {
    try {
      final dirPath = resolveMacOSLaunchAgentsDir(env);
      final canonical = File(path.posix.join(dirPath, kMacOSPlistFileName));
      _deleteFiles([canonical, ..._legacyMacOSFiles(dirPath, legacyAppName)]);

      if (runLaunchctl && Platform.isMacOS) {
        try {
          await Process.run('launchctl', ['remove', kMacOSLaunchAgentLabel]);
        } catch (_) {}
      }
      return null;
    } catch (e) {
      return ReturnResultError(e.toString());
    }
  }

  static bool isMacOSEnabled({
    required Map<String, String> env,
    String? legacyAppName,
    bool Function(String targetPath)? targetExists,
  }) {
    try {
      final dirPath = resolveMacOSLaunchAgentsDir(env);
      final canonical = File(path.posix.join(dirPath, kMacOSPlistFileName));
      if (canonical.existsSync()) {
        return _isMacOSPlistFileValid(canonical, targetExists: targetExists);
      }
      for (final legacy in _legacyMacOSFiles(dirPath, legacyAppName)) {
        if (legacy.existsSync() &&
            _isMacOSPlistFileValid(legacy, targetExists: targetExists)) {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  static bool _isMacOSPlistFileValid(
    File plistFile, {
    bool Function(String targetPath)? targetExists,
  }) {
    try {
      final content = plistFile.readAsStringSync();
      if (isMacOSPlistDisabled(content)) return false;
      final target = parseMacOSPlistTargetPath(content);
      if (target.isEmpty) return false;
      if (targetExists != null) {
        return targetExists(target);
      }
      return File(target).existsSync() || Directory(target).existsSync();
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Linux Helpers
  // ---------------------------------------------------------------------------

  static String resolveLinuxAutostartDir(Map<String, String> env) {
    final xdgConfig = env['XDG_CONFIG_HOME']?.trim() ?? '';
    if (xdgConfig.isNotEmpty && xdgConfig.startsWith('/')) {
      return path.posix.join(xdgConfig, 'autostart');
    }
    final home = env['HOME']?.trim() ?? '';
    if (home.isEmpty) {
      throw StateError('HOME environment variable is not set');
    }
    return path.posix.join(home, '.config', 'autostart');
  }

  static String resolveLinuxExecutablePath({
    required String resolvedExecutable,
    required Map<String, String> env,
  }) {
    final appImage = env['APPIMAGE']?.trim() ?? '';
    if (appImage.isNotEmpty && File(appImage).existsSync()) {
      return appImage;
    }
    return resolvedExecutable.trim();
  }

  /// Formats a command token according to the FreeDesktop Desktop Entry Exec
  /// quoting rules.
  static String quoteDesktopExecArg(String arg) {
    final fieldEscaped = arg.replaceAll('%', '%%');
    final needsQuotes = fieldEscaped.isEmpty ||
        fieldEscaped.contains("'") ||
        RegExp(r'[\s"\\`$><~|&;*?#()]').hasMatch(fieldEscaped);
    if (!needsQuotes) {
      return fieldEscaped;
    }
    final quotedInner = fieldEscaped
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll('`', r'\`')
        .replaceAll(r'$', r'\$');
    return '"$quotedInner"';
  }

  static String buildLinuxDesktopContent({
    required String executablePath,
    List<String> args = const [AppArgs.launchStartup],
    String appDisplayName = 'Wmimo',
    String iconName = 'wmimo',
  }) {
    final execTokens = <String>[
      quoteDesktopExecArg(executablePath),
      ...args.where((a) => a.isNotEmpty).map(quoteDesktopExecArg),
    ];
    final execLine = execTokens.join(' ');
    final includeTryExec =
        executablePath.isNotEmpty &&
        !RegExp(r'\s').hasMatch(executablePath) &&
        !executablePath.contains('%');

    final buf = StringBuffer()
      ..writeln('[Desktop Entry]')
      ..writeln('Version=1.0')
      ..writeln('Type=Application')
      ..writeln('Name=$appDisplayName')
      ..writeln('GenericName=$appDisplayName')
      ..writeln('Comment=$appDisplayName Proxy Client')
      ..writeln('Exec=$execLine');
    if (includeTryExec) {
      buf.writeln('TryExec=$executablePath');
    }
    buf
      ..writeln('Icon=$iconName')
      ..writeln('Terminal=false')
      ..writeln('StartupNotify=false')
      ..writeln('StartupWMClass=wmimo')
      ..writeln('Categories=Network;')
      ..writeln('Hidden=false')
      ..writeln('NoDisplay=false')
      ..writeln('X-GNOME-Autostart-enabled=true')
      ..writeln('X-GNOME-Autostart-Delay=3')
      ..writeln('X-KDE-autostart-after=panel');
    return buf.toString();
  }

  static String parseLinuxDesktopExecExecutable(String execValue) {
    final s = execValue.trimLeft();
    if (s.isEmpty) return '';

    final buf = StringBuffer();
    var i = 0;
    if (s[0] == '"') {
      i = 1;
      while (i < s.length) {
        final ch = s[i];
        if (ch == r'\' && i + 1 < s.length) {
          buf.write(s[i + 1]);
          i += 2;
          continue;
        }
        if (ch == '"') {
          break;
        }
        buf.write(ch);
        i++;
      }
    } else {
      while (i < s.length) {
        final ch = s[i];
        if (ch == ' ' || ch == '\t') {
          break;
        }
        if (ch == r'\' && i + 1 < s.length) {
          buf.write(s[i + 1]);
          i += 2;
          continue;
        }
        buf.write(ch);
        i++;
      }
    }
    return buf.toString().replaceAll('%%', '%');
  }

  static bool isLinuxDesktopContentEnabled(
    String content, {
    bool Function(String path)? fileExists,
  }) {
    var foundDesktopEntry = false;
    var inDesktopEntry = false;
    var hidden = false;
    bool? gnomeEnabled;
    String? execValue;

    for (final rawLine in const LineSplitter().convert(content)) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('[') && line.endsWith(']')) {
        if (inDesktopEntry) break;
        inDesktopEntry = (line == '[Desktop Entry]');
        if (inDesktopEntry) foundDesktopEntry = true;
        continue;
      }
      if (!inDesktopEntry) continue;

      final eqIdx = line.indexOf('=');
      if (eqIdx <= 0) continue;
      final key = line.substring(0, eqIdx).trim();
      final val = line.substring(eqIdx + 1).trim();
      if (key == 'Hidden') {
        hidden = val.toLowerCase() == 'true';
      } else if (key == 'X-GNOME-Autostart-enabled') {
        gnomeEnabled = val.toLowerCase() == 'true';
      } else if (key == 'Exec') {
        execValue = val;
      }
    }

    if (!foundDesktopEntry || hidden || gnomeEnabled == false || execValue == null) {
      return false;
    }

    final exePath = parseLinuxDesktopExecExecutable(execValue);
    if (exePath.isEmpty) return false;
    if (exePath.startsWith('/')) {
      final checker = fileExists ?? (String p) => File(p).existsSync();
      return checker(exePath);
    }
    return true;
  }

  static List<File> _legacyLinuxFiles(String autostartDir, String? legacyAppName) {
    final names = <String>{'wmimo.desktop', 'Wmimo.desktop'};
    final extra = legacyAppName?.trim() ?? '';
    if (extra.isNotEmpty) {
      names.add('$extra.desktop');
    }
    names.remove(kLinuxDesktopFileName);
    return names.map((n) => File(path.posix.join(autostartDir, n))).toList();
  }

  static Future<ReturnResultError?> enableLinux({
    required String resolvedExecutable,
    required Map<String, String> env,
    String? legacyAppName,
    List<String> args = const [AppArgs.launchStartup],
  }) async {
    try {
      final exePath = resolveLinuxExecutablePath(
        resolvedExecutable: resolvedExecutable,
        env: env,
      );
      if (exePath.isEmpty || !File(exePath).existsSync()) {
        return ReturnResultError('Executable not found: $exePath');
      }
      final dirPath = resolveLinuxAutostartDir(env);
      final desktopFile = File(path.posix.join(dirPath, kLinuxDesktopFileName));
      final content = buildLinuxDesktopContent(
        executablePath: exePath,
        args: args,
      );
      _writeFileAtomic(desktopFile, content);
      _deleteFiles(_legacyLinuxFiles(dirPath, legacyAppName));
      return null;
    } catch (e) {
      return ReturnResultError(e.toString());
    }
  }

  static Future<ReturnResultError?> disableLinux({
    required Map<String, String> env,
    String? legacyAppName,
  }) async {
    try {
      final dirPath = resolveLinuxAutostartDir(env);
      final canonical = File(path.posix.join(dirPath, kLinuxDesktopFileName));
      _deleteFiles([canonical, ..._legacyLinuxFiles(dirPath, legacyAppName)]);
      return null;
    } catch (e) {
      return ReturnResultError(e.toString());
    }
  }

  static bool isLinuxEnabled({
    required Map<String, String> env,
    String? legacyAppName,
    bool Function(String path)? fileExists,
  }) {
    try {
      final dirPath = resolveLinuxAutostartDir(env);
      final canonical = File(path.posix.join(dirPath, kLinuxDesktopFileName));
      if (canonical.existsSync()) {
        return isLinuxDesktopContentEnabled(
          canonical.readAsStringSync(),
          fileExists: fileExists,
        );
      }
      for (final legacy in _legacyLinuxFiles(dirPath, legacyAppName)) {
        if (legacy.existsSync() &&
            isLinuxDesktopContentEnabled(
              legacy.readAsStringSync(),
              fileExists: fileExists,
            )) {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  // ---------------------------------------------------------------------------
  // Internal File Helpers
  // ---------------------------------------------------------------------------

  static void _writeFileAtomic(File targetFile, String content) {
    if (!targetFile.parent.existsSync()) {
      targetFile.parent.createSync(recursive: true);
    }
    final tmpFile = File(
      '${targetFile.path}.tmp.${pid}_${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      tmpFile.writeAsStringSync(content, flush: true);
      tmpFile.renameSync(targetFile.path);
    } catch (_) {
      try {
        if (tmpFile.existsSync()) tmpFile.deleteSync();
      } catch (_) {}
      rethrow;
    }
  }

  static void _deleteFiles(List<File> files) {
    for (final file in files) {
      try {
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (_) {}
    }
  }
}
