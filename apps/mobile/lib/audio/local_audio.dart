/// 離線音檔（T2.15、NFR-13／FR-17.AC-3）：收藏時下載 1.0x 音檔存本機；
/// 離線時播放優先用本機檔（其他語速仍需連線）。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../state/session.dart';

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

/// 播放位址解析：1.0x 且本機有檔 → file://（離線可用）；否則向伺服器取得
class AudioResolver {
  AudioResolver(this._ref);

  final Ref _ref;

  Future<Uri?> resolve(String variantId, {required double speed}) async {
    if (speed == 1.0) {
      final local = _ref.read(localAudioProvider).uriFor(variantId);
      if (local != null) return local;
    }
    try {
      final api = _ref.read(apiProvider);
      final token = await _ref.read(tokenProvider.future);
      return await api.audioUrl(variantId, speed: speed, token: token);
    } on Exception {
      return null; // 離線且無本機檔
    }
  }
}

final audioResolverProvider = Provider<AudioResolver>(AudioResolver.new);
