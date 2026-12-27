/// 複習排程狀態（T1.14、FR-18）：到期卡片 → 交錯出題順序；評分 → FSRS 更新。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../db/app_db.dart';
import '../learning/fsrs.dart';
import '../learning/interleave.dart';
import 'collection.dart';

class ReviewEngine {
  ReviewEngine(this._db, {FsrsScheduler? scheduler})
      : _scheduler = scheduler ?? FsrsScheduler();

  final AppDb _db;
  final FsrsScheduler _scheduler;

  /// FR-18.AC-1/AC-2：今日到期卡片，交錯順序（docs/05 §2）
  Future<List<Card>> todayQueue({int limit = 100}) async {
    final due = await _db.dueCards(limit: limit);
    // dueCards 已依 due_at 排序
    final interleaved = interleave(
      due,
      langOf: (c) => c.lang,
      phraseOf: (c) => c.phraseId,
    );
    return interleaved;
  }

  /// T1.18：延遲測驗對象——學習過的全部卡片（不限到期，docs/07 §3）
  Future<List<Card>> learnedCards() =>
      (_db.select(_db.cards)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.updatedAt)]))
          .get();

  /// 最早到期的時間；沒有句卡時為 null
  Future<DateTime?> nextDueAt() async {
    final row = await (_db.select(_db.cards)
          ..where((c) => c.deleted.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.dueAt)])
          ..limit(1))
        .getSingleOrNull();
    return row?.dueAt;
  }

  /// T1.18：延遲測驗開放的時間；不是受試者或還沒有句卡時為 null。
  /// learnedCards 依 updatedAt 升冪；首次學習滿 [days] 天即符合資格（docs/07）
  Future<DateTime?> delayedTestAt(int days) async {
    if (days <= 0) return null;
    final learned = await learnedCards();
    return learned.isEmpty ? null : learned.first.updatedAt.add(Duration(days: days));
  }

  /// FR-18.AC-1：答題結果更新 stability／difficulty／due_at（＋reps/lapses/state）
  Future<void> grade(String cardId, int rating) async {
    final row = await (_db.select(_db.cards)
          ..where((c) => c.cardId.equals(cardId)))
        .getSingle();
    final next = _scheduler.apply(
      ScheduleFields(
        stability: row.stability,
        difficulty: row.difficulty,
        reps: row.reps,
        lapses: row.lapses,
        state: row.state,
        dueAt: row.dueAt,
        lastReview: row.updatedAt,
      ),
      rating: rating,
    );
    await (_db.update(_db.cards)
          ..where((c) => c.cardId.equals(cardId)))
        .write(CardsCompanion(
      stability: Value(next.stability),
      difficulty: Value(next.difficulty),
      reps: Value(next.reps),
      lapses: Value(next.lapses),
      state: Value(next.state),
      dueAt: Value(next.dueAt),
      updatedAt: Value(next.lastReview ?? DateTime.now()),
    ));
  }

  /// FR-19：寫入複習紀錄（只增不改）；AC-4 confused_with_lang
  Future<void> logReview({
    required String cardId,
    required String questionType, // speak_from_native | listen_choose | cloze
    required int rating,
    required bool correct,
    String? confusedWithLang,
    String? pronunciationGrade,
    bool isDelayedTest = false,
  }) async {
    await _db.into(_db.reviewLogs).insert(
          ReviewLogsCompanion.insert(
            logId: const Uuid().v4(),
            cardId: cardId,
            questionType: questionType,
            rating: rating,
            correct: correct,
            confusedWithLang: Value(confusedWithLang),
            pronunciationGrade: Value(pronunciationGrade),
            isDelayedTest: Value(isDelayedTest),
            reviewedAt: DateTime.now(),
          ),
        );
  }

  /// FR-19.AC-2：干擾選項——優先同 Phrase 其他語言 → 同語言其他句 → 其他
  Future<List<Card>> distractors({
    required Card correct,
    int count = 3,
  }) async {
    final pool = await (_db.select(_db.cards)
          ..where((c) =>
              c.deleted.equals(false) & c.cardId.equals(correct.cardId).not())
          ..limit(200))
        .get();
    String langOf(Card c) => c.lang;
    Iterable<Card> notSameText(Iterable<Card> cs) =>
        cs.where((c) => c.variantText != correct.variantText);

    final samePhrase = notSameText(
        pool.where((c) => c.phraseId.isNotEmpty && c.phraseId == correct.phraseId));
    final sameLang =
        notSameText(pool.where((c) => langOf(c) == correct.lang));
    final rest = notSameText(pool);

    final picked = <Card>[];
    void take(Iterable<Card> candidates) {
      for (final c in candidates) {
        if (picked.length >= count) return;
        if (picked.any((p) => p.variantText == c.variantText)) continue;
        picked.add(c);
      }
    }

    take(samePhrase);
    take(sameLang);
    take(rest);
    return picked.take(count).toList();
  }

  /// FR-19.AC-4：某句文字屬於哪個（非 exclude 的）語言
  Future<String?> langOfText(String text, {required String exclude}) async {
    final row = await (_db.select(_db.cards)
          ..where((c) =>
              c.deleted.equals(false) &
              c.variantText.equals(text) &
              c.lang.equals(exclude).not())
          ..limit(1))
        .getSingleOrNull();
    return row?.lang;
  }
}

final reviewEngineProvider = Provider<ReviewEngine>(
  (ref) => ReviewEngine(ref.watch(appDbProvider)),
);

/// 伺服器分組時下發的延遲測驗天數；0 = 不是受試者
int delayedTestDays(SharedPreferences prefs) =>
    int.tryParse(prefs.getString('delayed_test_days') ?? '') ?? 0;
