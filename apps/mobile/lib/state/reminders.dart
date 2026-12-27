/// 本機複習提醒（ADR-022）：排程與通知都在裝置上，不經伺服器。
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../l10n/generated/app_localizations.dart';
import 'review.dart';
import 'settings.dart';

/// 沒有打開 App 時最多連續提醒的天數；之後停止，不再打擾
const kReminderDays = 7;

class Reminder {
  const Reminder({required this.at, required this.title, required this.body});

  final DateTime at;
  final String title;
  final String body;
}

DateTime _firstSlot(DateTime from, int minuteOfDay) {
  // 以日曆日期計算，日光節約時間切換時仍是同一個當地時間
  final today = DateTime(from.year, from.month, from.day, 0, minuteOfDay);
  return today.isBefore(from)
      ? DateTime(from.year, from.month, from.day + 1, 0, minuteOfDay)
      : today;
}

/// 有句卡到期的日子才提醒；延遲測驗只在開放後的第一個提醒時間提醒一次。
List<Reminder> planReminders({
  required DateTime now,
  required int minuteOfDay,
  required AppLocalizations l10n,
  DateTime? nextDue,
  DateTime? delayedTestAt,
}) {
  final after = now.add(const Duration(seconds: 1)); // 正好等於現在的時間視為已過
  final plan = <DateTime, Reminder>{};
  if (nextDue != null) {
    final first = _firstSlot(nextDue.isAfter(after) ? nextDue : after, minuteOfDay);
    for (var i = 0; i < kReminderDays; i++) {
      final at = DateTime(first.year, first.month, first.day + i, 0, minuteOfDay);
      plan[at] = Reminder(at: at, title: l10n.reminderTitle, body: l10n.reminderBody);
    }
  }
  if (delayedTestAt != null) {
    final at = _firstSlot(delayedTestAt, minuteOfDay);
    if (at.isAfter(now)) {
      plan[at] = Reminder(at: at, title: l10n.reminderTestTitle, body: l10n.reminderTestBody);
    }
  }
  return plan.values.toList()..sort((a, b) => a.at.compareTo(b.at));
}

/// 系統通知；測試以替身取代
class ReminderNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  void Function()? onTap;

  Future<void> _init() => _ready ??= _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_reminder'),
          // 使用者開啟提醒時才詢問權限，不在啟動時詢問
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (_) => onTap?.call(),
      );

  /// App 是否由點擊提醒而啟動
  Future<bool> launchedByTap() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }

  Future<bool> requestPermission() async {
    await _init();
    final granted = switch (defaultTargetPlatform) {
      TargetPlatform.android => await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission(),
      TargetPlatform.iOS => await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, sound: true),
      _ => false,
    };
    return granted ?? false;
  }

  Future<void> replaceAll(List<Reminder> reminders, {required String channelName}) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    for (final (id, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        // 以絕對時間排程，不必另外查詢裝置時區；換時區後於下次開啟 App 時重排
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('review_reminder', channelName),
          iOS: const DarwinNotificationDetails(),
        ),
        // 可能晚幾分鐘，但不需要精確鬧鐘權限
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

final reminderNotificationsProvider =
    Provider<ReminderNotifications>((ref) => ReminderNotifications());

class ReminderScheduler {
  ReminderScheduler(this._ref);

  final Ref _ref;
  Future<void> _tail = Future.value();
  Future<void>? _next;

  /// 依目前設定與句卡重排；依序執行，連續呼叫會合併
  Future<void> reschedule(AppLocalizations l10n) => _next ??= _tail = _tail.then((_) {
        _next = null;
        return _run(l10n);
      });

  Future<void> _run(AppLocalizations l10n) async {
    try {
      final settings = _ref.read(settingsProvider);
      final engine = _ref.read(reviewEngineProvider);
      final reminders = settings.reminderEnabled
          ? planReminders(
              now: DateTime.now(),
              minuteOfDay: settings.reminderMinute,
              l10n: l10n,
              nextDue: await engine.nextDueAt(),
              delayedTestAt:
                  await engine.delayedTestAt(delayedTestDays(_ref.read(sharedPrefsProvider))),
            )
          : const <Reminder>[];
      await _ref
          .read(reminderNotificationsProvider)
          .replaceAll(reminders, channelName: l10n.settingsReminder);
    } on Exception catch (e) {
      // 提醒是輔助功能，失敗不影響使用；下次開啟 App 會再排一次
      debugPrint('reminder reschedule failed: $e');
    }
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(ReminderScheduler.new);
