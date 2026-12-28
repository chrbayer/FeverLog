import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the versionCode follows the version', () {
    final match = RegExp(r'^version: (\d+)\.(\d+)\.(\d+)\+(\d+)$',
            multiLine: true)
        .firstMatch(File('pubspec.yaml').readAsStringSync())!;
    final [major, minor, patch, code] =
        [for (var i = 1; i <= 4; i++) int.parse(match.group(i)!)];
    expect(code, major * 10000 + minor * 100 + patch);
  });

  test('health data stays out of the Android cloud backup', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:allowBackup="false"'));
  });

  test('development and release are separate apps, never debug-signed', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationIdSuffix = ".dev"'));
    expect(gradle, isNot(contains('getByName("debug")')));
  });

  test('the manifest fixes EnableHcpp instead of leaving it to Flutter', () {
    // Otherwise it depends on Flutter's channel, and F-Droid has none.
    expect(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        matches(RegExp(r'<meta-data\s+'
            r'android:name="io\.flutter\.embedding\.android\.EnableHcpp"\s+'
            r'android:value="false"\s*/>')));
  });

  test('the F-Droid recipe builds with the NDK the release uses', () {
    final ndk = RegExp(r'ndkVersion = "(.+)"')
        .firstMatch(File('android/app/build.gradle.kts').readAsStringSync())!
        .group(1);
    final recipe = File('fdroid/com.chrbayer.feverlog.yml').readAsStringSync();
    final named = RegExp(r'^    ndk: (.+)$', multiLine: true)
        .allMatches(recipe)
        .map((m) => m.group(1))
        .toList();
    expect(named, [ndk, ndk, ndk]);
  });

  test('both languages have the same texts', () {
    Set<String> keys(String language) =>
        (jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
                as Map<String, dynamic>)
            .keys
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('en'), keys('de'));
  });
}
