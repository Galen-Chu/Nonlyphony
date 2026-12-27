/// 平台設定防呆：權限與用途說明漏掉時，開發版正常、正式版才會壞。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android 正式版 manifest 宣告必要權限與語音服務查詢', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final name in [
      'android.permission.INTERNET',
      'android.permission.RECORD_AUDIO',
      'android.intent.action.TTS_SERVICE',
      'android.speech.RecognitionService',
    ]) {
      expect(manifest, contains('android:name="$name"'), reason: name);
    }
  });

  test('iOS Info.plist 填寫麥克風與語音辨識用途', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    for (final key in [
      'NSMicrophoneUsageDescription',
      'NSSpeechRecognitionUsageDescription',
    ]) {
      expect(
        plist,
        matches(RegExp('<key>$key</key>\\s*<string>[^<]+</string>')),
        reason: key,
      );
    }
  });
}
