/// T2.03：設定頁調整目標語言（FR-02.AC-4）＋FR-03 提示於設定流程亦可見。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('FR-02.AC-4：設定頁可調整目標語言並立即生效', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'nativeLang': 'zh-Hant',
      'targets': ['ja', 'en'],
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en'), Locale('zh')],
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 開啟調整面板
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.text('Adjust target languages'), findsOneWidget);

    // 原選已勾選：ja/en（加 Spanish → 3 種）
    await tester.tap(find.text('Spanish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // 儲存後 prefs 更新（順序：原有在前、新增在後）→ 之後的翻譯立即套用
    expect(prefs.getStringList('targets'), ['ja', 'en', 'es']);
  });

  testWidgets('調整面板低於 2 種不能儲存（FR-02.AC-3 於設定頁）', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'nativeLang': 'zh-Hant',
      'targets': ['ja', 'en'],
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en'), Locale('zh')],
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japanese'));
    await tester.tap(find.text('English'));
    await tester.pump();

    final saveBtn = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Save'), matching: find.byType(FilledButton)),
    );
    expect(saveBtn.onPressed, isNull);
    expect(prefs.getStringList('targets'), ['ja', 'en'], reason: '不應寫入未達下限的選擇');
  });
}
