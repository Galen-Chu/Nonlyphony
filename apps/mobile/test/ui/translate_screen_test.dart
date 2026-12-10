/// T2.04：語音輸入（FR-05 AC-1/AC-2）——長按錄音→放開轉文字→偵測語言預設。
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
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
import 'package:nonlyphony/ui/translate_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRecorder implements RecorderSink {
  bool granted = true;
  int startCalls = 0;
  int stopCalls = 0;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<void> start() async => startCalls += 1;

  @override
  Future<Recording?> stop() async {
    stopCalls += 1;
    return Recording(path: 'input.m4a', bytes: Uint8List.fromList([1, 2, 3, 4]));
  }

  @override
  Stream<double> amplitude() => const Stream.empty();

  @override
  Future<void> playFile(String path) async {}

  @override
  Future<void> stopPlayback() async {}

  @override
  void dispose() {}
}

class _FakeApi implements NonlyphonyApi {
  final translateRequests = <TranslateRequest>[];
  final transcribeCalls = <Uint8List>[];
  Object Function()? transcribeError;

  @override
  Future<AsrResult> transcribe({
    required Uint8List audioBytes,
    required String token,
  }) async {
    if (transcribeError != null) throw transcribeError!();
    transcribeCalls.add(audioBytes);
    return const AsrResult(text: 'Hello world', detectedLang: 'en', confidence: 0.92);
  }

  @override
  Stream<SseEvent> translate(TranslateRequest req, {required String token}) async* {
    translateRequests.add(req);
    yield const SseEvent(
      event: 'detected',
      data: {'lang': 'en', 'confidence': 0.9, 'needs_confirmation': false},
    );
    yield const SseEvent(
      event: 'variant',
      data: {
        'lang': 'ja',
        'variant_id': 'v-ja-v',
        'text': 'ja-text',
        'register': 'neutral',
        'is_source': false,
        'cached': false,
      },
    );
    yield const SseEvent(event: 'done', data: {'phrase_id': 'p-v'});
  }

  @override
  Future<List<ConfusionHit>> getConfusions(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async =>
      const [];

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoopSink implements AudioSink {
  @override
  Future<void> play(Uri url, {required double speed}) async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

Future<SharedPreferences> seededPrefs() async {
  SharedPreferences.setMockInitialValues({
    'onboardingComplete': true,
    'nativeLang': 'zh-Hant',
    'targets': ['ja', 'en'],
    'api_device_id': 'device-t2-04',
  });
  return SharedPreferences.getInstance();
}

Widget app(SharedPreferences prefs, _FakeApi api, _FakeRecorder recorder) =>
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        recorderSinkProvider.overrideWithValue(recorder),
        audioSinkProvider.overrideWithValue(_NoopSink()),
        collectedVariantIdsProvider.overrideWith((ref) => Stream.value(const <String>{})),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        routes: {'/settings': (_) => const Scaffold()},
        home: const TranslateScreen(),
      ),
    );

Future<void> longPressMic(WidgetTester tester) async {
  final gesture = await tester.startGesture(tester.getCenter(find.byIcon(Icons.mic)));
  await tester.pump(const Duration(milliseconds: 700)); // 越過長按門檻
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FR-05.AC-1：長按錄音→放開→ASR 文字填入輸入框（可修改後送出）', (tester) async {
    final recorder = _FakeRecorder();
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, api, recorder));

    await longPressMic(tester);
    expect(recorder.startCalls, 1);
    expect(api.transcribeCalls, [Uint8List.fromList([1, 2, 3, 4])]);
    expect(find.text('Hello world'), findsOneWidget); // 填入輸入框

    // 可修改後送出（翻譯鈕已啟用）
    await tester.enterText(find.byType(TextField), 'Hello world edited');
    await tester.tap(find.widgetWithText(FilledButton, '翻譯'));
    await tester.pumpAndSettle();
    expect(api.translateRequests.single.text, 'Hello world edited');
  });

  testWidgets('FR-05.AC-2：偵測語言作為輸入語言預設值', (tester) async {
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, api, _FakeRecorder()));

    await longPressMic(tester);
    expect(find.text('偵測輸入語言：EN'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '翻譯'));
    await tester.pumpAndSettle();
    expect(api.translateRequests.single.sourceLang, 'en'); // sourceLang 預設＝ASR 偵測
  });

  testWidgets('麥克風未授權 → 提示且不開始錄音', (tester) async {
    final recorder = _FakeRecorder()..granted = false;
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, api, recorder));

    await longPressMic(tester);
    expect(recorder.startCalls, 0);
    expect(api.transcribeCalls, isEmpty);
    expect(find.text('需要麥克風權限才能語音輸入'), findsOneWidget);
  });

  testWidgets('ASR 失敗 → 顯示失敗提示、輸入框不變', (tester) async {
    final api = _FakeApi()..transcribeError = () => ApiException(503, 'asr failed');
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, api, _FakeRecorder()));

    await longPressMic(tester);
    expect(find.text('語音辨識失敗，請再試一次'), findsOneWidget);
    expect(find.text('Hello world'), findsNothing);
  });
}
