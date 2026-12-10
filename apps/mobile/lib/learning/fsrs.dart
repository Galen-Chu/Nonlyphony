/// FSRS 排程（T1.14、FR-18.AC-1；docs/05 §1）：App 端計算，離線可用。
/// 使用 open-spaced-repetition 的 Dart 實作（MIT）。
library;

import 'package:fsrs/fsrs.dart' as fsrs;

/// docs/05 §1：desired_retention = 0.9、最大間隔 365 天、預設參數
const kDesiredRetention = 0.9;
const kMaximumIntervalDays = 365;

/// FSRS rating（docs/05 §1 評分對應）：1 Again、2 Hard、3 Good、4 Easy
const kRatingAgain = 1;
const kRatingHard = 2;
const kRatingGood = 3;
const kRatingEasy = 4;

/// 卡片的排程欄位（與 drift Cards／schema.sql card 表一致）
class ScheduleFields {
  const ScheduleFields({
    required this.stability,
    required this.difficulty,
    required this.reps,
    required this.lapses,
    required this.state,
    required this.dueAt,
    this.lastReview,
  });

  final double stability;
  final double difficulty;
  final int reps;
  final int lapses;

  /// new | learning | review | relearning
  final String state;
  final DateTime dueAt;

  /// 上次複習時間；schema.sql card 表無此欄位，呼叫端以 updated_at 近似
  final DateTime? lastReview;
}

fsrs.State _stateFrom(String s) => switch (s) {
      'new' => fsrs.State.newState,
      'learning' => fsrs.State.learning,
      'review' => fsrs.State.review,
      'relearning' => fsrs.State.relearning,
      _ => fsrs.State.newState,
    };

String _stateTo(fsrs.State s) => switch (s) {
      fsrs.State.newState => 'new',
      fsrs.State.learning => 'learning',
      fsrs.State.review => 'review',
      fsrs.State.relearning => 'relearning',
    };

class FsrsScheduler {
  FsrsScheduler() {
    _fsrs.p.requestRetention = kDesiredRetention;
    _fsrs.p.maximumInterval = kMaximumIntervalDays;
  }

  final _fsrs = fsrs.FSRS();

  /// 對卡片套用評分，回傳更新後的排程欄位（FR-18.AC-1）
  ScheduleFields apply(
    ScheduleFields card, {
    required int rating,
    DateTime? now,
  }) {
    assert(rating >= 1 && rating <= 4, 'rating 須為 1–4');
    final at = now ?? DateTime.now();
    final fsrsCard = fsrs.Card.def(
      card.dueAt,
      card.lastReview ?? card.dueAt,
      card.stability,
      card.difficulty,
      0, // elapsedDays 由 repeat() 依 lastReview 重算
      0,
      card.reps,
      card.lapses,
      _stateFrom(card.state),
    );
    final info = _fsrs.repeat(fsrsCard, at)[fsrs.Rating.values[rating - 1]]!;
    final next = info.card;
    return ScheduleFields(
      stability: next.stability,
      difficulty: next.difficulty,
      reps: next.reps,
      lapses: next.lapses,
      state: _stateTo(next.state),
      dueAt: next.due,
      lastReview: at,
    );
  }
}
