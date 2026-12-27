/// T2.13：切換伺服器（FR-26 AC-1/2/3）。
library;

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/db/app_db.dart' as appdb;
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/ui/language_card.dart';
import 'package:nonlyphony/ui/settings_screen.dart';
import 'package:nonlyphony/ui/target_picker.dart' show unsupportedOf;
import 'package:shared_preferences/shared_preferences.dart';

const _goodInfo = ServerInfo(
  name: 'My Self-host',
  apiVersion: '1.0.0',
  targetLanguages: ['ja', 'es'],
  features: ServerFeatures(),
);

Future<SharedPreferences> seededPrefs() async {
  SharedPreferences.setMockInitialValues({
    'onboardingComplete': true,
    'nativeLang': 'zh-Hant',
    'targets': ['ja', 'en'],
    'api_device_id': 'device-t2-13',
  });
  return SharedPreferences.getInstance();
}

Widget settingsApp(SharedPreferences prefs, {ServerProbe? probe}) => ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        tokenProvider.overrideWith((ref) async => 'tok'),
        if (probe != null) serverProbeProvider.overrideWithValue(probe),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: const SettingsScreen(),
      ),
    );

void main() {
  testWidgets('FR-26.AC-1：驗證成功 → 切換（prefs 更新＋能力記錄）', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(settingsApp(
      prefs,
      probe: (url) async => _goodInfo,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('切換伺服器'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://my.example.com');
    await tester.tap(find.text('驗證並切換'));
    await tester.pumpAndSettle();

    // 自動補 /v1；套用新 URL 與伺服器能力
    expect(prefs.getString('server_base_url'), 'https://my.example.com/v1');
    expect(prefs.getStringList('server_target_languages'), ['ja', 'es']);
    expect(find.text('已切換到 My Self-host'), findsOneWidget);
    expect(find.text('目前: https://my.example.com/v1'), findsOneWidget);
  });

  testWidgets('FR-26.AC-1：驗證失敗 → 保留原設定並顯示錯誤', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(settingsApp(
      prefs,
      probe: (url) async => throw ApiException(503, 'server info failed'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('切換伺服器'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://bad.example.com');
    await tester.tap(find.text('驗證並切換'));
    await tester.pumpAndSettle();

    expect(prefs.getString('server_base_url'), isNull, reason: '失敗不得寫入');
    expect(prefs.getStringList('server_target_languages'), isNull);
    expect(find.text('無法連線或驗證失敗，已保留原本伺服器。'), findsOneWidget);
  });

  testWidgets('FR-26.AC-2：不支援的語言選項停用＋標示', (tester) async {
    final prefs = await seededPrefs();
    await prefs.setStringList('server_target_languages', ['ja', 'es']);
    await tester.pumpWidget(settingsApp(prefs));
    await tester.pumpAndSettle();

    // 開啟調整面板：en/de/ko/fr 標示不支援（伺服器僅 ja/es）
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.text('此伺服器不支援'), findsNWidgets(4));

    // 已選但變成不支援的英文：可取消（否則儲存被鎖死）→ 取消 en
    await tester.tap(find.text('英文').first);
    await tester.pump();
    // 取消後再點：不得重新選取（不支援＋未選 → 停用）
    await tester.tap(find.text('英文').first);
    await tester.pump();
    // 點支援的西班牙文正常加入
    await tester.tap(find.text('西班牙文').first);
    await tester.pump();
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('targets'), ['ja', 'es']);
  });

  testWidgets('FR-26.AC-3：切換伺服器後本機句卡保留', (tester) async {
    final prefs = await seededPrefs();
    final db = appdb.AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    // 先收藏一張卡（本機 drift）
    final collection = CardCollection(db);
    await collection.toggle(
      const VariantView(lang: 'ja', variantId: 'v-local-1', text: 'こんにちは'),
      '你好',
    );

    await tester.pumpWidget(settingsApp(
      prefs,
      probe: (url) async => _goodInfo,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('切換伺服器'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://new.example.com');
    await tester.tap(find.text('驗證並切換'));
    await tester.pumpAndSettle();

    // 句卡仍在（本機資料與伺服器無關）
    final rows = await db.select(db.cards).get();
    expect(rows, hasLength(1));
    expect(rows.single.variantId, 'v-local-1');
  });

  testWidgets('FR-26.AC-3：同步進度以伺服器為單位分開', (tester) async {
    final prefs = await seededPrefs();
    await prefs.setString('last_sync_at:http://old.example.com/v1', '2026-01-01T00:00:00Z');
    await tester.pumpWidget(settingsApp(
      prefs,
      probe: (url) async => _goodInfo,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('切換伺服器'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://new.example.com');
    await tester.tap(find.text('驗證並切換'));
    await tester.pumpAndSettle();

    // 新伺服器沒有自己的 last_sync_at → 下次同步從頭上傳
    expect(prefs.getString('last_sync_at:https://new.example.com/v1'), isNull);
    expect(prefs.getString('last_sync_at:http://old.example.com/v1'), isNotNull);
  });

  testWidgets('回應不是 Nonlyphony 伺服器（TypeError）→ 顯示錯誤而非卡住', (tester) async {
    final prefs = await seededPrefs();
    await tester.pumpWidget(settingsApp(prefs, probe: (url) async => throw TypeError()));
    await tester.pumpAndSettle();
    expect(find.text('目前: 尚未設定'), findsOneWidget);

    await tester.tap(find.text('切換伺服器'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'example.com');
    await tester.tap(find.text('驗證並切換'));
    await tester.pumpAndSettle();
    expect(find.text('無法連線或驗證失敗，已保留原本伺服器。'), findsOneWidget);
    expect(find.text('驗證並切換'), findsOneWidget);
  });

  test('normalizeServerUrl：補通訊協定與 /v1', () {
    for (final (input, expected) in [
      ('https://a.com', 'https://a.com/v1'),
      (' https://a.com/v1/ ', 'https://a.com/v1'),
      ('https://a.com/sub/', 'https://a.com/sub/v1'),
      ('a.com', 'https://a.com/v1'),
      ('a.com:8443', 'https://a.com:8443/v1'),
      ('192.168.1.5:8000', 'http://192.168.1.5:8000/v1'),
      ('localhost:55800', 'http://localhost:55800/v1'),
      ('', null),
      ('https://', null),
      ('ftp://a.com', null),
    ]) {
      expect(normalizeServerUrl(input), expected, reason: input);
    }
  });

  test('unsupportedOf：未記錄能力＝空集合（全部支援）', () {
    expect(unsupportedOf(null), isEmpty);
    expect(unsupportedOf({'ja'}), containsAll(['en', 'ko', 'es', 'fr', 'de']));
  });
}
