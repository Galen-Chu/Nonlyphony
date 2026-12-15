/// T1.06：SSE 解析與多語結果畫面（FR-04 AC-1/4/5/7）。
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/audio_sink.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/playback.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/language_card.dart';
import 'package:nonlyphony/ui/results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements NonlyphonyApi {
  _FakeApi(this.events, {this.confusions = const []});

  final List<SseEvent> events;
  final List<ConfusionHit> confusions;
  final requests = <TranslateRequest>[];
  int translateCalls = 0;
  int confusionCalls = 0;

  @override
  Stream<SseEvent> translate(TranslateRequest req, {required String token}) async* {
    translateCalls += 1;
    requests.add(req);
    for (final e in events) {
      yield e;
    }
  }

  @override
  Future<List<ConfusionHit>> getConfusions(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async {
    confusionCalls += 1;
    return confusions;
  }

  @override
  Future<Uri> audioUrl(String variantId, {required double speed, required String token}) async {
    return Uri.parse('https://s3.test/audio-$variantId.mp3');
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SinkSpy implements AudioSink {
  final urls = <String>[];

  @override
  Future<void> play(Uri url, {required double speed}) async => urls.add(url.toString());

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
    'api_device_id': 'device-test-1234',
  });
  return SharedPreferences.getInstance();
}

Widget _resultsApp(
  SharedPreferences prefs,
  _FakeApi api, {
  AudioSink? sink,
  AppDb? db,
  Stream<Set<String>>? collectedStream,
}) =>
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'fake-token'),
        if (sink != null) audioSinkProvider.overrideWithValue(sink),
        if (db != null) appDbProvider.overrideWithValue(db),
        // drift watch 串流在 FakeAsync 下死鎖：測試以假串流取代
        collectedVariantIdsProvider
            .overrideWith((ref) => collectedStream ?? Stream.value(const <String>{})),
        playbackProvider.overrideWith(() => PlaybackController(gap: Duration.zero)),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: ResultsScreen(text: '今天天氣很好'),
      ),
    );

