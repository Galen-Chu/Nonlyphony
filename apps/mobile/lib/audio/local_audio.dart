/// 離線音檔（T2.15、NFR-13／FR-17.AC-3）：收藏時下載 1.0x 音檔存本機；
/// 離線時播放優先用本機檔（其他語速仍需連線）。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../state/session.dart';
import 'device_speech.dart';

class LocalAudioStore {
  LocalAudioStore(this._dir);

  /// 未接線時的停用實例（不讀不寫——離線功能靜默關閉，線上行為不變）
  LocalAudioStore.disabled() : _dir = null;

  final Directory? _dir;

  /// 是否已接線（未接線時離線下載與本機播放皆靜默關閉）
  bool get isEnabled => _dir != null;

  /// 1.0x 快取檔（離線複習與跟讀對照用）
  File fileFor(String variantId) {
    final dir = _dir;
    if (dir == null) throw StateError('LocalAudioStore 未接線（disabled）');
    return File(p.join(dir.path, 'audio', 'v-$variantId-1.0x.mp3'));
  }

  Uri? uriFor(String variantId) {
    final dir = _dir;
    if (dir == null) return null;
    final f = File(p.join(dir.path, 'audio', 'v-$variantId-1.0x.mp3'));
    return f.existsSync() ? f.uri : null;
  }

  Future<void> save(String variantId, Uint8List bytes) async {
    final dir = _dir;
    if (dir == null) return;
    final f = File(p.join(dir.path, 'audio', 'v-$variantId-1.0x.mp3'));
    await f.parent.create(recursive: true);
    await f.writeAsBytes(bytes, flush: true);
  }

  /// 測試輔助：清除全部快取
  Future<void> clear() async {
    final dir = _dir;
    if (dir == null) return;
    final cache = Directory(p.join(dir.path, 'audio'));
    if (cache.existsSync()) await cache.delete(recursive: true);
  }
}

/// 本機音檔儲存（main() 以應用程式支援目錄覆寫；測試注入暫存目錄）
final localAudioProvider = Provider<LocalAudioStore>(
  (ref) => LocalAudioStore.disabled(),
);

/// 播放位址解析：1.0x 且本機有檔 → file://；否則伺服器；
/// 離線且無快取時以裝置端引擎合成（FR-27.AC-1，語言已安裝才可用）。
class AudioResolver {
  AudioResolver(this._ref);

  final Ref _ref;

  Future<Uri?> resolve(
    String variantId, {
    required double speed,
    String? text,
    String? lang,
  }) async {
    if (speed == 1.0) {
      final local = _ref.read(localAudioProvider).uriFor(variantId);
      if (local != null) return local;
    }
    try {
      final api = _ref.read(apiProvider);
      final token = await _ref.read(tokenProvider.future);
      return await api.audioUrl(variantId, speed: speed, token: token);
    } on Exception {
      return await _deviceSynthesize(variantId, text: text, lang: lang);
    }
  }

  /// FR-27：離線後備——裝置端 TTS 合成到本機快取（1.0x）。
  /// 引擎不支援該語言 → null（AC-2：線上流程本就以伺服器為主）。
  Future<Uri?> _deviceSynthesize(String variantId, {String? text, String? lang}) async {
    if (text == null || lang == null || text.isEmpty) return null;
    final store = _ref.read(localAudioProvider);
    if (!store.isEnabled) return null;
    // 與伺服器音檔分開存放，否則伺服器恢復後仍會一直播裝置合成音
    final key = 'dev-$variantId';
    final cached = store.uriFor(key);
    if (cached != null) return cached;
    final tts = _ref.read(deviceTtsProvider);
    try {
      if (!await tts.isLanguageAvailable(lang)) return null;
      await tts.synthesizeToFile(text, lang, store.fileFor(key).path);
    } on Exception {
      return null;
    }
    return store.uriFor(key);
  }

  /// FR-13.AC-2（ADR-012）：交錯模式的母語段——輸入語言非目標語言時原文
  /// 無 variant、無伺服器音檔，改以裝置端 TTS 合成並快取（同一句重播免再合成）。
  /// 裝置未安裝該語言語音包 → null（該段靜默略過）。
  Future<Uri?> resolveSource(String text, String lang) async {
    if (text.isEmpty) return null;
    final store = _ref.read(localAudioProvider);
    if (!store.isEnabled) return null;
    final key = 'src-${_sourceKey(text, lang)}';
    final cached = store.uriFor(key);
    if (cached != null) return cached;
    final tts = _ref.read(deviceTtsProvider);
    try {
      if (!await tts.isLanguageAvailable(lang)) return null;
      await tts.synthesizeToFile(text, lang, store.fileFor(key).path);
    } on Exception {
      return null;
    }
    return store.uriFor(key);
  }

  /// 裝置合成快取鍵："lang|text" 的 FNV-1a 雜湊（檔名安全、定長）
  static String _sourceKey(String text, String lang) {
    var h = 0xcbf29ce484222325;
    for (final c in '$lang|$text'.codeUnits) {
      h ^= c;
      h = (h * 0x100000001b3) & 0x7fffffffffffffff;
    }
    return h.toRadixString(16);
  }
}

final audioResolverProvider = Provider<AudioResolver>(AudioResolver.new);
