/// S01 首次設定：流程、徽章（NFR-12）、最少語言數（FR-02.AC-3）、A/B 界限（FR-24）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/session.dart';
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
          GoRoute(path: '/', builder: (_, _) => child),
          GoRoute(path: '/translate', builder: (_, _) => const Scaffold()),
        ],
      ),
    );

class _FakeApi implements NonlyphonyApi {
  _FakeApi(this.assignment);

  final Assignment? assignment;
  final consents = <bool>[];

  @override
  Future<void> putConsent({
    required bool research,
    required String token,
  }) async {
    consents.add(research);
  }

  @override
  Future<Assignment?> getAssignment({required String token}) async => assignment;

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _goToTargets(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  await tester.tap(find.text('→'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Set up later'));
  await tester.pumpAndSettle();
}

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
    await tester.tap(find.text('Set up later'));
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
    await tester.tap(find.text('Set up later'));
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
    await tester.tap(find.text('Set up later'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japanese'));
    await tester.tap(find.text('Korean'));
    await tester.pump();
    await tester.ensureVisible(find.text('Start learning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    expect(prefs.getBool('onboardingComplete'), isTrue);
    expect(prefs.getString('nativeLang'), 'en'); // 裝置 locale en → 預選 en（FR-02.AC-1）
    expect(prefs.getStringList('targets'), containsAll(['ja', 'ko']));
  });

  testWidgets('FR-24.AC-2：A 組（max_langs 1）只允許 1 種目標語言', (tester) async {
    final api = _FakeApi(const Assignment(
      expId: 'ab-2027-mono-vs-multi',
      group: 'A',
      minLangs: 1,
      maxLangs: 1,
      delayedTestAfterDays: 7,
    ));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _goToTargets(
      tester,
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          apiProvider.overrideWithValue(api),
          tokenProvider.overrideWith((ref) async => 'tok'),
        ],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();

    expect(api.consents, [true]); // 同意已同步伺服器

    // 1 種 → 可完成
    await tester.tap(find.text('Japanese'));
    await tester.pump();
    final btn1 = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(btn1.onPressed, isNotNull, reason: 'A 組應允許 1 種');

    // 2 種 → 超過上限
    await tester.tap(find.text('Korean'));
    await tester.pump();
    expect(find.textContaining('1–1'), findsOneWidget);
    final btn2 = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(btn2.onPressed, isNull);
  });

  testWidgets('FR-03.AC-2：同語支兩種（es＋fr）顯示干擾提示但不阻擋', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _goToTargets(
      tester,
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Japanese'));
    await tester.pump();
    expect(find.textContaining('Romance branch'), findsNothing, reason: '未選同語支不應提示');

    await tester.tap(find.text('Spanish'));
    await tester.tap(find.text('French'));
    await tester.pump();
    // AC-2：提示出現（en 文案：Spanish + French … Romance branch …）
    expect(find.textContaining('Romance branch'), findsOneWidget);

    // 不阻擋：仍可按「開始學習」
    final btn = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(btn.onPressed, isNotNull, reason: '干擾提示不得阻擋選取（FR-03.AC-2）');
  });

  testWidgets('FR-03.AC-3：選取超過 3 種顯示認知負荷提醒', (tester) async {
    tester.view.physicalSize = const Size(800, 1700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _goToTargets(
      tester,
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // ja/ko/es/de：4 種、無同語支組合（en 不可選），隔離 AC-3
    for (final name in ['Japanese', 'Korean', 'Spanish', 'German']) {
      await tester.tap(find.text(name).first);
      await tester.pump();
    }
    expect(find.textContaining('cognitive load'), findsOneWidget);

    // 3 種以內不出現
    await tester.tap(find.text('German').first);
    await tester.pump();
    expect(find.textContaining('cognitive load'), findsNothing);
  });

  testWidgets('FR-24.AC-2：B 組（2–3 種）上限 3', (tester) async {
    tester.view.physicalSize = const Size(800, 1700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _FakeApi(const Assignment(
      expId: 'ab-2027-mono-vs-multi',
      group: 'B',
      minLangs: 2,
      maxLangs: 3,
      delayedTestAfterDays: 7,
    ));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _goToTargets(
      tester,
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          apiProvider.overrideWithValue(api),
          tokenProvider.overrideWith((ref) async => 'tok'),
        ],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();
    expect(api.consents, [true]);

    await tester.tap(find.text('Japanese'));
    await tester.pump();
    // B 組下界 2：只選 1 種應顯示範圍訊息
    expect(find.textContaining('2–3'), findsOneWidget, reason: 'assignment 未生效？');

    for (final name in ['Korean', 'Spanish']) {
      await tester.tap(find.text(name).first);
      await tester.pump();
    }
    final btn3 = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(btn3.onPressed, isNotNull, reason: 'B 組應允許 3 種');

    await tester.tap(find.text('French').first);
    await tester.pump();
    expect(find.textContaining('2–3'), findsOneWidget);
    final btn4 = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Start learning'), matching: find.byType(FilledButton)),
    );
    expect(btn4.onPressed, isNull);
  });

  testWidgets('FR-26.AC-4：首次設定輸入伺服器網址，驗證成功才前進', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final probed = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          serverProbeProvider.overrideWithValue((url) async {
            probed.add(url);
            if (url.contains('bad')) throw ApiException(503, 'down');
            return const ServerInfo(
              name: 'Home',
              apiVersion: '1.0.0',
              targetLanguages: ['ja', 'es'],
              features: ServerFeatures(),
            );
          }),
        ],
        child: wrap(const OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('→'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'bad.example.com');
    await tester.tap(find.text('Validate & continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cannot connect'), findsOneWidget);
    expect(prefs.getString('server_base_url'), isNull);

    await tester.enterText(find.byType(TextField), '192.168.1.5:8000');
    await tester.tap(find.text('Validate & continue'));
    await tester.pumpAndSettle();
    expect(probed.last, 'http://192.168.1.5:8000/v1');
    expect(prefs.getString('server_base_url'), 'http://192.168.1.5:8000/v1');

    // 已前進到研究步驟；目標語言依伺服器能力停用不支援者
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Not supported by this server'), findsNWidgets(3)); // ko、fr、de
  });
}
