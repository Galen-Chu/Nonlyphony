/// 音檔播放抽象（T1.10、FR-12/13）：測試以假實作注入，裝置用 just_audio。
library;

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

abstract class AudioSink {
  /// 播放網址的音檔；完成（或被 [stop] 中斷）時回傳。
  /// [speed] 為使用者選的語速。
  Future<void> play(Uri url, {required double speed});

  /// 立即停止並讓進行中的 [play] 回傳。
  Future<void> stop();

  void dispose();
}

/// 播放器要套用的速度：伺服器音檔已依語速合成，只有本機 1.0x 檔需要變速。
double playerSpeedFor(Uri url, double speed) => url.isScheme('file') ? speed : 1.0;

/// 把伺服器音檔下載成暫存檔。
///
/// 由 App 下載而不是把網址交給系統播放器：Android 與 iOS 的播放器預設擋掉
/// http://，區網自架伺服器會無法播放。
Future<File> downloadForPlayback(http.Client client, Uri url, Directory dir) async {
  final resp = await client.get(url);
  if (resp.statusCode != 200) {
    throw HttpException('audio download failed: ${resp.statusCode}', uri: url);
  }
  final name = 'nonlyphony-play-${DateTime.now().microsecondsSinceEpoch}.mp3';
  return File(p.join(dir.path, name)).writeAsBytes(resp.bodyBytes, flush: true);
}

/// just_audio 實作：ExoPlayer 的 PlaybackParameters 改變速度時音高不變（FR-12.AC-2）。
class JustAudioSink implements AudioSink {
  JustAudioSink({http.Client? client})
      : _player = AudioPlayer(),
        _client = client ?? http.Client();

  final AudioPlayer _player;
  final http.Client _client;

  /// 每次 [play]／[stop] 遞增：下載期間被停止或取代的播放不可再出聲
  int _generation = 0;

  @override
  Future<void> play(Uri url, {required double speed}) async {
    final generation = ++_generation;
    if (url.isScheme('file')) {
      await _playFile(url.toFilePath(), speed: playerSpeedFor(url, speed));
      return;
    }
    final file = await downloadForPlayback(_client, url, Directory.systemTemp);
    try {
      if (generation != _generation) return;
      await _playFile(file.path, speed: playerSpeedFor(url, speed));
    } finally {
      if (file.existsSync()) await file.delete();
    }
  }

  Future<void> _playFile(String path, {required double speed}) async {
    await _player.setFilePath(path);
    await _player.setSpeed(speed); // pitch 獨立參數（預設 1）：變速不變調
    await _player.play();
  }

  @override
  Future<void> stop() {
    _generation++;
    return _player.stop();
  }

  @override
  void dispose() {
    _generation++;
    _player.dispose();
    _client.close();
  }
}
