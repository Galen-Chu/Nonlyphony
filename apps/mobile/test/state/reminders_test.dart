/// 複習提醒（ADR-022）：只在有句卡到期時提醒、有上限、隨資料與設定重排。
library;

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/reminders.dart';
import 'package:nonlyphony/state/review.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/review_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotifications extends ReminderNotifications {
  final calls = <List<Reminder>>[];
  bool fail = false;

  @override
  Future<void> replaceAll(List<Reminder> reminders, {required String channelName}) async {
    if (fail) throw Exception('platform');
    calls.add(reminders);
  }
}

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  const eight = 20 * 60;

  group('planReminders', () {
    List<Reminder> plan(DateTime now, {DateTime? due, DateTime? test}) => planReminders(
          now: now,
          minuteOfDay: eight,
          l10n: zh,
          nextDue: due,
          delayedTestAt: test,
        );

    test('已有句卡到期：今天起連續提醒，最多 7 天', () {
      final out = plan(DateTime(2027, 1, 30, 9), due: DateTime(2027, 1, 1));
      expect(out, hasLength(kReminderDays));
      expect(out.first.at, DateTime(2027, 1, 30, 20));
      expect(out.last.at, DateTime(2027, 2, 5, 20)); // 跨月
    });

    test('今天的提醒時間已過（含剛好等於現在）→ 從明天開始', () {
      final due = DateTime(2027);
      expect(plan(DateTime(2027, 1, 5, 21), due: due).first.at, DateTime(2027, 1, 6, 20));
      expect(plan(DateTime(2027, 1, 5, 20), due: due).first.at, DateTime(2027, 1, 6, 20));
    });

    test('尚未到期 → 到期後的第一個提醒時間才開始', () {
      final now = DateTime(2027, 1, 5, 9);
      expect(plan(now, due: DateTime(2027, 1, 9, 19)).first.at, DateTime(2027, 1, 9, 20));
      expect(plan(now, due: DateTime(2027, 1, 9, 21)).first.at, DateTime(2027, 1, 10, 20));
    });

    test('沒有句卡 → 不提醒', () => expect(plan(DateTime(2027)), isEmpty));

    test('延遲測驗只提醒一次；同一天取代一般提醒，已過則不再提醒', () {
      final now = DateTime(2027, 1, 5, 9);
      final out = plan(now, due: DateTime(2027), test: DateTime(2027, 1, 7, 8));
      expect(out, hasLength(kReminderDays));
      final tests = out.where((r) => r.title == zh.reminderTestTitle);
      expect(tests.single.at, DateTime(2027, 1, 7, 20));
      expect(plan(now, test: DateTime(2027, 1, 3)), isEmpty);
    });
  });

  group('ReminderScheduler', () {
    late AppDb db;
    late _FakeNotifications notifications;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'reminderEnabled': true});
      final prefs = await SharedPreferences.getInstance();
      db = AppDb(NativeDatabase.memory());
      notifications = _FakeNotifications();
      container = ProviderContainer(overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        appDbProvider.overrideWithValue(db),
        reminderNotificationsProvider.overrideWithValue(notifications),
      ]);
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
    });

    Future<void> run() => container.read(reminderSchedulerProvider).reschedule(zh);

    test('依最早到期、未刪除的句卡排程；關閉後清除', () async {
      final now = DateTime.now();
      final due = DateTime(now.year, now.month, now.day + 3);
      for (final (id, at, deleted) in [
        ('a', due, false),
        ('b', due.add(const Duration(days: 9)), false),
        ('c', now, true),
      ]) {
        await db.into(db.cards).insert(CardsCompanion.insert(
              cardId: id,
              variantId: id,
              dueAt: Value(at),
              deleted: Value(deleted),
            ));
      }
      await run();
      expect(
        notifications.calls.single.first.at,
        DateTime(due.year, due.month, due.day, 20),
      );

      await container.read(settingsProvider.notifier).setReminderEnabled(false);
      await run();
      expect(notifications.calls.last, isEmpty);
    });

    test('連續呼叫會合併；平台失敗不拋出，之後仍可排程', () async {
      await Future.wait([for (var i = 0; i < 20; i++) run()]);
      expect(notifications.calls, hasLength(1));

      notifications.fail = true;
      await run();
      notifications.fail = false;
      await run();
      expect(notifications.calls, hasLength(2));
    });

    test('複習頁清單隨句卡變動更新', () async {
      final sub = container.listen(reviewOverviewProvider, (_, _) {});
      addTearDown(sub.close);
      expect((await container.read(reviewOverviewProvider.future)).queue, isEmpty);

      await db.into(db.cards).insert(CardsCompanion.insert(cardId: 'a', variantId: 'a'));
      await pumpEventQueue();
      expect(container.read(reviewOverviewProvider).value!.queue, hasLength(1));

      await container.read(reviewEngineProvider).grade('a', 3);
      await pumpEventQueue();
      expect(container.read(reviewOverviewProvider).value!.queue, isEmpty);
    });
  });
}
