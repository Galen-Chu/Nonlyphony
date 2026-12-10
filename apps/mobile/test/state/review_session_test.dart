/// T1.15：複習題型引擎（FR-19 AC-1/2/4）＋評分對應。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/learning/fsrs.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/review.dart';
import 'package:nonlyphony/state/review_session.dart';

void main() {
  late AppDb db;
  late ReviewEngine engine;
  late ProviderContainer container;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
    engine = ReviewEngine(db);
    container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  Future<void> seed(
    String id, {
    required String lang,
    required String phrase,
    required String text,
  }) =>
      db.into(db.cards).insert(
            CardsCompanion.insert(
              cardId: id,
              variantId: 'var-$id',
              lang: Value(lang),
              variantText: Value(text),
              sourceText: Value('原文-$id'),
              phraseId: Value(phrase),
              dueAt: Value(DateTime.now().subtract(const Duration(hours: 1))),
            ),
          );

  test('ratingOf：docs/05 §1 評分對應', () {
    expect(ratingOf(SelfAssessment.forgot), kRatingAgain);
    expect(ratingOf(SelfAssessment.fuzzy, pronunciationGrade: 'great'), kRatingHard);
    expect(ratingOf(SelfAssessment.remembered, pronunciationGrade: 'try_again'), kRatingHard);
    expect(ratingOf(SelfAssessment.remembered, pronunciationGrade: 'good'), kRatingGood);
    expect(ratingOf(SelfAssessment.remembered, pronunciationGrade: 'great'), kRatingEasy);
    expect(ratingOf(SelfAssessment.remembered), kRatingGood);
  });

  test('FR-19.AC-2：干擾選項優先同 phrase 其他語言 → 同語言其他句', () async {
    await seed('c1', lang: 'ja', phrase: 'p1', text: 'ja-p1');
    await seed('c2', lang: 'es', phrase: 'p1', text: 'es-p1');
    await seed('c3', lang: 'ja', phrase: 'p2', text: 'ja-p2');
    await seed('c4', lang: 'en', phrase: 'p3', text: 'en-p3');

    final correct = await (db.select(db.cards)..where((c) => c.cardId.equals('c1'))).getSingle();
    final d = await engine.distractors(correct: correct, count: 3);
    expect(d.map((c) => c.variantText).toList(),
        containsAllInOrder(['es-p1', 'ja-p2']));
    expect(d.length, 3);
  });

  test('FR-19.AC-4：聽音選句答錯且屬他語 → review_log 記 confused_with_lang', () async {
    await seed('c1', lang: 'ja', phrase: 'p1', text: 'ja-p1');
    await seed('c2', lang: 'es', phrase: 'p1', text: 'es-p1');

    final controller = container.read(reviewSessionProvider.notifier);
    await controller.load();
    final q = controller.current!;
    expect(q.type, QuestionType.speakFromNative); // 第1題輪替為說

    // 直接用 engine 驗證 listen 流程（構造 listen 題）
    final listenQ = QuizQuestion(
      type: QuestionType.listenChoose,
      card: q.card,
      options: ['ja-p1', 'es-p1'],
    );
    await controller.answerListen(listenQ, 'es-p1'); // 選了西文句

    final logs = await db.select(db.reviewLogs).get();
    expect(logs, hasLength(1));
    expect(logs.single.confusedWithLang, 'es');
    expect(logs.single.questionType, 'listen_choose');
    expect(logs.single.correct, isFalse);
    expect(logs.single.rating, kRatingAgain);
  });

  test('AC-1：看母語說目標語 → 評分＋自評寫 review_log 與 FSRS', () async {
    await seed('c1', lang: 'ja', phrase: 'p1', text: 'ja-p1');
    final controller = container.read(reviewSessionProvider.notifier);
    await controller.load();
    final q = controller.current!;

    await controller.answerSpeak(q,
        self: SelfAssessment.remembered, pronunciationGrade: 'great');

    final logs = await db.select(db.reviewLogs).get();
    expect(logs.single.questionType, 'speak_from_native');
    expect(logs.single.rating, kRatingEasy);
    expect(logs.single.pronunciationGrade, 'great');
    final card = await (db.select(db.cards)..where((c) => c.cardId.equals('c1'))).getSingle();
    expect(card.state, isNot('new')); // FSRS 已更新
  });

  test('AC-3：填空挖空關鍵詞——多詞取最長', () async {
    await seed('c1', lang: 'es', phrase: 'p1', text: 'hace buen tiempo hoy');
    await seed('c2', lang: 'ja', phrase: 'p2', text: 'きょうはいいてんきです');
    await seed('c3', lang: 'en', phrase: 'p3', text: 'nice weather today');

    final controller = container.read(reviewSessionProvider.notifier);
    await controller.load();
    final questions = container.read(reviewSessionProvider);
    // 題型輪替：第 3 題為 cloze（en 卡），挖最長詞 weather
    final cloze = questions[2];
    expect(cloze.type, QuestionType.cloze);
    expect(cloze.blankWord, 'weather');

    // CJK 單 token 的作答比對（大小寫與空白不計）
    final jaCloze = QuizQuestion(
      type: QuestionType.cloze,
      card: questions[1].card,
      blankWord: 'いて',
    );
    await controller.answerCloze(jaCloze, ' いて ');
    final logs = await db.select(db.reviewLogs).get();
    expect(logs.single.correct, isTrue);
  });

  test('load：三種題型輪替', () async {
    for (var i = 1; i <= 3; i++) {
      await seed('c$i', lang: ['ja', 'es', 'en'][i - 1], phrase: 'p$i', text: 't$i');
    }
    final controller = container.read(reviewSessionProvider.notifier);
    await controller.load();
    final types = container.read(reviewSessionProvider).map((q) => q.type);
    expect(types, [
      QuestionType.speakFromNative,
      QuestionType.listenChoose,
      QuestionType.cloze,
    ]);
  });

  test('T1.18：loadDelayed 全部看母語說目標語且 log 記 is_delayed_test', () async {
    await seed('c1', lang: 'ja', phrase: 'p1', text: 'ja-t');
    await seed('c2', lang: 'es', phrase: 'p2', text: 'es-t');
    final controller = container.read(reviewSessionProvider.notifier);
    await controller.loadDelayed();

    final questions = container.read(reviewSessionProvider);
    expect(questions, hasLength(2)); // 學習過的全部卡片（不限到期）
    expect(questions.every((q) => q.type == QuestionType.speakFromNative), isTrue);

    await controller.answerSpeak(questions.first, self: SelfAssessment.remembered);
    final logs = await db.select(db.reviewLogs).get();
    expect(logs.single.isDelayedTest, isTrue);
    expect(logs.single.questionType, 'speak_from_native');
  });
}
