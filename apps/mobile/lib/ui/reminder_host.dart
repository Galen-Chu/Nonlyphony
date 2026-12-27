/// 讓提醒跟上句卡與設定的變動，並處理點擊提醒（ADR-022）。
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import '../router.dart';
import '../state/reminders.dart';
import '../state/settings.dart';
import 'cards_screen.dart';
import 'review_screen.dart';

/// 介面語言僅 zh-Hant 與 en；zh-* 一律用 zh，其餘用 en
Locale resolveAppLocale(Locale? locale) =>
    Locale(locale?.languageCode == 'zh' ? 'zh' : 'en');

class ReminderHost extends ConsumerStatefulWidget {
  const ReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderHost> createState() => _ReminderHostState();
}

class _ReminderHostState extends ConsumerState<ReminderHost> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () {
      ref.invalidate(reviewOverviewProvider); // 跨日後到期的句卡
      _reschedule();
    });
    final notifications = ref.read(reminderNotificationsProvider)..onTap = _openReview;
    unawaited(_handleLaunch(notifications));
    _reschedule();
  }

  Future<void> _handleLaunch(ReminderNotifications notifications) async {
    try {
      if (await notifications.launchedByTap() && mounted) _openReview();
    } on Exception catch (e) {
      debugPrint('reminder init failed: $e');
    }
  }

  void _openReview() {
    ref.invalidate(reviewOverviewProvider);
    ref.read(routerProvider).go('/review');
  }

  void _reschedule() {
    final locale = resolveAppLocale(WidgetsBinding.instance.platformDispatcher.locale);
    unawaited(ref.read(reminderSchedulerProvider).reschedule(lookupAppLocalizations(locale)));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(cardsListProvider, (_, _) => _reschedule());
    ref.listen(
      settingsProvider.select((s) => (s.reminderEnabled, s.reminderMinute)),
      (_, _) => _reschedule(),
    );
    return widget.child;
  }
}
