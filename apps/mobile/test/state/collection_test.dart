/// T1.13：收藏句卡（FR-17 AC-1/2）——drift 本機資料庫。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/ui/language_card.dart';

VariantView _view(String lang, String id) => VariantView(
      lang: lang,
      variantId: id,
      text: 'text-$lang',
      romanization: 'ro-$lang',
      status: VariantStatus.done,
    );

/// drift 的 watch 查詢在背景執行，需要真實事件迴圈輪轉後串流才會送值
Future<void> flushStreams() async {
  await Future<void>.delayed(const Duration(milliseconds: 120));
}

void main() {
  late AppDb db;
  late CardCollection collection;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
    collection = CardCollection(db);
    addTearDown(db.close);
  });

  test('FR-17.AC-1：收藏寫入卡片（含本機快照欄位）', () async {
    await collection.toggle(_view('ja', 'v-ja'), '今天天氣很好');
    final rows = await db.select(db.cards).get();
    expect(rows, hasLength(1));
    final row = rows.single;
    expect(row.variantId, 'v-ja');
    expect(row.lang, 'ja');
    expect(row.sourceText, '今天天氣很好');
    expect(row.variantText, 'text-ja');
    expect(row.romanization, 'ro-ja');
    expect(row.deleted, isFalse);
    expect(row.state, 'new');
  });

  test('FR-17.AC-2：再點同一張卡 → 取消（soft delete），狀態串流反映', () async {
    final idsStream = collection.watchCollectedVariantIds();
    final collected = <Set<String>>[];
    final sub = idsStream.listen(collected.add);
    await flushStreams();

    await collection.toggle(_view('ja', 'v-ja'), '原文');
    await flushStreams();
    expect(collected.last, {'v-ja'});
    await collection.toggle(_view('ja', 'v-ja'), '原文');
    await flushStreams();
    expect(collected.last, isEmpty);
    // 列仍存在但 deleted = true
    final rows = await db.select(db.cards).get();
    expect(rows.single.deleted, isTrue);
    // 再收藏 → 回來
    await collection.toggle(_view('ja', 'v-ja'), '原文');
    await flushStreams();
    expect(collected.last, {'v-ja'});
    await sub.cancel();
  });

  test('全部收藏：每個目標語言各一張、不重複', () async {
    await collection.toggle(_view('ja', 'v-ja'), '原文');
    await collection.collectAll([
      _view('ja', 'v-ja'),
      _view('en', 'v-en'),
      _view('es', 'v-es'),
    ], '原文');
    final rows = await db.select(db.cards).get();
    expect(rows.map((c) => c.variantId).toSet(), {'v-ja', 'v-en', 'v-es'});
    expect(rows.where((c) => !c.deleted), hasLength(3));
  });

  // provider（cardCollectionProvider→appDbProvider）接線由 widget 測試覆蓋：
  // 星星按鈕 → 注入的真實 in-memory db 出現列。
}
