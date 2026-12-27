/// T1.17：假名化同步（FR-24 AC-3/4）——只有同意者上傳、payload 無原文。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/state/settings.dart';
import 'package:nonlyphony/state/sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements NonlyphonyApi {
  final consentCalls = <bool>[];
  bool? serverConsent = true;
  bool offline = false;
  final syncCalls = <({DateTime? since, List<Map<String, dynamic>> cards, List<Map<String, dynamic>> logs})>[];

  @override
  Future<SyncResult> sync({
    DateTime? since,
    required List<Map<String, dynamic>> cards,
    required List<Map<String, dynamic>> logs,
    required String token,
  }) async {
    if (serverConsent != true) throw ApiException(403, 'no consent');
    syncCalls.add((since: since, cards: cards, logs: logs));
    return SyncResult(serverTime: DateTime.parse('2026-12-10T12:00:00Z'));
  }

  @override
  Future<void> putConsent({required bool research, required String token}) async {
    if (offline) throw ApiException(503, 'offline');
    consentCalls.add(research);
    serverConsent = research;
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDb db;
  late _FakeApi api;
  late SharedPreferences prefs;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    api = _FakeApi();
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'researchConsent': true,
      kServerBaseUrlKey: kDefaultServerBaseUrl,
    });
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(overrides: [
      appDbProvider.overrideWithValue(db),
      apiProvider.overrideWithValue(api),
      tokenProvider.overrideWith((ref) async => 'tok'),
      sharedPrefsProvider.overrideWithValue(prefs),
    ]);
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  Future<void> seed() async {
    await db.into(db.cards).insert(CardsCompanion.insert(
          cardId: 'c-1',
          variantId: 'v-1',
          lang: const Value('ja'),
          variantText: const Value('今日はいい天気です'), // 原文快照：不得離開裝置
          sourceText: const Value('今天天氣很好'),
          phraseId: const Value('p-1'),
          // 釘在過去：否則種子卡的 updated_at=now 會在真實時間越過
          // 2026-12-10T12:00Z 後被誤判為「last_sync 之後的新資料」（時間炸彈）
          updatedAt: Value(DateTime.utc(2026, 12, 10, 11)),
        ));
    await db.into(db.reviewLogs).insert(ReviewLogsCompanion.insert(
          logId: 'l-1',
          cardId: 'c-1',
          questionType: 'listen_choose',
          rating: 3,
          correct: true,
          reviewedAt: DateTime.parse('2026-12-10T11:00:00Z'),
        ));
  }

  test('AC-3：同意者上傳 FSRS 欄位（無原文）、記錄 last_sync_at（每伺服器）', () async {
    await seed();
    await container.read(syncServiceProvider).run();

    expect(api.syncCalls, hasLength(1));
    final call = api.syncCalls.single;
    expect(call.cards.single['card_id'], 'c-1');
    expect(call.cards.single['state'], 'new');
    // NFR-10：payload 不含任何文字欄位
    expect(call.cards.single.containsKey('variant_text'), isFalse);
    expect(call.cards.single.containsKey('source_text'), isFalse);
    expect(call.logs.single['question_type'], 'listen_choose');
    // T2.13（FR-26.AC-3）：進度鍵含伺服器（預設伺服器）
    expect(
      prefs.getString('$kLastSyncKey:$kDefaultServerBaseUrl'),
      '2026-12-10T12:00:00.000Z',
    );
  });

  test('last_sync_at 之後無新資料 → payload 空', () async {
    await seed();
    await prefs.setString('$kLastSyncKey:$kDefaultServerBaseUrl', '2026-12-10T12:00:00Z');
    await container.read(syncServiceProvider).run();
    expect(api.syncCalls.single.cards, isEmpty);
    expect(api.syncCalls.single.logs, isEmpty);
  });

  test('AC-4：未同意 → 不上傳', () async {
    await prefs.setBool('researchConsent', false);
    await seed();
    // settingsProvider 已建立：直接重建 container 反映新 prefs
    container.dispose();
    container = ProviderContainer(overrides: [
      appDbProvider.overrideWithValue(db),
      apiProvider.overrideWithValue(api),
      tokenProvider.overrideWith((ref) async => 'tok'),
      sharedPrefsProvider.overrideWithValue(prefs),
    ]);
    await container.read(syncServiceProvider).run();
    expect(api.syncCalls, isEmpty);
  });

  test('伺服器沒有同意紀錄 → 補送後重試，紀錄不遺失', () async {
    api.serverConsent = null;
    await seed();
    await container.read(syncServiceProvider).run();
    expect(api.consentCalls, [true]);
    expect(api.syncCalls.single.cards, hasLength(1));
  });

  test('離線時撤回 → 之後補送一次，且不再上傳', () async {
    final sync = container.read(syncServiceProvider);
    api.offline = true;
    await container.read(settingsProvider.notifier).setResearchConsent(false);
    await sync.pushConsent();
    expect(api.serverConsent, isTrue);

    api.offline = false;
    await sync.run();
    await sync.run();
    expect(api.consentCalls, [false]);
    expect(api.syncCalls, isEmpty);
  });

  test('從未同意者不會為此連線伺服器', () async {
    await container.read(settingsProvider.notifier).setResearchConsent(false);
    await container.read(syncServiceProvider).run();
    expect(api.consentCalls, isEmpty);
  });
}
