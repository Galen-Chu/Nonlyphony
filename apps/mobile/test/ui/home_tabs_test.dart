/// 主殼四分頁與 l10n（zh-Hant 與 en）、深色主題建構。
library;

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/router.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/cards_screen.dart';
import 'package:nonlyphony/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> seededPrefs({bool onboarded = true}) async {
  SharedPreferences.setMockInitialValues({
    if (onboarded) 'onboardingComplete': true,
    'targets': ['ja', 'es'],
  });
  return SharedPreferences.getInstance();
}

class _TestApp extends ConsumerWidget {
  const _TestApp(this.prefs, this.locale);

  final SharedPreferences prefs;
  final Locale locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('zh')],
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

Widget app(SharedPreferences prefs, Locale locale) => ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        appDbProvider.overrideWithValue(AppDb(NativeDatabase.memory())),
        // drift watch 串流在 FakeAsync 下死鎖：以空清單串流取代
        cardsListProvider.overrideWith((ref) => Stream.value(const [])),
      ],
      child: _TestApp(prefs, locale),
    );

void main() {
  testWidgets('zh：四個分頁標籤', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, const Locale('zh')));
    await tester.pumpAndSettle();

    // 分頁標籤（導覽列＋各頁標題可能重複，至少要出現）
    for (final label in ['翻譯', '複習', '句卡', '設定']) {
      expect(find.text(label), findsWidgets, reason: '缺少分頁 $label');
    }

    await tester.tap(find.text('句卡').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('收藏的句卡'), findsOneWidget);
  });

  testWidgets('en：輸入頁字數與送出按鈕', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Type a sentence'), findsOneWidget);
    expect(find.text('0/200'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('翻譯頁右上角語言按鈕 → 設定頁', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(app(prefs, const Locale('zh')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('目標語言'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('切換伺服器'), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('切換伺服器'), findsOneWidget);
  });

  test('深淺主題皆可建構（色碼來自 tokens）', () {
    expect(buildLightTheme().colorScheme.primary, const Color(0xFF3B4CCA));
    expect(buildDarkTheme().colorScheme.primary, const Color(0xFF8C9EFF));
  });

  testWidgets('未完成設定導向 S01', (tester) async {
    final prefs = await seededPrefs(onboarded: false);
    await tester.pumpWidget(app(prefs, const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your native language'), findsOneWidget);
  });
}
