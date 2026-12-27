/// T1.12：跟讀錄音與結果（FR-14 AC-1/2/3/5）。
library;

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/audio_sink.dart';
import 'package:nonlyphony/audio/recorder.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/playback.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRecorder implements RecorderSink {
  int discardCalls = 0;

  @override
  Future<void> discard() async => discardCalls += 1;

  bool permission = true;
  int startCalls = 0;
  Recording? next = Recording(path: 'rec.m4a', bytes: Uint8List.fromList([1, 2, 3]));
  final playedFiles = <String>[];

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<void> start() async => startCalls += 1;

  @override
  Future<Recording?> stop() async => next;

  @override
  Stream<double> amplitude() => const Stream.empty();

  @override
  Future<void> playFile(String path) async => playedFiles.add(path);

  @override
  Future<void> stopPlayback() async {}

  @override
  void dispose() {}
}

class _SinkSpy implements AudioSink {
  @override
  Future<void> play(Uri url, {required double speed}) async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

class _FakeApi implements NonlyphonyApi {
  _FakeApi({this.pronounceError, this.pronounceResult});

  final ApiException? pronounceError;
  final PronunciationResult? pronounceResult;
  final pronounceCalls = <({String variantId, Uint8List bytes, bool keepAudio})>[];

  @override
  Stream<SseEvent> translate(TranslateRequest req, {required String token}) async* {
    yield const SseEvent(
      event: 'detected',
      data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false},
    );
    yield const SseEvent(
      event: 'variant',
      data: {
        'lang': 'ja',
        'variant_id': 'v-ja-1',
        'text': '今日はいい天気です',
        'romanization': 'kyō wa ī tenki desu',
        'is_source': false,
        'cached': false,
      },
    );
    yield const SseEvent(event: 'done', data: {'phrase_id': 'p-1'});
  }

  @override
  Future<List<ConfusionHit>> getConfusions(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async =>
      const [];

  @override
  Future<Uri> audioUrl(String variantId, {required double speed, required String token}) async {
    return Uri.parse('https://s3.test/audio-$variantId.mp3');
  }

  @override
  Future<PronunciationResult> pronounce(
    String variantId, {
    required Uint8List audioBytes,
    bool keepAudio = false,
    required String token,
  }) async {
    pronounceCalls.add(
      (variantId: variantId, bytes: audioBytes, keepAudio: keepAudio),
    );
    if (pronounceError != null) throw pronounceError!;
    return pronounceResult ??
        const PronunciationResult(
          attemptId: 'a-1',
          grade: 'good',
          words: [
            WordScore(word: 'kyō', grade: 'great'),
            WordScore(word: 'wa', grade: 'good'),
            WordScore(word: 'tenki', grade: 'try_again'),
          ],
        );
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({
    'onboardingComplete': true,
    'targets': ['ja'],
    'api_device_id': 'd-1',
  });
  return SharedPreferences.getInstance();
}

Widget _app(SharedPreferences prefs, _FakeApi api, _FakeRecorder recorder) => ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        recorderSinkProvider.overrideWithValue(recorder),
        audioSinkProvider.overrideWithValue(_SinkSpy()),
        collectedVariantIdsProvider.overrideWith((ref) => Stream.value(const <String>{})),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: ResultsScreen(text: '今天天氣很好'),
      ),
    );

