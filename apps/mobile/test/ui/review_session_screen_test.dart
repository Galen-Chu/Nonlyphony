/// T1.15：複習作答流程（S06 接線）——說→自評、聽音選句、完成畫面。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/ui/review_session_screen.dart';

void main() {
  late AppDb db;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<void> seed(String id, String lang, String phrase, String text) =>
      db.into(db.cards).insert(
            CardsCompanion.insert(
              cardId: id,
              variantId: 'var-$id',
              lang: Value(lang),
              variantText: Value(text),
              sourceText: Value('母語句-$id'),
              phraseId: Value(phrase),
              dueAt: Value(DateTime.now().subtract(const Duration(hours: 1))),
            ),
          );

  testWidgets('說題自評→聽題作答→完成', (tester) async {
    await seed('c1', 'ja', 'p1', 'ja-text');
    await seed('c2', 'es', 'p2', 'es-text');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDbProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en'), Locale('zh')],
          home: const ReviewSessionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 第 1 題：看母語說目標語（ja）
    expect(find.text('看母語說目標語'), findsOneWidget);
    expect(find.text('母語句-c1'), findsOneWidget);
    expect(find.text('JA'), findsOneWidget);

    await tester.ensureVisible(find.text('記得'));
    await tester.tap(find.text('記得'));
    await tester.pumpAndSettle();
    expect(find.text('答對了'), findsOneWidget);

    await tester.ensureVisible(find.text('下一題'));
    await tester.tap(find.text('下一題'));
    await tester.pumpAndSettle();

    // 第 2 題：聽音選句（es，2 張卡 → 正確＋1 干擾）
    expect(find.text('聽音選句'), findsOneWidget);
    await tester.ensureVisible(find.text('es-text'));
    await tester.tap(find.text('es-text'));
    await tester.pumpAndSettle();
    expect(find.text('答對了'), findsOneWidget);

    await tester.ensureVisible(find.text('下一題'));
    await tester.tap(find.text('下一題'));
    await tester.pumpAndSettle();
    expect(find.text('今日複習完成！'), findsOneWidget);
  });
}
