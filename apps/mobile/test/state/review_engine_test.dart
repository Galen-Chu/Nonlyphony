/// T1.14：ReviewEngine（FR-18.AC-1/2）——到期佇列交錯、評分寫回 drift。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/learning/fsrs.dart';
import 'package:nonlyphony/state/review.dart';

void main() {
  late AppDb db;
  late ReviewEngine engine;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
    engine = ReviewEngine(db);
    addTearDown(db.close);
  });

  Future<void> seedCard(
    String id, {
    required String lang,
    required String phrase,
    DateTime? due,
    String state = 'new',
  }) =>
      db.into(db.cards).insert(
            CardsCompanion.insert(
              cardId: id,
              variantId: 'var-$id',
              lang: Value(lang),
              variantText: Value('$lang text'),
              phraseId: Value(phrase),
              dueAt: Value(due ?? DateTime.now().subtract(const Duration(hours: 1))),
              state: Value(state),
            ),
          );

  test('todayQueue：只有到期卡、相鄰不同語言、依交錯順序', () async {
    await seedCard('c1', lang: 'ja', phrase: 'p1');
    await seedCard('c2', lang: 'ja', phrase: 'p2');
    await seedCard('c3', lang: 'es', phrase: 'p3');
    await seedCard('c4', lang: 'es', phrase: 'p1');
    // 未到期不出現
    await seedCard('c5', lang: 'en', phrase: 'p5', due: DateTime.now().add(const Duration(days: 2)));

    final queue = await engine.todayQueue();
    expect(queue.map((c) => c.cardId).toSet(), {'c1', 'c2', 'c3', 'c4'});
    for (var i = 1; i < queue.length; i++) {
      expect(queue[i].lang == queue[i - 1].lang, isFalse, reason: '相鄰同語言');
    }
  });

  test('grade：FSRS 更新 stability/difficulty/due/state（FR-18.AC-1）', () async {
    await seedCard('c1', lang: 'ja', phrase: 'p1', state: 'new');
    await engine.grade('c1', kRatingGood);

    final row = await (db.select(db.cards)..where((c) => c.cardId.equals('c1'))).getSingle();
    expect(row.reps, 1);
    expect(row.state, 'learning');
    expect(row.stability, greaterThan(0));
    expect(row.difficulty, greaterThan(0));
    expect(row.dueAt.isAfter(DateTime.now()), isTrue);

    // 再答一次 Again：lapses 增加（learning → learning，due 拉近）
    await engine.grade('c1', kRatingAgain);
    final row2 = await (db.select(db.cards)..where((c) => c.cardId.equals('c1'))).getSingle();
    expect(row2.reps, 2);
    expect(row2.dueAt.isBefore(row.dueAt), isTrue);
  });

  test('grade 後卡片不再立即到期（Good 學習步進）', () async {
    await seedCard('c1', lang: 'ja', phrase: 'p1', state: 'new');
    await engine.grade('c1', kRatingEasy);
    final queue = await engine.todayQueue();
    expect(queue.where((c) => c.cardId == 'c1'), isEmpty);
  });
}
