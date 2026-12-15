/// T2.10：AI 家教（FR-21 AC-1/AC-3）——串流回答、歷史續問、AI 標示。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/audio_sink.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/playback.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements NonlyphonyApi {
  final tutorCalls = <({String variantId, String question, List<({String role, String content})> history})>[];
  Object Function()? tutorError;

  @override
  Stream<SseEvent> askTutor({
    required String variantId,
    required String question,
    required List<({String role, String content})> history,
    required String token,
  }) async* {
    debugPrint('FAKE askTutor: $question');
    tutorCalls.add((variantId: variantId, question: question, history: history));
    if (tutorError != null) throw tutorError!();
    yield const SseEvent(event: 'delta', data: {'text': '日文的助詞 '});
    yield const SseEvent(event: 'delta', data: {'text': '用來標記主題。'});
    yield const SseEvent(event: 'done', data: {});
  }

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
        'variant_id': 'v-ja-t',
        'text': '今日はいい天気です',
        'is_source': false,
        'cached': false,
      },
    );
    yield const SseEvent(event: 'done', data: {'phrase_id': 'p-t'});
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

Future<void> _openTutor(WidgetTester tester, _FakeApi api) async {
  SharedPreferences.setMockInitialValues({
    'onboardingComplete': true,
    'nativeLang': 'zh-Hant',
    'targets': ['ja'],
    'api_device_id': 'device-t2-10',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        audioSinkProvider.overrideWithValue(_NoopSink()),
        collectedVariantIdsProvider.overrideWith((ref) => Stream.value(const <String>{})),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: ResultsScreen(text: '今天天氣很好'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('問家教'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FR-21.AC-1：提問 → 串流回答以母語呈現（variant 帶上）', (tester) async {
    final api = _FakeApi();
    await _openTutor(tester, api);

    expect(find.text('AI 家教'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'は 是什麼意思？');
    await tester.pump(); // 送出鈕啟用狀態重建
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();

    expect(api.tutorCalls.single.variantId, 'v-ja-t');
    expect(api.tutorCalls.single.question, 'は 是什麼意思？');
    expect(find.byKey(const ValueKey('tutor-answer')), findsOneWidget);
    expect(find.text('日文的助詞 用來標記主題。'), findsOneWidget);
  });

  testWidgets('FR-21.AC-3：回答顯示「機器產生，可能有誤」', (tester) async {
    final api = _FakeApi();
    await _openTutor(tester, api);
    await tester.enterText(find.byType(TextField), '為什麼？');
    await tester.pump(); // 送出鈕啟用狀態重建
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tutor-notice')), findsOneWidget);
  });

  testWidgets('續問帶上對話歷史（≤6 則）', (tester) async {
    final api = _FakeApi();
    await _openTutor(tester, api);
    await tester.enterText(find.byType(TextField), '第一問');
    await tester.pump(); // 送出鈕啟用狀態重建
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '第二問');
    await tester.pump();
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();

    expect(api.tutorCalls, hasLength(2));
    expect(api.tutorCalls.last.history, hasLength(2)); // user＋assistant
    expect(api.tutorCalls.last.history.first.role, 'user');
    expect(api.tutorCalls.last.history.first.content, '第一問');
  });

  testWidgets('失敗 → 顯示重試提示、不顯示回答', (tester) async {
    final api = _FakeApi()..tutorError = () => ApiException(503, 'tutor failed');
    await _openTutor(tester, api);
    await tester.enterText(find.byType(TextField), '問');
    await tester.pump(); // 送出鈕啟用狀態重建
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();
    expect(find.text('回答暫時無法產生，請再試一次'), findsOneWidget);
    expect(find.byKey(const ValueKey('tutor-answer')), findsNothing);
  });
}
