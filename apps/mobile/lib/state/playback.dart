/// 播放狀態（T1.10、FR-12/FR-13）：單語播放、和聲播放（依序／交錯）、停止。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/audio_sink.dart';
import '../audio/local_audio.dart';
import '../ui/language_card.dart';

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

  /// FR-13.AC-1/2：和聲播放——依序或交錯（原文／母語 → 目標1 → 母語 → 目標2…）。
  /// sourceText/sourceLang（輸入句與輸入語言）：輸入語言非目標語言時原文無
  /// variant，交錯模式以裝置端 TTS 合成母語段（ADR-012）。
  Future<void> playHarmony(
    List<VariantView> views, {
    String? sourceText,
    String? sourceLang,
  }) =>
      _run(_harmonyOrder(views, sourceText: sourceText, sourceLang: sourceLang));

  List<VariantView> _harmonyOrder(
    List<VariantView> views, {
    String? sourceText,
    String? sourceLang,
  }) {
    // 呼叫端以設定順序傳入（FR-13.AC-1：依使用者語言順序）
    final targets = views.where((v) => !v.isSource).toList();
    var source = views.where((v) => v.isSource).firstOrNull;
    if (state.mode == HarmonyMode.interleaved &&
        source == null &&
        sourceText != null &&
        sourceText.isNotEmpty &&
        sourceLang != null) {
      // ADR-012：輸入語言非目標之一，沒有原文卡——以輸入句合成母語段
      source = VariantView(lang: sourceLang, text: sourceText, isSource: true);
    }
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
      final playable = view.variantId != null ||
          (view.isSource && (view.text?.isNotEmpty ?? false));
      if (!playable) continue;
      state = state.copyWith(playingLang: view.lang);
      final url = await _resolveFor(view);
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

  /// T2.15：1.0x 優先用本機離線檔（AudioResolver），其餘語速走伺服器；
  /// 離線後備由 T3.03 的裝置端合成處理。原文卡無 variant（輸入語言非目標）
  /// 時走裝置端合成（ADR-012）。
  Future<Uri?> _resolveFor(VariantView view) {
    final resolver = ref.read(audioResolverProvider);
    final id = view.variantId;
    if (id != null) {
      return resolver.resolve(id, speed: state.speed, text: view.text, lang: view.lang);
    }
    final text = view.text;
    if (view.isSource && text != null && text.isNotEmpty) {
      return resolver.resolveSource(text, view.lang);
    }
    return Future.value(null);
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
