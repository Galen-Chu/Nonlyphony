/// 裝置端語音（T3.03、FR-27）：OS 內建引擎的 TTS 與 ASR。
///
/// 離線可用性取決於裝置已安裝的語言包／語音引擎（規格「已下載裝置端
/// 模型」）；不支援的語言自動改用伺服器（AC-2）。插件包在介面後方，
/// 測試以 fake 注入。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// 語言代碼 → OS 引擎的 locale ID
String localeIdOf(String lang) => switch (lang) {
      'zh-Hant' => 'zh-TW',
      'en' => 'en-US',
      'ja' => 'ja-JP',
      'ko' => 'ko-KR',
      'es' => 'es-ES',
      'fr' => 'fr-FR',
      'de' => 'de-DE',
      _ => lang,
    };

/// 裝置端 TTS：合成到檔案（播放仍走 AudioSink，變速以原速檔為準——
/// OS 引擎的 speechRate 對應不上 0.5–1.5x 語速刻度時退回 1.0x 檔）。
abstract class DeviceTts {
  Future<bool> isLanguageAvailable(String lang);
  Future<Uri?> synthesizeToFile(String text, String lang, String outPath);
}

class FlutterTtsDeviceTts implements DeviceTts {
  FlutterTtsDeviceTts([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(1.0);
    _configured = true;
  }

  @override
  Future<bool> isLanguageAvailable(String lang) async {
    try {
      return await _tts.isLanguageAvailable(localeIdOf(lang)) == true;
    } on Object {
      // 插件邊界（未註冊頻道／平台不支援）視為不可用，走伺服器
      return false;
    }
  }

  @override
  Future<Uri?> synthesizeToFile(String text, String lang, String outPath) async {
    try {
      await _ensureConfigured();
      await _tts.setLanguage(localeIdOf(lang));
      // isFullPath=true：直接寫到指定路徑（App 的音檔快取）
      final result = await _tts.synthesizeToFile(text, outPath, true);
      if (result != 1) return null;
      return Uri.file(outPath);
    } on Object {
      return null;
    }
  }
}

/// 裝置端 ASR：邊聽邊轉文字（live 辨識，無檔案上傳）。
abstract class DeviceAsr {
  Future<bool> initialize();
  bool get available;
  void start({
    required String lang,
    required void Function(String words) onResult,
  });
  Future<void> stop();
}

class SpeechToTextDeviceAsr implements DeviceAsr {
  SpeechToTextDeviceAsr([SpeechToText? stt]) : _stt = stt ?? SpeechToText();

  final SpeechToText _stt;
  bool _initialized = false;

  @override
  bool get available => _initialized && _stt.isAvailable;

  @override
  Future<bool> initialize() async {
    if (_initialized) return _stt.isAvailable;
    try {
      _initialized = await _stt.initialize() == true;
    } on Object {
      // 插件邊界（未註冊頻道／平台不支援）視為不可用，走伺服器
      _initialized = false;
    }
    return _initialized;
  }

  @override
  void start({
    required String lang,
    required void Function(String words) onResult,
  }) {
    _stt.listen(
      listenOptions: SpeechListenOptions(localeId: localeIdOf(lang)),
      onResult: (event) => onResult(event.recognizedWords),
    );
  }

  @override
  Future<void> stop() => _stt.stop();
}

/// 裝置端語音 providers（測試以 fake 覆寫）
final deviceTtsProvider = Provider<DeviceTts>((ref) => FlutterTtsDeviceTts());
final deviceAsrProvider = Provider<DeviceAsr>((ref) => SpeechToTextDeviceAsr());
