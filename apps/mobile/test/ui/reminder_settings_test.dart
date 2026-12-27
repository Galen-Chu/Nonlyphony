/// 複習提醒的設定與點擊行為（ADR-022）。
library;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/router.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/reminders.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/cards_screen.dart';
import 'package:nonlyphony/ui/reminder_host.dart';
import 'package:nonlyphony/ui/review_screen.dart';
import 'package:nonlyphony/ui/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotifications extends ReminderNotifications {
  bool granted = true;
  bool launched = false;
  int replaced = 0;

  @override
  Future<bool> launchedByTap() async => launched;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> replaceAll(List<Reminder> reminders, {required String channelName}) async =>
      replaced++;
}

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: ref.watch(routerProvider),
      );
}

void main() {
  late SharedPreferences prefs;
  late _FakeNotifications notifications;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'targets': ['ja', 'en'],
    });
    prefs = await SharedPreferences.getInstance();
    notifications = _FakeNotifications();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        appDbProvider.overrideWithValue(AppDb(NativeDatabase.memory())),
        // drift watch 串流在 FakeAsync 下死鎖：以空清單串流取代
        cardsListProvider.overrideWith((ref) => Stream.value(const [])),
        reminderNotificationsProvider.overrideWithValue(notifications),
      ],
      child: const ReminderHost(child: _App()),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('設定').last);
    await tester.pumpAndSettle();
  }

  testWidgets('允許通知 → 開啟並顯示時間；變更設定後仍留在設定頁', (tester) async {
    await pump(tester);
    await openSettings(tester);
    expect(find.text('提醒時間'), findsNothing);
    final before = notifications.replaced;

    await tester.tap(find.text('複習提醒'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('reminderEnabled'), isTrue);
    expect(find.text('提醒時間'), findsOneWidget);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(notifications.replaced, greaterThan(before));
  });

  testWidgets('未允許通知 → 維持關閉並說明', (tester) async {
    notifications.granted = false;
    await pump(tester);
    await openSettings(tester);
    await tester.tap(find.text('複習提醒'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('reminderEnabled'), isNot(true));
    expect(find.textContaining('尚未允許通知'), findsOneWidget);
  });

  testWidgets('點擊提醒 → 複習頁（App 已開啟或由提醒啟動）', (tester) async {
    await pump(tester);
    expect(find.byType(ReviewScreen), findsNothing);
    notifications.onTap!();
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
  });

  testWidgets('由提醒啟動 App → 直接進複習頁', (tester) async {
    notifications.launched = true;
    await pump(tester);
    expect(find.byType(ReviewScreen), findsOneWidget);
  });
}