Future<void> _openShadow(WidgetTester tester, _FakeApi api, _FakeRecorder rec) async {
  final prefs = await _prefs();
  await tester.pumpWidget(_app(prefs, api, rec));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.record_voice_over));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FR-14.AC-1/2：錄音→上傳→整句等級＋逐詞（無分數）', (tester) async {
    final api = _FakeApi();
    final rec = _FakeRecorder();
    await _openShadow(tester, api, rec);

    expect(find.text('今日はいい天気です'), findsOneWidget);
    expect(find.text('kyō wa ī tenki desu'), findsOneWidget);
    expect(find.text('聽標準音'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    expect(rec.startCalls, 1);
    expect(find.byIcon(Icons.stop), findsOneWidget);
    expect(find.text('15 秒'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.stop));
    await tester.pumpAndSettle();

    // 上傳內容與 AC-4（不保存）
    expect(api.pronounceCalls, hasLength(1));
    expect(api.pronounceCalls.single.variantId, 'v-ja-1');
    expect(api.pronounceCalls.single.bytes, [1, 2, 3]);
    expect(api.pronounceCalls.single.keepAudio, isFalse);

    // 等級顯示（無分數）；逐詞等級以 Semantics 供無障礙讀取
    expect(find.text('不錯'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('再試一次')), findsOneWidget); // tenki 的色點
    semantics.dispose();
    expect(find.text('tenki'), findsOneWidget);
    expect(find.textContaining('97'), findsNothing);
    expect(find.text('再錄一次'), findsOneWidget);
  });

  testWidgets('FR-14.AC-3：409 → 回放對照模式', (tester) async {
    final api = _FakeApi(pronounceError: ApiException(409, 'pronunciation_unsupported'));
    final rec = _FakeRecorder();
    await _openShadow(tester, api, rec);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pumpAndSettle();

    expect(find.textContaining('暫不支援評分'), findsOneWidget);
    expect(find.text('很棒'), findsNothing);

    await tester.tap(find.text('回放我的錄音'));
    await tester.pumpAndSettle();
    expect(rec.playedFiles, ['rec.m4a']);

    // 離開畫面 → 停止錄音並刪除檔案（ADR-011）
    expect(rec.discardCalls, 0);
    await tester.pumpWidget(const SizedBox());
    expect(rec.discardCalls, 1);
  });

  testWidgets('FR-14.AC-5：麥克風未授權 → 引導＋可略過', (tester) async {
    final api = _FakeApi();
    final rec = _FakeRecorder()..permission = false;
    await _openShadow(tester, api, rec);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    expect(find.textContaining('麥克風權限'), findsOneWidget);
    expect(rec.startCalls, 0);
    expect(find.text('略過'), findsOneWidget);
  });

  testWidgets('上傳失敗 → 錯誤＋再錄一次', (tester) async {
    final api = _FakeApi(pronounceError: ApiException(500, 'boom'));
    final rec = _FakeRecorder();
    await _openShadow(tester, api, rec);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pumpAndSettle();

    expect(find.text('上傳失敗，請再試一次'), findsOneWidget);
    await tester.tap(find.text('再錄一次'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.mic), findsOneWidget);
  });

  testWidgets('T3.01（FR-15.AC-1）：錯誤音素標記＋「可能受 {lang} 影響」', (tester) async {
    final api = _FakeApi(
      pronounceResult: const PronunciationResult(
        attemptId: 'a-2',
        grade: 'try_again',
        words: [
          WordScore(
            word: 'joven',
            grade: 'try_again',
            phonemes: [
              PhonemeFeedback(expected: 'x', heard: 'x', ok: true),
              PhonemeFeedback(expected: 'm', heard: 'n', ok: false),
            ],
          ),
        ],
        influenceHint: InfluenceHint(lang: 'fr', ruleId: 'es-fr-pron-j'),
      ),
    );
    final rec = _FakeRecorder();
    await _openShadow(tester, api, rec);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pumpAndSettle();

    // 錯誤音素標記（底線＋ ✗→聽到的音）與正確音素並列
    expect(find.text('[x]'), findsOneWidget);
    expect(find.text('[m ✗→n]'), findsOneWidget);
    // 影響提示橫幅（語言以代碼顯示，NFR-12）
    expect(find.text('可能受 fr 影響'), findsOneWidget);
    // 無障礙：錯誤音素彙整於 Semantics
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('唸錯的音素')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('T3.02（FR-16.AC-1）：展開顯示使用者與標準音的音高曲線', (tester) async {
    final api = _FakeApi(
      pronounceResult: PronunciationResult(
        attemptId: 'a-3',
        grade: 'good',
        words: const [WordScore(word: 'hola', grade: 'good')],
        pitch: PitchCurves(
          frameMs: 20,
          user: List<double?>.generate(30, (i) => i == 0 || i == 29 ? null : 180.0 + i),
          standard: List<double?>.generate(30, (i) => i == 0 || i == 29 ? null : 200.0 + i),
        ),
      ),
    );
    final rec = _FakeRecorder();
    await _openShadow(tester, api, rec);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pumpAndSettle();

    // 預設收合：只有標題按鈕
    expect(find.text('音高曲線對照'), findsOneWidget);
    expect(find.byKey(const ValueKey('pitch-curve')), findsNothing);

    await tester.tap(find.text('音高曲線對照'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pitch-curve')), findsOneWidget);
    expect(find.text('我的音高'), findsOneWidget);
    expect(find.text('標準音'), findsOneWidget);

    // 再點收合
    await tester.tap(find.text('音高曲線對照'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pitch-curve')), findsNothing);
  });
}
