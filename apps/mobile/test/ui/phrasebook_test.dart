/// T2.09：官方主題句庫分頁（FR-20 AC-1/AC-2）。
library;

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/db/app_db.dart' as appdb;
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/cards_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements NonlyphonyApi {
  final phrasebookCalls = <String?>[];
  final translateRequests = <TranslateRequest>[];
  final contributions = <({String text, String? topic})>[];
  Object? contributeError;

  @override
  Future<void> contributeCommunity({
    required String text,
    String? topic,
    required String token,
  }) async {
    final err = contributeError;
    if (err != null) throw err;
    contributions.add((text: text, topic: topic));
  }

  @override
  Future<List<PhrasebookEntry>> getPhrasebook({
    String? topic,
    required List<String> langs,
    required String token,
  }) async {
    phrasebookCalls.add(topic);
    return [
      PhrasebookEntry(
        phraseId: 'p-pb-1',
        sourceText: '請問車站怎麼走？',
        topic: 'travel',
        variants: [
          PhrasebookVariant(
            variantId: 'v-srv-ja',
            phraseId: 'p-pb-1',
            lang: 'ja',
            text: '駅はどうやって行きますか',
            reviewed: true, // AC-2：人工校對譯文
          ),
        ],
      ),
      PhrasebookEntry(
        phraseId: 'p-pb-2',
        sourceText: '今天辛苦了。',
        topic: 'work',
        variants: const [],
      ),
    ];
  }

  @override
  Stream<SseEvent> translate(TranslateRequest req, {required String token}) async* {
    translateRequests.add(req);
    yield const SseEvent(
      event: 'variant',
      data: {
        'lang': 'en',
        'variant_id': 'v-mt-en',
        'phrase_id': 'p-pb-1',
        'text': 'How do I get to the station?',
        'register': 'neutral',
        'is_source': false,
        'cached': false,
      },
    );
    yield const SseEvent(event: 'done', data: {'phrase_id': 'p-pb-1'});
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<SharedPreferences> seededPrefs() async {
  SharedPreferences.setMockInitialValues({
    'onboardingComplete': true,
    'nativeLang': 'zh-Hant',
    'targets': ['ja', 'en'],
    'api_device_id': 'device-t2-09',
  });
  return SharedPreferences.getInstance();
}

Widget _app(SharedPreferences prefs, _FakeApi api, appdb.AppDb db) => ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiProvider.overrideWithValue(api),
        tokenProvider.overrideWith((ref) async => 'tok'),
        appDbProvider.overrideWithValue(db),
        // drift watch 在 FakeAsync 下死鎖：以假串流取代（斷言走直接查詢）
        cardsListProvider.overrideWith((ref) => Stream.value(const <appdb.Card>[])),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: const CardsScreen(),
      ),
    );

void main() {
  testWidgets('FR-20.AC-1：句庫分頁依主題列出官方句、可切換主題', (tester) async {
    final api = _FakeApi();
    final prefs = await seededPrefs();
    final db = appdb.AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(_app(prefs, api, db));
    await tester.pumpAndSettle();

    // 預設「我的收藏」分頁（空狀態）→ 切到官方句庫
    expect(find.text('收藏的句卡會顯示在這裡。'), findsOneWidget);
    await tester.tap(find.text('官方句庫'));
    await tester.pumpAndSettle();

    expect(api.phrasebookCalls.single, isNull, reason: '預設全部主題');
    expect(find.text('請問車站怎麼走？'), findsOneWidget);
    expect(find.text('今天辛苦了。'), findsOneWidget);

    // 主題篩選（旅遊）
    await tester.tap(find.text('旅遊'));
    await tester.pumpAndSettle();
    expect(api.phrasebookCalls.last, 'travel');
  });

  testWidgets('FR-20.AC-2：人工校對譯文標示「已校對」', (tester) async {
    final api = _FakeApi();
    final prefs = await seededPrefs();
    final db = appdb.AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(_app(prefs, api, db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('官方句庫'));
    await tester.pumpAndSettle();

    // 展開第一句 → 顯示校對譯文＋已校對徽章（副標列每個官方句都帶徽章，T3.04 起）
    await tester.tap(find.text('請問車站怎麼走？'));
    await tester.pumpAndSettle();
    expect(find.text('駅はどうやって行きますか'), findsOneWidget);
    expect(find.text('已校對'), findsWidgets);
  });

  testWidgets('FR-20.AC-1：一鍵收藏——校對譯文直接入卡、缺的語言自動翻譯', (tester) async {
    final api = _FakeApi();
    final prefs = await seededPrefs();
    final db = appdb.AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(_app(prefs, api, db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('官方句庫'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    // ja 用既有校對譯文（不重譯）、en 缺 → 機器翻譯補齊
    expect(api.translateRequests, hasLength(1));
    expect(api.translateRequests.single.targets, ['en']);
    final rows = await db.select(db.cards).get();
    expect(rows.map((c) => c.variantId).toSet(), {'v-srv-ja', 'v-mt-en'});
    expect(rows.every((c) => c.sourceText == '請問車站怎麼走？'), isTrue);
    // 收藏完成 → 圖示轉為已完成
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('T3.04（ADR-014）：貢獻對話框——CC0 未勾不能送出，勾後以預設主題提交', (tester) async {
    final api = _FakeApi();
    final prefs = await seededPrefs();
    final db = appdb.AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(_app(prefs, api, db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('官方句庫'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('貢獻句子'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '這句想學！');
    // 未勾 CC0 → 送出鈕停用（明確同意是法定前提）
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, '送出')).enabled,
      isFalse,
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, '送出')).enabled,
      isTrue,
    );
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();

    expect(api.contributions.single.text, '這句想學！');
    expect(api.contributions.single.topic, 'daily', reason: '預設主題');
    expect(find.text('已送出，審核通過後上架。'), findsOneWidget);
  });

  testWidgets('T3.04：409 → 顯示「已在句庫或已有人貢獻」', (tester) async {
    final api = _FakeApi()..contributeError = ApiException(409, 'duplicate');
    final prefs = await seededPrefs();
    final db = appdb.AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(_app(prefs, api, db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('官方句庫'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('貢獻句子'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '重複的句子');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();

    expect(api.contributions, isEmpty);
    expect(find.text('這句已在句庫中，或已有人貢獻過。'), findsOneWidget);
  });
}
