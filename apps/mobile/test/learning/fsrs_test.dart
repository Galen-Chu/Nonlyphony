/// T1.14：FSRS 排程（FR-18.AC-1；docs/05 §1 參數）。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/learning/fsrs.dart';

void main() {
  final scheduler = FsrsScheduler();
  final now = DateTime(2026, 12, 10, 9);

  ScheduleFields newCard() => ScheduleFields(
        stability: 0,
        difficulty: 0,
        reps: 0,
        lapses: 0,
        state: 'new',
        dueAt: now,
      );

  test('新卡 Good：進 learning、reps+1、due 在未來', () {
    final next = scheduler.apply(newCard(), rating: kRatingGood, now: now);
    expect(next.state, 'learning');
    expect(next.reps, 1);
    expect(next.stability, greaterThan(0));
    expect(next.difficulty, greaterThan(0));
    expect(next.dueAt.isAfter(now), isTrue);
    expect(next.lastReview, now);
  });

  test('新卡 Easy：直接進 review、間隔 ≥ 1 天且 ≤ 365 天', () {
    final next = scheduler.apply(newCard(), rating: kRatingEasy, now: now);
    expect(next.state, 'review');
    final days = next.dueAt.difference(now).inDays;
    expect(days, greaterThanOrEqualTo(1));
    expect(days, lessThanOrEqualTo(kMaximumIntervalDays));
  });

  test('review 卡 Again：進 relearning、lapses+1、difficulty 上升', () {
    final card = ScheduleFields(
      stability: 10,
      difficulty: 5,
      reps: 4,
      lapses: 0,
      state: 'review',
      dueAt: now.add(const Duration(days: 1)),
      lastReview: now.subtract(const Duration(days: 10)),
    );
    final next = scheduler.apply(card, rating: kRatingAgain, now: now);
    expect(next.state, 'relearning');
    expect(next.lapses, 1);
    expect(next.difficulty, greaterThan(card.difficulty));
  });

  test('review 卡 Good：間隔變長（stability 增加）', () {
    final card = ScheduleFields(
      stability: 5,
      difficulty: 5,
      reps: 3,
      lapses: 0,
      state: 'review',
      dueAt: now,
      lastReview: now.subtract(const Duration(days: 5)),
    );
    final next = scheduler.apply(card, rating: kRatingGood, now: now);
    expect(next.state, 'review');
    expect(next.stability, greaterThan(card.stability));
    expect(next.dueAt.difference(now).inDays, greaterThan(0));
  });

  test('評分越好看得越遠：Easy 的 due 晚於 Good', () {
    final good = scheduler.apply(newCard(), rating: kRatingGood, now: now);
    // 學習狀態的下一輪
    final goodNext = scheduler.apply(good, rating: kRatingGood, now: now);
    final easyPath = scheduler.apply(newCard(), rating: kRatingEasy, now: now);
    final easyNext = scheduler.apply(easyPath, rating: kRatingEasy, now: now);
    expect(easyNext.dueAt.isAfter(goodNext.dueAt), isTrue);
  });
}
