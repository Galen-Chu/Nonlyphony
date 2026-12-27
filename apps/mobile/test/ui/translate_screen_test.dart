/// T2.04：語音輸入（FR-05 AC-1/AC-2）——長按錄音→放開轉文字→偵測語言預設。
library;

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/audio_sink.dart';
import 'package:nonlyphony/audio/device_speech.dart';
import 'package:nonlyphony/audio/recorder.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/playback.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/translate_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRecorder implements RecorderSink {
  int discardCalls = 0;

  @override
  Future<void> discard() async => discardCalls += 1;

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

/// T3.03：裝置端 ASR fake——emit() 模擬 live 辨識結果
class _FakeDeviceAsr implements DeviceAsr {
  _FakeDeviceAsr({this.ready = true});

  bool ready;
  String? startedLang;
  int startCalls = 0;
  int stopCalls = 0;
  void Function(String words)? _onResult;

  @override
  Future<bool> initialize() async => ready;

  @override
  bool get available => ready;

  @override
  void start({
    required String lang,
    required void Function(String words) onResult,
  }) {
    startCalls += 1;
    startedLang = lang;
    _onResult = onResult;
  }

  @override
  Future<void> stop() async {
    stopCalls += 1;
    _onResult = null;
  }

  void emit(String words) => _onResult?.call(words);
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

Widget _app(SharedPreferences prefs, _FakeApi api, _FakeRecorder recorder,
        {DeviceAsr? deviceAsr}) =>
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        // 預設裝置端 ASR 不可用：既有測試走伺服器流程
        deviceAsrProvider.overrideWithValue(
            deviceAsr ?? _FakeDeviceAsr(ready: false)),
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
    await tester.pumpWidget(_app(prefs, api, recorder));

    await longPressMic(tester);
    expect(recorder.startCalls, 1);
    expect(api.transcribeCalls, [Uint8List.fromList([1, 2, 3, 4])]);
    expect(find.text('Hello world'), findsOneWidget); // 填入輸入框
    expect(recorder.discardCalls, 1); // 讀入後不留錄音檔（ADR-011）

    // 可修改後送出（翻譯鈕已啟用）
    await tester.enterText(find.byType(TextField), 'Hello world edited');
    await tester.tap(find.widgetWithText(FilledButton, '翻譯'));
    await tester.pumpAndSettle();
    expect(api.translateRequests.single.text, 'Hello world edited');
  });

  testWidgets('FR-05.AC-2：偵測語言作為輸入語言預設值', (tester) async {
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(_app(prefs, api, _FakeRecorder()));

    await longPressMic(tester);
    expect(find.text('偵測輸入語言：EN'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '翻譯'));
    await tester.pumpAndSettle();
    expect(api.translateRequests.single.sourceLang, 'en'); // sourceLang 預設＝ASR 偵測
  });

  testWidgets('FR-26.AC-4：未設定伺服器 → 顯示提示；設定後消失', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(_app(prefs, _FakeApi(), _FakeRecorder()));
    await tester.pumpAndSettle();
    expect(find.text('尚未設定伺服器，無法翻譯。'), findsOneWidget);

    await prefs.setString('server_base_url', 'https://a.com/v1');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(prefs, _FakeApi(), _FakeRecorder()));
    await tester.pumpAndSettle();
    expect(find.text('尚未設定伺服器，無法翻譯。'), findsNothing);
  });

  testWidgets('麥克風未授權 → 提示且不開始錄音', (tester) async {
    final recorder = _FakeRecorder()..granted = false;
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(_app(prefs, api, recorder));

    await longPressMic(tester);
    expect(recorder.startCalls, 0);
    expect(api.transcribeCalls, isEmpty);
    expect(find.text('需要麥克風權限才能語音輸入'), findsOneWidget);
  });

  testWidgets('ASR 失敗 → 顯示失敗提示、輸入框不變', (tester) async {
    final api = _FakeApi()..transcribeError = () => ApiException(503, 'asr failed');
    final prefs = await seededPrefs();
    await tester.pumpWidget(_app(prefs, api, _FakeRecorder()));

    await longPressMic(tester);
    expect(find.text('語音辨識失敗，請再試一次'), findsOneWidget);
    expect(find.text('Hello world'), findsNothing);
  });

  testWidgets('FR-27.AC-1：裝置端 ASR 可用 → 離線邊聽邊轉，放開填入輸入框', (tester) async {
    final asr = _FakeDeviceAsr();
    final recorder = _FakeRecorder();
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(_app(prefs, api, recorder, deviceAsr: asr));

    final gesture = await tester.startGesture(tester.getCenter(find.byIcon(Icons.mic)));
    await tester.pump(const Duration(milliseconds: 700)); // 越過長按門檻
    expect(asr.startCalls, 1);
    expect(asr.startedLang, 'zh-Hant'); // 尚無偵測語言 → 預設介面語言
    asr.emit('こんにちは世界'); // live 辨識結果
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('こんにちは世界'), findsOneWidget); // 填入輸入框
    expect(recorder.startCalls, 0); // 不經錄音檔
    expect(api.transcribeCalls, isEmpty); // 不上傳伺服器（離線可用）
    expect(asr.stopCalls, 1);
  });

  testWidgets('FR-27.AC-2：裝置端 ASR 初始化失敗 → 退回錄音＋伺服器轉寫', (tester) async {
    final asr = _FakeDeviceAsr()..ready = false;
    final recorder = _FakeRecorder();
    final api = _FakeApi();
    final prefs = await seededPrefs();
    await tester.pumpWidget(_app(prefs, api, recorder, deviceAsr: asr));

    await longPressMic(tester);
    expect(asr.startCalls, 0);
    expect(recorder.startCalls, 1);
    expect(api.transcribeCalls, [Uint8List.fromList([1, 2, 3, 4])]);
    expect(find.text('Hello world'), findsOneWidget);
  });
}
