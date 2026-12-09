/// drift 本機資料庫：句卡與複習紀錄的寫入查詢（欄位對應 schema.sql）。
library;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';

void main() {
  late AppDb db;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('新增卡片並查詢到期', () async {
    final past = DateTime.now().subtract(const Duration(hours: 1));
    await db.into(db.cards).insert(
          CardsCompanion.insert(
            cardId: 'card-1',
            variantId: 'variant-1',
            dueAt: Value(past),
          ),
        );
    await db.into(db.cards).insert(
          CardsCompanion.insert(
            cardId: 'card-2',
            variantId: 'variant-2',
            dueAt: Value(DateTime.now().add(const Duration(days: 1))),
          ),
        );

    final due = await db.dueCards();
    expect(due.map((c) => c.cardId), ['card-1']);
  });

  test('已刪除卡片不列入到期', () async {
    await db.into(db.cards).insert(
          CardsCompanion.insert(
            cardId: 'card-1',
            variantId: 'variant-1',
            deleted: const Value(true),
          ),
        );
    expect(await db.dueCards(), isEmpty);
  });

  test('複習紀錄只增不改（confused_with_lang 欄位）', () async {
    await db.into(db.reviewLogs).insert(
          ReviewLogsCompanion.insert(
            logId: 'log-1',
            cardId: 'card-1',
            questionType: 'speak_from_native',
            rating: 3,
            correct: true,
            confusedWithLang: const Value('es'),
            reviewedAt: DateTime.now(),
          ),
        );
    final logs = await db.select(db.reviewLogs).get();
    expect(logs.single.confusedWithLang, 'es');
    expect(logs.single.rating, 3);
  });
}
