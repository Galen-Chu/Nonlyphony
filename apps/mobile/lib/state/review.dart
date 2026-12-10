/// 複習排程狀態（T1.14、FR-18）：到期卡片 → 交錯出題順序；評分 → FSRS 更新。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
}

final reviewEngineProvider = Provider<ReviewEngine>(
  (ref) => ReviewEngine(ref.watch(appDbProvider)),
);
