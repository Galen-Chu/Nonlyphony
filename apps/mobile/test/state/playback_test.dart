/// T1.10：播放控制器（FR-12 單語播放、FR-13 和聲播放與停止）。
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/audio_sink.dart';
import 'package:nonlyphony/audio/device_speech.dart';
import 'package:nonlyphony/audio/local_audio.dart';
import 'package:nonlyphony/state/playback.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/ui/language_card.dart';

class _FakeSink implements AudioSink {
  final plays = <({Uri url, double speed})>[];
  bool autoComplete = true;
  Completer<void>? _current;
  int stopCalls = 0;

  @override
  Future<void> play(Uri url, {required double speed}) {
    plays.add((url: url, speed: speed));
    if (autoComplete) return Future<void>.value();
    _current = Completer<void>();
    return _current!.future;
  }

  @override
  Future<void> stop() async {
    stopCalls += 1;
    if (_current != null && !_current!.isCompleted) _current!.complete();
    _current = null;
  }

  @override
  void dispose() {}
}

class _FakeApi implements NonlyphonyApi {
  final audioCalls = <(String, double)>[];

  @override
  Future<Uri> audioUrl(String variantId, {required double speed, required String token}) async {
    audioCalls.add((variantId, speed));
    return Uri.parse('https://s3.test/audio-$variantId.mp3');
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDeviceTts implements DeviceTts {
  _FakeDeviceTts({this.availableLangs = const {'zh-Hant'}});

  final Set<String> availableLangs;
  final synthesizeCalls = <(String, String)>[];

  @override
  Future<bool> isLanguageAvailable(String lang) async => availableLangs.contains(lang);

  @override
  Future<Uri?> synthesizeToFile(String text, String lang, String outPath) async {
    synthesizeCalls.add((lang, outPath));
    final f = File(outPath);
    await f.parent.create(recursive: true);
    await f.writeAsBytes([1, 2, 3], flush: true);
    return f.uri;
  }
}

VariantView _view(String lang, String id, {bool isSource = false}) => VariantView(
      lang: lang,
      variantId: id,
      text: 'text-$lang',
      status: VariantStatus.done,
      isSource: isSource,
    );

void main() {
  late _FakeSink sink;
  late _FakeApi api;
  late ProviderContainer container;

  setUp(() {
    sink = _FakeSink();
    api = _FakeApi();
    container = ProviderContainer(
      overrides: [
        audioSinkProvider.overrideWithValue(sink),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
    );
    addTearDown(container.dispose);
  });

  PlaybackController controller() => container.read(playbackProvider.notifier);
  PlaybackState state() => container.read(playbackProvider);

  test('FR-12.AC-1：單語播放取得 URL 後播放，速度傳遞', () async {
    await controller().playOne(_view('ja', 'v-ja'));
    expect(sink.plays.map((p) => p.url.toString()), ['https://s3.test/audio-v-ja.mp3']);
    expect(sink.plays.single.speed, 1.0);
    expect(api.audioCalls, [('v-ja', 1.0)]);
    expect(state().playingLang, isNull); // 播完清除
  });

  test('FR-12.AC-2：語速選項傳入 API 與播放器', () async {
    controller().setSpeed(1.5);
    await controller().playOne(_view('es', 'v-es'));
    expect(api.audioCalls.single.$2, 1.5);
    expect(sink.plays.single.speed, 1.5);
  });

  test('FR-13.AC-1：依序模式按傳入順序逐一播放', () async {
    await controller().playHarmony([_view('ja', 'v-ja'), _view('es', 'v-es')]);
    expect(
      sink.plays.map((p) => p.url.toString()).toList(),
      ['https://s3.test/audio-v-ja.mp3', 'https://s3.test/audio-v-es.mp3'],
    );
    expect(state().playingLang, isNull);
  });

  test('FR-13.AC-2：交錯模式 原文→目標1→原文→目標2', () async {
    controller().setMode(HarmonyMode.interleaved);
    await controller().playHarmony([
      _view('ja', 'v-ja'),
      _view('en', 'v-en'),
      _view('es', 'v-es', isSource: true), // 輸入語言＝目標之一（es）
    ]);
    expect(
      sink.plays.map((p) => p.url.toString()).toList(),
      [
        'https://s3.test/audio-v-es.mp3', // 原文／母語
        'https://s3.test/audio-v-ja.mp3',
        'https://s3.test/audio-v-es.mp3', // 母語
        'https://s3.test/audio-v-en.mp3',
      ],
    );
  });

  test('FR-13.AC-2：未提供輸入句時交錯退回依序（無母語段可合成）', () async {
    controller().setMode(HarmonyMode.interleaved);
    await controller().playHarmony([_view('ja', 'v-ja'), _view('en', 'v-en')]);
    expect(
      sink.plays.map((p) => p.url.toString()).toList(),
      ['https://s3.test/audio-v-ja.mp3', 'https://s3.test/audio-v-en.mp3'],
    );
  });

  test('ADR-012：輸入非目標語言時母語段以裝置端 TTS 合成交錯', () async {
    final tmp = await Directory.systemTemp.createTemp('nonlyphony-src-');
    addTearDown(() async {
      if (await tmp.exists()) await tmp.delete(recursive: true);
    });
    final tts = _FakeDeviceTts(); // 裝置已安裝 zh-Hant 語音
    final srcContainer = ProviderContainer(
      overrides: [
        audioSinkProvider.overrideWithValue(sink),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        localAudioProvider.overrideWithValue(LocalAudioStore(tmp)),
        deviceTtsProvider.overrideWithValue(tts),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
    );
    addTearDown(srcContainer.dispose);
    final src = srcContainer.read(playbackProvider.notifier);
    src.setMode(HarmonyMode.interleaved);
    await src.playHarmony(
      [_view('ja', 'v-ja'), _view('en', 'v-en')],
      sourceText: '你好世界',
      sourceLang: 'zh-Hant',
    );
    final urls = sink.plays.map((p) => p.url.toString()).toList();
    expect(urls.length, 4); // 母語 → ja → 母語 → en
    expect(urls[0].startsWith('file://'), isTrue, reason: '母語段是裝置合成檔');
    expect(urls[1], 'https://s3.test/audio-v-ja.mp3');
    expect(urls[2], urls[0], reason: '同一母語段重播用快取');
    expect(urls[3], 'https://s3.test/audio-v-en.mp3');
    expect(tts.synthesizeCalls.length, 1, reason: '只合成一次，其後用快取');
    expect(tts.synthesizeCalls.single.$1, 'zh-Hant');
  });

  test('ADR-012：裝置未裝該語言語音包 → 母語段靜默略過，目標照常', () async {
    final tmp = await Directory.systemTemp.createTemp('nonlyphony-src2-');
    addTearDown(() async {
      if (await tmp.exists()) await tmp.delete(recursive: true);
    });
    final srcContainer = ProviderContainer(
      overrides: [
        audioSinkProvider.overrideWithValue(sink),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        localAudioProvider.overrideWithValue(LocalAudioStore(tmp)),
        deviceTtsProvider.overrideWithValue(_FakeDeviceTts(availableLangs: {})),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
    );
    addTearDown(srcContainer.dispose);
    final src = srcContainer.read(playbackProvider.notifier);
    src.setMode(HarmonyMode.interleaved);
    await src.playHarmony(
      [_view('ja', 'v-ja'), _view('en', 'v-en')],
      sourceText: '你好世界',
      sourceLang: 'zh-Hant',
    );
    expect(
      sink.plays.map((p) => p.url.toString()).toList(),
      ['https://s3.test/audio-v-ja.mp3', 'https://s3.test/audio-v-en.mp3'],
    );
  });

  test('FR-13.AC-3：播放中停止 → 立即中斷且後續不播', () async {
    sink.autoComplete = false;
    final playing = controller().playHarmony([_view('ja', 'v-ja'), _view('en', 'v-en')]);
    await Future<void>.delayed(Duration.zero); // 讓第一段開始
    expect(state().playingLang, 'ja');
    await controller().stop();
    expect(state().playingLang, isNull);
    expect(sink.stopCalls, 1);
    await playing;
    expect(sink.plays.length, 1); // en 未播
  });

  test('播放中卡片高亮狀態輪替', () async {
    sink.autoComplete = false;
    final playing = controller().playHarmony([_view('ja', 'v-ja'), _view('en', 'v-en')]);
    await Future<void>.delayed(Duration.zero);
    expect(state().playingLang, 'ja');
    await controller().stop();
    await playing;
    expect(state().playingLang, isNull);
  });
}
