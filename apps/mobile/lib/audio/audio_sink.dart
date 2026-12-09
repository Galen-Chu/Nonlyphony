/// 音檔播放抽象（T1.10、FR-12/13）：測試以假實作注入，裝置用 just_audio。
library;

import 'package:just_audio/just_audio.dart';

abstract class AudioSink {
  /// 播放網址的音檔；完成（或被 [stop] 中斷）時回傳。
  Future<void> play(Uri url, {required double speed});

  /// 立即停止並讓進行中的 [play] 回傳。
  Future<void> stop();

  void dispose();
}

/// just_audio 實作：ExoPlayer 的 PlaybackParameters 改變速度時音高不變（FR-12.AC-2）。
class JustAudioSink implements AudioSink {
  JustAudioSink() : _player = AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> play(Uri url, {required double speed}) async {
    await _player.setUrl(url.toString());
    await _player.setSpeed(speed); // pitch 獨立參數（預設 1）：變速不變調
    await _player.play();
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  void dispose() => _player.dispose();
}
