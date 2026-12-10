/// T2.11：個人學習統計（FR-22 AC-1/AC-2）——只以本機資料計算。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/state/stats.dart';
import 'package:nonlyphony/ui/settings_screen.dart';
import 'package:nonlyphony/ui/stats_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> seed(AppDb db) async {
  await db.into(db.cards).insert(CardsCompanion.insert(
        cardId: 'c-ja',
        variantId: 'v-ja',
        lang: const Value('ja'),
      ));
  await db.into(db.cards).insert(CardsCompanion.insert(
        cardId: 'c-en',
        variantId: 'v-en',
        lang: const Value('en'),
      ));
  await db.into(db.cards).insert(CardsCompanion.insert(
        cardId: 'c-del',
        variantId: 'v-del',
        lang: const Value('en'),
        deleted: const Value(true), // 已刪除 → 不計入已學句數
      ));
  final now = DateTime.now();
  Future<void> log(
    String id,
    String cardId,
    bool correct, {
    String? confused,
    String? grade,
    Duration ago = const Duration(days: 1),
  }) =>
      db.into(db.reviewLogs).insert(ReviewLogsCompanion.insert(
            logId: id,
            cardId: cardId,
            questionType: 'listen_choose',
            rating: 3,
            correct: correct,
            confusedWithLang: Value(confused),
            pronunciationGrade: Value(grade),
            reviewedAt: now.subtract(ago),
          ));

  await log('l1', 'c-ja', true);
  await log('l2', 'c-ja', false, confused: 'ko'); // 混淆錯誤
  await log('l3', 'c-ja', true, grade: 'great', ago: const Duration(days: 2));
  await log('l4', 'c-en', false, ago: const Duration(days: 45)); // 超過 30 天不計
  await log('l5', 'c-en', true, ago: const Duration(days: 3));
}

void main() {
  test('AC-1/AC-2：依語言統計——句數、30 天正確率、等級分布、混淆錯誤', () async {
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await seed(db);

    final stats = await StatsService(db).byLanguage();
    expect(stats.map((s) => s.lang).toSet(), {'ja', 'en'});

    final ja = stats.singleWhere((s) => s.lang == 'ja');
    expect(ja.learnedCount, 1);
    expect(ja.reviewTotal30d, 3);
    expect(ja.reviewCorrect30d, 2);
    expect(ja.recallRate30d, closeTo(2 / 3, 0.001));
    expect(ja.pronunciationGrades['great'], 1);
    expect(ja.confusionErrors, 1);

    final en = stats.singleWhere((s) => s.lang == 'en');
    expect(en.learnedCount, 1); // c-del 已刪除不計
    expect(en.reviewTotal30d, 1); // 45 天前的不計
    expect(en.reviewCorrect30d, 1);
    expect(en.confusionErrors, 0);
  });

  testWidgets('S08 統計頁：設定入口 → 各語言卡片＋本機資料聲明', (tester) async {
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await seed(db);
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'nativeLang': 'zh-Hant',
      'targets': ['ja', 'en'],
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          tokenProvider.overrideWith((ref) async => 'tok'),
          appDbProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en'), Locale('zh')],
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('學習統計'));
    await tester.pumpAndSettle();

    expect(find.text('JA'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('已學句數: 1'), findsNWidgets(2));
    expect(find.textContaining('67%'), findsOneWidget); // ja 2/3
    expect(find.textContaining('很棒 1'), findsOneWidget);
    expect(find.textContaining('混淆錯誤次數: 1'), findsOneWidget);
    expect(find.text('統計僅以本機資料計算。'), findsOneWidget); // AC-2
  });
}
