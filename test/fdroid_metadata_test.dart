import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wmimo/app/modules/auto_update_manager.dart';
import 'package:wmimo/app/utils/app_distribution.dart';

(int width, int height) _readPngDimensions(File file) {
  final bytes = file.readAsBytesSync();
  expect(bytes.length, greaterThanOrEqualTo(24), reason: '${file.path} is too small to be a PNG');
  final pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  expect(bytes.sublist(0, 8), pngSignature, reason: '${file.path} must have a valid PNG signature');
  final byteData = ByteData.sublistView(bytes);
  final width = byteData.getUint32(16, Endian.big);
  final height = byteData.getUint32(20, Endian.big);
  return (width, height);
}

String _readPubspecBuildNumber() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final match = RegExp(r'^version:\s*([^\s+#]+)\+(\d+)', multiLine: true).firstMatch(pubspec);
  expect(match, isNotNull, reason: 'pubspec.yaml must declare version: <name>+<buildNumber>');
  return match!.group(2)!;
}

void main() {
  group('F-Droid / IzzyOnDroid Readiness Tests', () {
    test('build.gradle.kts disables dependenciesInfo and configures fdroid flavor', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains('dependenciesInfo'));
      expect(gradle, contains('includeInApk = false'));
      expect(gradle, contains('includeInBundle = false'));
      expect(gradle, contains('create("standard")'));
      expect(gradle, contains('create("fdroid")'));
      expect(gradle, contains('isFdroidBuild'));
    });

    test('AndroidManifest.xml has no Crashlytics tag and fdroid manifest strips self-install permissions', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, isNot(contains('firebase_crashlytics')));

      final fdroidManifest = File('android/app/src/fdroid/AndroidManifest.xml').readAsStringSync();
      expect(fdroidManifest, contains('<uses-permission'));
      expect(fdroidManifest, contains('<uses-permission-sdk-23'));
      expect(fdroidManifest, contains('android.permission.REQUEST_INSTALL_PACKAGES'));
      expect(fdroidManifest, contains('tools:node="remove"'));
    });

    test('Release workflow targets standard Android flavor', () {
      final workflow = File('.github/workflows/release.yml').readAsStringSync();
      expect(workflow, contains('--flavor standard'));
      expect(workflow, contains('app-arm64-v8a-standard-release.apk'));
      expect(workflow, contains('app-armeabi-v7a-standard-release.apk'));
      expect(workflow, contains('app-x86_64-standard-release.apk'));
      expect(workflow, contains('app-standard-release.apk'));
    });

    test('AppDistribution.isFdroid disables AutoUpdateManager cleanly', () async {
      addTearDown(() => AppDistribution.setDebugOverrideForTest(null));

      AppDistribution.setDebugOverrideForTest(true);
      expect(AppDistribution.isFdroid, isTrue);
      expect(AutoUpdateManager.isSupport(), isFalse);

      await AutoUpdateManager.init();
      final result = await AutoUpdateManager.check(force: true);
      expect(result.status, AutoUpdateCheckStatus.alreadyLatest);
      expect(result.versionCheck.newVersion, isFalse);
    });

    test('Pure-Dart FOSS stubs exist without native/JitPack dependencies', () {
      final jsStubPubspec = File('third_party/flutter_js_fdroid_stub/pubspec.yaml').readAsStringSync();
      expect(jsStubPubspec, contains('name: flutter_js'));
      expect(jsStubPubspec, isNot(contains('jitpack')));
      expect(Directory('third_party/flutter_js_fdroid_stub/android').existsSync(), isFalse);

      final jsStubDart = File('third_party/flutter_js_fdroid_stub/lib/flutter_js.dart').readAsStringSync();
      expect(jsStubDart, contains('class JsEvalResult'));
      expect(jsStubDart, contains('abstract class JavascriptRuntime'));
      expect(jsStubDart, contains('getJavascriptRuntime'));
      expect(jsStubDart, contains('UnsupportedError'));

      final installerStubPubspec = File('third_party/app_installer_fdroid_stub/pubspec.yaml').readAsStringSync();
      expect(installerStubPubspec, contains('name: app_installer'));
      expect(Directory('third_party/app_installer_fdroid_stub/android').existsSync(), isFalse);

      final installerStubDart = File('third_party/app_installer_fdroid_stub/lib/app_installer.dart').readAsStringSync();
      expect(installerStubDart, contains('class AppInstaller'));
      expect(installerStubDart, contains('installApk'));
      expect(installerStubDart, contains('UnsupportedError'));
    });

    test('F-Droid build scripts, recipe, and submission docs contain required configuration', () {
      final prepScript = File('tool/prepare_fdroid_source.sh').readAsStringSync();
      expect(prepScript, contains('flutter_js_fdroid_stub'));
      expect(prepScript, contains('app_installer_fdroid_stub'));
      expect(prepScript, contains('--strip-asn'));

      final buildCoreScript = File('tool/build_mihomo_android.sh').readAsStringSync();
      expect(buildCoreScript, contains('CGO_ENABLED=1'));
      expect(buildCoreScript, contains('GOOS=android'));
      expect(buildCoreScript, contains('with_gvisor'));

      final recipe = File('fdroid/com.wmimo.app.yml').readAsStringSync();
      expect(recipe, contains('--flavor fdroid'));
      expect(recipe, contains('--dart-define=FDROID=true'));
      expect(recipe, contains('tool/prepare_fdroid_source.sh'));
      expect(recipe, contains('tool/build_mihomo_android.sh'));

      expect(File('dev-docs/FDROID_SUBMISSION.md').existsSync(), isTrue);
    });

    test('Fastlane metadata exists for en-US and zh-CN within length limits', () {
      final versionCode = _readPubspecBuildNumber();

      for (final locale in ['en-US', 'zh-CN']) {
        final base = 'fastlane/metadata/android/$locale';
        final title = File('$base/title.txt').readAsStringSync().trim();
        final shortDesc = File('$base/short_description.txt').readAsStringSync().trim();
        final fullDesc = File('$base/full_description.txt').readAsStringSync().trim();
        final changelog = File('$base/changelogs/$versionCode.txt').readAsStringSync().trim();

        expect(title, isNotEmpty, reason: '$locale title.txt must not be empty');
        expect(title.length, lessThanOrEqualTo(50), reason: '$locale title.txt exceeds 50 chars');

        expect(shortDesc, isNotEmpty, reason: '$locale short_description.txt must not be empty');
        expect(shortDesc.contains('\n'), isFalse, reason: '$locale short_description.txt must be single line');
        expect(shortDesc.length, lessThanOrEqualTo(80), reason: '$locale short_description.txt exceeds 80 chars');

        expect(fullDesc, isNotEmpty, reason: '$locale full_description.txt must not be empty');
        expect(fullDesc.length, lessThanOrEqualTo(4000), reason: '$locale full_description.txt exceeds 4000 chars');

        expect(changelog, isNotEmpty, reason: '$locale changelogs/$versionCode.txt must not be empty');
        expect(changelog.length, lessThanOrEqualTo(500), reason: '$locale changelogs/$versionCode.txt exceeds 500 chars');
      }
    });

    test('Fastlane graphics meet expected PNG dimensions', () {
      final iconFile = File('fastlane/metadata/android/en-US/images/icon.png');
      final featureFile = File('fastlane/metadata/android/en-US/images/featureGraphic.png');

      expect(iconFile.existsSync(), isTrue);
      expect(featureFile.existsSync(), isTrue);

      expect(_readPngDimensions(iconFile), (512, 512));
      expect(_readPngDimensions(featureFile), (1024, 500));
    });
  });
}
