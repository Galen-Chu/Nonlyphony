/// 跟讀錄音抽象（T1.12、FR-14）：錄音 ≤15 秒、權限、本機回放。
/// 測試以假實作注入；裝置用 record 套件＋just_audio 回放。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';

class Recording {
  const Recording({required this.path, required this.bytes});

  final String path;
  final Uint8List bytes;
}

abstract class RecorderSink {
  /// FR-14.AC-5：麥克風授權（未授權由 UI 引導）
  Future<bool> hasPermission();

  Future<void> start();

  /// 結束錄音；未在錄音或失敗回傳 null
  Future<Recording?> stop();

  /// 0–1 音量（UI 波形；實作可為空串流）
  Stream<double> amplitude();

  /// 結束進行中的錄音並刪除本機的所有錄音檔（錄音用完即刪，ADR-011）
  Future<void> discard();

  /// 回放自己的錄音（409 不支援評分時的對照模式，FR-14.AC-3）
  Future<void> playFile(String path);

  Future<void> stopPlayback();

  void dispose();
}

const _filePrefix = 'nonlyphony-shadow-';

/// 音量條的下限：一般說話約 -30～-10 dBFS，-60 以下視為無聲
const _silenceDbfs = -60.0;

/// 分貝（dBFS，0 為最大聲、越小越安靜）→ 0–1 音量。
double normalizeDbfs(double dbfs) {
  if (dbfs.isNaN) return 0;
  return ((dbfs - _silenceDbfs) / -_silenceDbfs).clamp(0.0, 1.0);
}

/// 刪除 [dir] 內本 App 的錄音檔（含先前異常結束遺留的）。
Future<void> deleteRecordings(Directory dir) async {
  if (!dir.existsSync()) return;
  await for (final entry in dir.list()) {
    if (entry is! File || !p.basename(entry.path).startsWith(_filePrefix)) continue;
    try {
      await entry.delete();
    } on FileSystemException {
      // 檔案已不存在或使用中：下次錄音前會再清一次
    }
  }
}

class RecordSink implements RecorderSink {
  RecordSink() : _recorder = AudioRecorder();

  final AudioRecorder _recorder;
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<void> start() async {
    final dir = Directory.systemTemp;
    await deleteRecordings(dir);
    final path =
        '${dir.path}/$_filePrefix${DateTime.now().microsecondsSinceEpoch}.m4a';
    // 16 kHz mono（openapi：WAV 或 Opus ≤15s；此處 m4a/AAC 為行動裝置通用格式）
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, sampleRate: 16000, numChannels: 1),
      path: path,
    );
  }

  @override
  Future<Recording?> stop() async {
    final path = await _recorder.stop();
    if (path == null) return null;
    final bytes = await File(path).readAsBytes();
    return Recording(path: path, bytes: bytes);
  }

  @override
  Stream<double> amplitude() =>
      _recorder.onAmplitudeChanged(const Duration(milliseconds: 100)).map(
            (a) => normalizeDbfs(a.current),
          );

  @override
  Future<void> discard() async {
    if (await _recorder.isRecording()) await _recorder.cancel();
    await deleteRecordings(Directory.systemTemp);
  }

  @override
  Future<void> playFile(String path) async {
    await _player.setFilePath(path);
    await _player.play();
  }

  @override
  Future<void> stopPlayback() => _player.stop();

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}

final recorderSinkProvider = Provider<RecorderSink>(
  (ref) {
    final sink = RecordSink();
    ref.onDispose(sink.dispose);
    return sink;
  },
);
