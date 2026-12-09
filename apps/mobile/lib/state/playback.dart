/// 播放狀態（T1.10、FR-12/FR-13）：單語播放、和聲播放（依序／交錯）、停止。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/audio_sink.dart';
import '../ui/language_card.dart';
import 'session.dart';

enum HarmonyMode { sequential, interleaved }

class PlaybackState {
  const PlaybackState({
    this.playingLang,
    this.speed = 1.0,
    this.mode = HarmonyMode.sequential,
  });

  /// 播放中的語言（卡片高亮）；null = 未播放
  final String? playingLang;
  final double speed;
  final HarmonyMode mode;

  PlaybackState copyWith({String? playingLang, double? speed, HarmonyMode? mode}) =>
      PlaybackState(
        playingLang: playingLang,
        speed: speed ?? this.speed,
        mode: mode ?? this.mode,
      );
}

const kAllowedSpeeds = [0.5, 0.75, 1.0, 1.25, 1.5]; // FR-12.AC-2

class PlaybackController extends Notifier<PlaybackState> {
  PlaybackController({this.gap = const Duration(milliseconds: 800)});

  /// FR-13.AC-2：交錯模式每段間隔 0.8 秒（測試注入 Duration.zero）
  final Duration gap;

  int _runId = 0;

  @override
  PlaybackState build() => const PlaybackState();

  AudioSink get _sink => ref.read(audioSinkProvider);

  void setSpeed(double speed) => state = state.copyWith(speed: speed);

  void setMode(HarmonyMode mode) => state = state.copyWith(mode: mode);

  /// FR-13.AC-3：立即停止（點任一卡片或停止鈕）
  Future<void> stop() async {
    if (_runId == 0) return; // 從未播放：不觸碰音效裝置
    _runId++;
    state = state.copyWith(playingLang: null);
    await _sink.stop();
  }

  /// FR-12.AC-1：單語播放
  Future<void> playOne(VariantView view) => _run([view]);

  /// FR-13.AC-1/2：和聲播放——依序或交錯（原文／母語 → 目標1 → 母語 → 目標2…）
  Future<void> playHarmony(List<VariantView> views) => _run(_harmonyOrder(views));

  List<VariantView> _harmonyOrder(List<VariantView> views) {
    // 呼叫端以設定順序傳入（FR-13.AC-1：依使用者語言順序）
    final targets = views.where((v) => !v.isSource).toList();
    final source = views.where((v) => v.isSource).firstOrNull;
    if (state.mode != HarmonyMode.interleaved || source == null) {
      return targets;
    }
    // 交錯：母語（原文）→ 目標1 → 母語 → 目標2…
    final order = <VariantView>[source];
    for (var i = 0; i < targets.length; i++) {
      order.add(targets[i]);
      if (i < targets.length - 1) order.add(source);
    }
    return order;
  }

  Future<void> _run(List<VariantView> order) async {
    if (order.isEmpty) return;
    final runId = ++_runId;
    for (var i = 0; i < order.length; i++) {
      if (_runId != runId) return; // 已被 stop 或新的播放取代
      final view = order[i];
      if (view.variantId == null) continue;
      state = state.copyWith(playingLang: view.lang);
      final url = await _resolveUrl(view.variantId!);
      if (_runId != runId) return;
      if (url == null) continue;
      try {
        await _sink.play(url, speed: state.speed);
      } on Exception {
        break; // 播放失敗：中止整串
      }
      if (i < order.length - 1 && gap > Duration.zero) {
        await Future<void>.delayed(gap);
      }
    }
    if (_runId == runId) state = state.copyWith(playingLang: null);
  }

  Future<Uri?> _resolveUrl(String variantId) async {
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      return await api.audioUrl(variantId, speed: state.speed, token: token);
    } on Exception {
      return null;
    }
  }
}

final audioSinkProvider = Provider<AudioSink>((ref) {
  final sink = JustAudioSink();
  ref.onDispose(sink.dispose);
  return sink;
});

final playbackProvider = NotifierProvider<PlaybackController, PlaybackState>(
  () => PlaybackController(),
);
