/// 刪除個人資料（FR-01.AC-4、ADR-020）：本機與伺服器分開、先確認、失敗如實告知。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/local_audio.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/l10n/generated/app_localizations.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/data_deletion.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/state/sync.dart';
import 'package:nonlyphony/ui/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _server = 'https://a.example/v1';

class _FakeDeletion implements DataDeletion {
  int local = 0;
  int server = 0;
  bool fail = false;

  @override
  Future<void> clearLocal() async => local++;

  @override
  Future<void> deleteFromServer() async {
    server++;
    if (fail) throw ApiException(503, 'down');
  }
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'targets': ['ja', 'en'],
      'researchConsent': true,
      kServerBaseUrlKey: _server,
      '$kLastSyncKey:$_server': '2026-12-01T00:00:00Z',
      '$kLastSyncKey:https://b.example/v1': '2026-12-01T00:00:00Z',
    });
    prefs = await SharedPreferences.getInstance();
  });

  group('DataDeletion', () {
    late AppDb db;
    late Directory dir;
    late List<String> calls;
    late int deleteStatus;
    late ProviderContainer container;

    setUp(() async {
      db = AppDb(NativeDatabase.memory());
      dir = await Directory.systemTemp.createTemp('nonly-del');
      calls = [];
      deleteStatus = 204;
      var issued = 0;
      final client = MockClient((req) async {
        calls.add('${req.method} ${req.url.path} ${req.headers['Authorization'] ?? ''}'.trim());
        if (req.method == 'DELETE') return http.Response('', deleteStatus);
        return http.Response('{"access_token":"t${++issued}"}', 200);
      });
      container = ProviderContainer(overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        appDbProvider.overrideWithValue(db),
        localAudioProvider.overrideWithValue(LocalAudioStore(dir)),
        apiProvider.overrideWith((ref) => NonlyphonyApi(baseUrl: _server, client: client)),
      ]);
      addTearDown(() async {
        container.dispose();
        await db.close();
        await dir.delete(recursive: true);
      });
    });

    test('刪除本機資料：清空句卡、紀錄與音檔，保留設定且不連伺服器', () async {
      await db.into(db.cards).insert(CardsCompanion.insert(cardId: 'c', variantId: 'v'));
      await db.into(db.reviewLogs).insert(ReviewLogsCompanion.insert(
            logId: 'l',
            cardId: 'c',
            questionType: 'cloze',
            rating: 3,
            correct: true,
            reviewedAt: DateTime(2026),
          ));
      final audio = container.read(localAudioProvider);
      await audio.save('v', Uint8List.fromList([1]));

      await container.read(dataDeletionProvider).clearLocal();

      expect(await db.select(db.cards).get(), isEmpty);
      expect(await db.select(db.reviewLogs).get(), isEmpty);
      expect(audio.uriFor('v'), isNull);
      expect(prefs.getStringList('targets'), ['ja', 'en']);
      expect(calls, isEmpty);
    });

    test('刪除伺服器資料：關閉研究參與、換新 Token、本機句卡保留', () async {
      await db.into(db.cards).insert(CardsCompanion.insert(cardId: 'c', variantId: 'v'));
      expect(await container.read(tokenProvider.future), 't1');

      await container.read(dataDeletionProvider).deleteFromServer();

      expect(calls, [
        'POST /v1/auth/anonymous',
        'POST /v1/auth/anonymous', // 快取的 Token 可能過期，刪除前重新取得
        'DELETE /v1/me Bearer t2',
      ]);
      expect(container.read(settingsProvider).researchConsent, isFalse);
      expect(prefs.getBool('researchConsent'), isFalse);
      expect(prefs.containsKey('$kLastSyncKey:$_server'), isFalse);
      expect(prefs.containsKey('$kLastSyncKey:https://b.example/v1'), isTrue);
      expect(await db.select(db.cards).get(), hasLength(1));
      expect(await container.read(tokenProvider.future), 't3');
    });

    test('伺服器刪除失敗：拋出例外，研究參與與同步進度不變', () async {
      deleteStatus = 503;
      await expectLater(
        container.read(dataDeletionProvider).deleteFromServer(),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(settingsProvider).researchConsent, isTrue);
      expect(prefs.containsKey('$kLastSyncKey:$_server'), isTrue);
    });
  });

  group('設定頁', () {
    late _FakeDeletion deletion;

    Future<void> pump(WidgetTester tester, {String locale = 'zh'}) async {
      deletion = _FakeDeletion();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          dataDeletionProvider.overrideWithValue(deletion),
        ],
        child: MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> open(WidgetTester tester, String label) async {
      await tester.scrollUntilVisible(find.text(label), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('取消則不刪除；確認後刪除本機資料', (tester) async {
      await pump(tester);
      await open(tester, '刪除本機資料');
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(deletion.local, 0);

      await open(tester, '刪除本機資料');
      await tester.tap(find.widgetWithText(FilledButton, '刪除'));
      await tester.pumpAndSettle();
      expect((deletion.local, deletion.server), (1, 0));
      expect(find.text('已刪除本機資料'), findsOneWidget);
    });

    testWidgets('伺服器刪除失敗時不顯示成功', (tester) async {
      await pump(tester, locale: 'en');
      deletion.fail = true;
      await open(tester, 'Delete data on server');
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(deletion.server, 1);
      expect(find.text('Server data deleted'), findsNothing);
      expect(find.textContaining("Couldn't delete"), findsOneWidget);
    });

    testWidgets('360px 寬、字型放大兩倍時不破版', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pump(tester);
      await open(tester, '刪除伺服器上的資料');
      expect(find.textContaining('已公開的社群句子會保留'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