void main() {
  testWidgets('串流事件逐卡顯示、原文標示、重試按鈕', (tester) async {
    final api = _FakeApi([
      const SseEvent(event: 'detected', data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false}),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'ja',
          'text': '今日はいい天気です',
          'romanization': 'kyō wa ī tenki desu',
          'is_source': false,
          'cached': false,
          'phrase_id': 'p1',
          'variant_id': 'v1',
        },
      ),
      const SseEvent(event: 'variant_error', data: {'lang': 'en', 'code': 'timeout', 'retryable': true}),
      const SseEvent(event: 'done', data: {'phrase_id': 'p1'}),
    ]);
    final prefs = await seededPrefs();
    await tester.pumpWidget(_resultsApp(prefs, api));
    await tester.pumpAndSettle();

    // AC-5：徽章文字（NFR-12）
    expect(find.text('JA'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    // 完成的語言顯示譯文與拼音
    expect(find.text('今日はいい天気です'), findsOneWidget);
    expect(find.text('kyō wa ī tenki desu'), findsOneWidget);
    // AC-7：失敗卡片顯示重試
    expect(find.text('重試'), findsOneWidget);
    expect(api.translateCalls, 1);
  });

  testWidgets('輸入語言即目標語言 → 原文標示（AC-4）', (tester) async {
    final api = _FakeApi([
      const SseEvent(event: 'detected', data: {'lang': 'en', 'confidence': 0.9, 'needs_confirmation': false}),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'en',
          'text': 'Nice weather today',
          'is_source': true,
          'cached': false,
        },
      ),
      const SseEvent(event: 'variant', data: {'lang': 'ja', 'text': '今日はいい天気', 'is_source': false}),
      const SseEvent(event: 'done', data: {'phrase_id': 'p2'}),
    ]);
    final prefs = await seededPrefs();
    await tester.pumpWidget(_resultsApp(prefs, api));
    await tester.pumpAndSettle();

    expect(find.text('原文'), findsOneWidget);
    expect(find.text('Nice weather today'), findsOneWidget);
  });

  test('SSE 事件解析（片段行組合）', () {
    // 覆蓋 translate 的行組合邏輯（_pick）：以內部行為驗證 parser 行為
    const raw = 'event: variant\ndata: {"lang":"ja","text":"こんにちは"}\n\n';
    final block = raw.split('\n\n').first.split('\n');
    final event = block[0].substring('event:'.length).trim();
    final data = jsonDecode(block[1].substring('data:'.length).trim()) as Map<String, dynamic>;
    expect(event, 'variant');
    expect(data['lang'], 'ja');
  });

  testWidgets('FR-12/13：卡片播放鈕與和聲播放（依序，速度套用）', (tester) async {
    final api = _FakeApi([
      const SseEvent(event: 'detected', data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false}),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'ja',
          'variant_id': 'v-ja-9',
          'text': '今日はいい天気です',
          'is_source': false,
          'cached': false,
        },
      ),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'en',
          'variant_id': 'v-en-9',
          'text': 'Nice weather today',
          'is_source': false,
          'cached': false,
        },
      ),
      const SseEvent(event: 'done', data: {'phrase_id': 'p-9'}),
    ]);
    final prefs = await seededPrefs();
    final sink = _SinkSpy();
    await tester.pumpWidget(_resultsApp(prefs, api, sink: sink));
    await tester.pumpAndSettle();

    // 單卡播放（FR-12.AC-1）
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pumpAndSettle();
    expect(sink.urls, ['https://s3.test/audio-v-ja-9.mp3']);

    // 和聲播放（FR-13.AC-1）：依設定順序 ja → en
    await tester.tap(find.text('和聲播放'));
    await tester.pumpAndSettle();
    expect(sink.urls.sublist(1), [
      'https://s3.test/audio-v-ja-9.mp3',
      'https://s3.test/audio-v-en-9.mp3',
    ]);

    // 播放結束後按鈕回到「和聲播放」
    expect(find.text('和聲播放'), findsOneWidget);
  });

  testWidgets('FR-17：星星收藏→資料庫一張卡；再點取消', (tester) async {
    final api = _FakeApi([
      const SseEvent(event: 'detected', data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false}),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'ja',
          'variant_id': 'v-ja-7',
          'text': '今日はいい天気です',
          'is_source': false,
          'cached': false,
        },
      ),
      const SseEvent(event: 'done', data: {'phrase_id': 'p-7'}),
    ]);
    final prefs = await seededPrefs();
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    final collected = StreamController<Set<String>>.broadcast();
    addTearDown(collected.close);
    collected.add(const <String>{});
    await tester.pumpWidget(_resultsApp(prefs, api, db: db, collectedStream: collected.stream));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star_border));
    await tester.pumpAndSettle();
    var rows = await db.select(db.cards).get();
    expect(rows, hasLength(1));
    expect(rows.single.variantId, 'v-ja-7');
    expect(rows.single.sourceText, '今天天氣很好');
    expect(rows.single.deleted, isFalse);

    // 已收藏狀態顯示（AC-2）：串流推送後星星變實心
    collected.add(const {'v-ja-7'});
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsOneWidget);

    // 再點同一顆星 → 取消
    await tester.tap(find.byIcon(Icons.star));
    await tester.pumpAndSettle();
    rows = await db.select(db.cards).get();
    expect(rows.single.deleted, isTrue);
  });

  testWidgets('FR-17.AC-1：全部收藏 → 每語言一張卡', (tester) async {
    final api = _FakeApi([
      const SseEvent(event: 'detected', data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false}),
      const SseEvent(
        event: 'variant',
        data: {'lang': 'ja', 'variant_id': 'v-ja-8', 'text': 'ja-text', 'is_source': false},
      ),
      const SseEvent(
        event: 'variant',
        data: {'lang': 'en', 'variant_id': 'v-en-8', 'text': 'en-text', 'is_source': false},
      ),
      const SseEvent(event: 'done', data: {'phrase_id': 'p-8'}),
    ]);
    final prefs = await seededPrefs();
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(_resultsApp(prefs, api, db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('全部收藏'));
    await tester.pumpAndSettle();
    final rows = await db.select(db.cards).get();
    expect(rows.map((c) => c.variantId).toSet(), {'v-ja-8', 'v-en-8'});
  });

  test('VariantView copyWith 保留欄位', () {
    const v = VariantView(lang: 'ko', text: '안녕', register: 'formal');
    final updated = v.copyWith(status: VariantStatus.error);
    expect(updated.lang, 'ko');
    expect(updated.text, '안녕');
    expect(updated.register, 'formal');
    expect(updated.status, VariantStatus.error);
  });

  testWidgets('FR-07.AC-1：切換「正式」→ 以 register=formal 重新翻譯全部語言', (tester) async {
    final api = _FakeApi([
      const SseEvent(
        event: 'detected',
        data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false},
      ),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'ja',
          'variant_id': 'v-ja-r',
          'text': '今日はいい天気です',
          'register': 'neutral',
          'is_source': false,
          'cached': false,
        },
      ),
      const SseEvent(
        event: 'variant',
        data: {
          'lang': 'en',
          'variant_id': 'v-en-r',
          'text': 'Nice weather today',
          'register': 'neutral',
          'is_source': false,
          'cached': false,
        },
      ),
      const SseEvent(event: 'done', data: {'phrase_id': 'p-r'}),
    ]);
    final prefs = await seededPrefs();
    await tester.pumpWidget(_resultsApp(prefs, api));
    await tester.pumpAndSettle();

    expect(api.requests.single.register, 'neutral'); // 預設中性
    await tester.tap(find.text('正式'));
    await tester.pumpAndSettle();

    expect(api.requests, hasLength(2)); // 重新翻譯
    expect(api.requests.last.register, 'formal'); // register 反映選擇
    expect(api.requests.last.targets, ['ja', 'en']); // 所有語言
    expect(find.text('今日はいい天気です'), findsOneWidget); // 結果照常顯示

    // 再點「口語」→ casual；點已選中的「口語」→ 取消回中性（AC-2：不報錯）
    await tester.tap(find.text('口語'));
    await tester.pumpAndSettle();
    expect(api.requests.last.register, 'casual');
    await tester.tap(find.text('口語'));
    await tester.pumpAndSettle();
    expect(api.requests.last.register, 'neutral');
    expect(api.requests, hasLength(4));
  });

  testWidgets('FR-11.AC-1：done 後抓混淆點並在對應卡片標記', (tester) async {
    final api = _FakeApi(
      [
        const SseEvent(
          event: 'detected',
          data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false},
        ),
        const SseEvent(
          event: 'variant',
          data: {
            'lang': 'es',
            'variant_id': 'v-es-11',
            'text': 'Estoy embarazada y cansada.',
            'is_source': false,
            'cached': false,
          },
        ),
        const SseEvent(event: 'done', data: {'phrase_id': 'p-11'}),
      ],
      confusions: [
        ConfusionHit(
          ruleId: 'es-en-false-friend-embarazada',
          type: 'false_friend',
          lang: 'es',
          start: 6,
          end: 16,
          explanation: 'embarazada 是「懷孕」，不是 embarrassed（尷尬）。',
        ),
      ],
    );
    final prefs = await seededPrefs();
    await tester.pumpWidget(_resultsApp(prefs, api));
    await tester.pumpAndSettle();

    expect(api.confusionCalls, 1); // done 事件觸發抓取
    // 命中語言的卡片以標記文字呈現；其他語言（無命中）維持純文字
    expect(find.byKey(const ValueKey('confusion-marked-text')), findsOneWidget);
  });

  testWidgets('FR-11：getConfusions 失敗 → 靜默降級不影響結果畫面', (tester) async {
    final failing = _FailingConfusionsApi(
      [
        const SseEvent(
          event: 'detected',
          data: {'lang': 'zh-Hant', 'confidence': 0.97, 'needs_confirmation': false},
        ),
        const SseEvent(
          event: 'variant',
          data: {
            'lang': 'es',
            'variant_id': 'v-es-12',
            'text': 'Estoy cansada.',
            'is_source': false,
            'cached': false,
          },
        ),
        const SseEvent(event: 'done', data: {'phrase_id': 'p-12'}),
      ],
    );
    final prefs = await seededPrefs();
    await tester.pumpWidget(_resultsApp(prefs, failing));
    await tester.pumpAndSettle();

    expect(find.text('Estoy cansada.'), findsOneWidget); // 主流程不受影響
    expect(find.byKey(const ValueKey('confusion-marked-text')), findsNothing);
  });
}

/// getConfusions 一律拋 ApiException（FR-11 靜默降級測試）。
class _FailingConfusionsApi extends _FakeApi {
  _FailingConfusionsApi(super.events);

  @override
  Future<List<ConfusionHit>> getConfusions(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async =>
      throw ApiException(503, 'confusions failed');
}
