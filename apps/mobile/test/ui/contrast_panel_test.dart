/// T1.08：對比解說面板（FR-09 AC-1/4/5；FR-08 App 端回報）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements NonlyphonyApi {
  _FakeApi({this.failFirst = false, this.withAlignment = false});

  final bool failFirst;
  final bool withAlignment;
  final List<String> contrastCalls = []; // 記錄 langs 參數
  final List<Map<String, String?>> reportCalls = [];
  int contrastAttempts = 0;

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
    if (withAlignment) {
      yield const SseEvent(
        event: 'variant',
        data: {
          'lang': 'en',
          'variant_id': 'v-en-1',
          'text': 'The weather is nice today',
          'is_source': false,
          'cached': false,
        },
      );
    }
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
  Future<ContrastNote> getContrast(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async {
    contrastCalls.add('$phraseId:${langs.join(',')}');
    contrastAttempts += 1;
    if (contrastAttempts == 1 && failFirst) {
      throw ApiException(503, 'contrast_unavailable');
    }
    return ContrastNote(
      explainLang: 'zh-Hant',
      langs: langs,
      summary: '三種語言語序不同。',
      sections: const [
        ContrastSection(type: 'word_order', title: '語序差異', body: 'ja 為 SOV，en 為 SVO。'),
        ContrastSection(type: 'key_words', title: '詞彙對應', body: '「天気」對應 weather。'),
      ],
      alignment: withAlignment
          ? const [
              AlignmentGroup(gloss: '天氣', spans: [
                AlignmentSpan(lang: 'ja', start: 5, end: 7), // 天気
                AlignmentSpan(lang: 'en', start: 4, end: 11), // weather
              ]),
              AlignmentGroup(gloss: '今天', spans: [
                AlignmentSpan(lang: 'ja', start: 0, end: 2), // 今日
                AlignmentSpan(lang: 'en', start: 20, end: 25), // today
              ]),
            ]
          : const [],
      machineGenerated: true,
    );
  }

  @override
  Future<void> reportVariant(
    String variantId, {
    required String category,
    String? note,
    required String token,
  }) async {
    reportCalls.add({'variantId': variantId, 'category': category, 'note': note});
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<SharedPreferences> seededPrefs({List<String> targets = const ['ja']}) async {
  SharedPreferences.setMockInitialValues({
    'onboardingComplete': true,
    'nativeLang': 'zh-Hant',
    'targets': targets,
    'api_device_id': 'device-test-1234',
  });
  return SharedPreferences.getInstance();
}

Widget _app(SharedPreferences prefs, _FakeApi api) => ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'fake-token'),
        // drift watch 串流在 FakeAsync 下死鎖：以空串流取代（此測試不測收藏）
        collectedVariantIdsProvider.overrideWith((ref) => Stream.value(const <String>{})),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: ResultsScreen(text: '今天天氣很好'),
      ),
    );

Future<void> _openPanel(WidgetTester tester, _FakeApi api) async {
  final prefs = await seededPrefs();
  await tester.pumpWidget(_app(prefs, api));
  await tester.pumpAndSettle();
  await tester.tap(find.text('對比'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FR-09.AC-1：對比面板呈現 summary 與 sections（含類型標籤）', (tester) async {
    final api = _FakeApi();
    await _openPanel(tester, api);

    expect(find.text('對比解說'), findsOneWidget);
    expect(find.text('三種語言語序不同。'), findsOneWidget);
    expect(find.text('語序差異'), findsOneWidget);
    expect(find.text('關鍵詞'), findsOneWidget);
    expect(find.text('ja 為 SOV，en 為 SVO。'), findsOneWidget);
    // langs 以逗號串接傳給 API（openapi query 參數）
    expect(api.contrastCalls, ['p-1:ja']);
  });

  testWidgets('FR-09.AC-5：機器產生標示＋回報入口', (tester) async {
    final api = _FakeApi();
    await _openPanel(tester, api);

    expect(find.text('機器產生，可能有誤'), findsWidgets);
    expect(find.text('回報'), findsOneWidget);
  });

  testWidgets('FR-09.AC-4：503 → 「解說暫時無法產生」＋重試成功', (tester) async {
    final api = _FakeApi(failFirst: true);
    await _openPanel(tester, api);

    expect(find.text('解說暫時無法產生'), findsOneWidget);
    await tester.tap(find.text('重試'));
    await tester.pumpAndSettle();
    expect(find.text('三種語言語序不同。'), findsOneWidget);
    expect(api.contrastAttempts, 2);
  });

  testWidgets('FR-08：回報對話框選語言＋類別後送出', (tester) async {
    final api = _FakeApi();
    await _openPanel(tester, api);

    await tester.tap(find.text('回報'));
    await tester.pumpAndSettle();

    expect(find.text('回報翻譯問題'), findsOneWidget);
    // 預設類別 wrong_meaning 已選；改選「不自然」
    await tester.tap(find.text('不自然'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '聽起來太正式');
    await tester.tap(find.text('送出回報'));
    await tester.pumpAndSettle();

    expect(api.reportCalls, [
      {'variantId': 'v-ja-1', 'category': 'unnatural', 'note': '聽起來太正式'}
    ]);
    expect(find.text('已回報，感謝你'), findsOneWidget);
  });

  testWidgets('FR-10.AC-1：點一個詞 → 其他語言對應詞同步高亮；再點取消', (tester) async {
    final api = _FakeApi(withAlignment: true);
    final prefs = await seededPrefs(targets: ['ja', 'en']);
    await tester.pumpWidget(_app(prefs, api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('對比'));
    await tester.pumpAndSettle();

    expect(find.text('詞對齊（點詞比對）'), findsOneWidget);
    expect(find.byKey(const ValueKey('align-0-ja')), findsOneWidget);
    expect(find.byKey(const ValueKey('align-0-en')), findsOneWidget);

    TextStyle? styleOf(String key) => tester
        .widget<Text>(
          find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(Text)),
        )
        .style;

    expect(styleOf('align-0-en')?.fontWeight, isNot(FontWeight.bold));
    await tester.tap(find.byKey(const ValueKey('align-0-ja')));
    await tester.pumpAndSettle();
    // 同步高亮：en 對應詞變粗體（同群組）；母語詞義顯示
    expect(styleOf('align-0-en')?.fontWeight, FontWeight.bold);
    expect(find.byKey(const ValueKey('alignment-gloss')), findsOneWidget);
    expect(find.text('天氣'), findsOneWidget);

    // 再點同一詞 → 取消高亮
    await tester.tap(find.byKey(const ValueKey('align-0-ja')));
    await tester.pumpAndSettle();
    expect(styleOf('align-0-en')?.fontWeight, isNot(FontWeight.bold));
  });

  testWidgets('FR-10：無 alignment（舊快取／未產出）→ 不顯示區塊', (tester) async {
    final api = _FakeApi();
    await _openPanel(tester, api);
    expect(find.byKey(const ValueKey('alignment-block')), findsNothing);
  });
}
