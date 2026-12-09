/// S01 首次設定：流程、徽章（NFR-12）、最少語言數（FR-02.AC-3）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget wrap(Widget child) => MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('zh')],
      routerConfig: GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (_, __) => child),
          GoRoute(path: '/translate', builder: (_, __) => const Scaffold()),
        ],
      ),
    );

void main() {
  testWidgets('母語步驟顯示兩個選項並可前進', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Traditional Chinese'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('→'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Learning research'), findsOneWidget);
  });

  testWidgets('目標語言顯示代碼徽章（NFR-12）且少於 2 種不能完成', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // 母語 → 略過研究
    await tester.tap(find.text('→'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // 徽章文字必須顯示；母語 en 時 EN 不在選項（FR-02.AC-2）
    for (final badge in ['JA', 'KO', 'ES', 'FR', 'DE']) {
      expect(find.text(badge), findsOneWidget, reason: '缺少 $badge 徽章');
    }
    expect(find.text('EN'), findsNothing, reason: '母語 en 時不應出現 EN 選項（FR-02.AC-2）');

    // 只選一種 → 開始按鈕停用
    await tester.tap(find.text('Japanese'));
    await tester.pump();
    final startBtn = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(startBtn.onPressed, isNull, reason: '少於 2 種語言不得完成設定（FR-02.AC-3）');

    // 補選第二種 → 可按
    await tester.tap(find.text('Korean'));
    await tester.pump();
    final startBtn2 = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(startBtn2.onPressed, isNotNull);
  });

  testWidgets('完成設定寫入 shared_preferences', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('→'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japanese'));
    await tester.tap(find.text('Korean'));
    await tester.pump();
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    expect(prefs.getBool('onboardingComplete'), isTrue);
    expect(prefs.getString('nativeLang'), 'en'); // 裝置 locale en → 預選 en（FR-02.AC-1）
    expect(prefs.getStringList('targets'), containsAll(['ja', 'ko']));
  });
}
