/// 收藏句卡（T1.13、FR-17）：drift 本機資料庫；每個目標語言一張卡。
library;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../db/app_db.dart';
import '../ui/language_card.dart';

class CardCollection {
  CardCollection(this._db);

  final AppDb _db;

  /// 已收藏的 variantId 集合（卡片顯示收藏狀態）
  Stream<Set<String>> watchCollectedVariantIds() =>
      _db.watchActiveCards().map((rows) => rows.map((c) => c.variantId).toSet());

  /// FR-17.AC-2：切換收藏（再點取消＝soft delete）
  Future<void> toggle(VariantView view, String sourceText) async {
    final existing = await (_db.select(_db.cards)
          ..where((c) => c.variantId.equals(view.variantId!)))
        .getSingleOrNull();
    if (existing == null) {
      await (_db.into(_db.cards).insert(
            CardsCompanion.insert(
              cardId: const Uuid().v4(),
              variantId: view.variantId!,
              lang: Value(view.lang),
              sourceText: Value(sourceText),
              variantText: Value(view.text ?? ''),
              romanization: Value(view.romanization),
              phraseId: Value(view.phraseId ?? ''),
            ),
          ));
      return;
    }
    await (_db.update(_db.cards)
          ..where((c) => c.variantId.equals(view.variantId!)))
        .write(CardsCompanion(
      deleted: Value(!existing.deleted),
      // 重新收藏時刷新內容快照（同一 variant 文字不變，保險起見同步）
      lang: Value(view.lang),
      sourceText: Value(sourceText),
      variantText: Value(view.text ?? ''),
      romanization: Value(view.romanization),
      phraseId: Value(view.phraseId ?? ''),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// S03 底部「全部收藏」：所有完成卡片一次收藏
  Future<void> collectAll(List<VariantView> views, String sourceText) async {
    for (final v in views) {
      if (v.variantId == null) continue;
      final already = await (_db.select(_db.cards)
            ..where((c) => c.variantId.equals(v.variantId!) & c.deleted.equals(false)))
          .getSingleOrNull();
      if (already != null) continue;
      await toggle(v, sourceText);
    }
  }
}

final cardCollectionProvider = Provider<CardCollection>(
  (ref) => CardCollection(ref.watch(appDbProvider)),
);

/// 本機資料庫（main() 開啟後覆寫；測試以 NativeDatabase.memory 注入）
final appDbProvider = Provider<AppDb>(
  (ref) => throw UnimplementedError('須在 main() 以 ProviderScope overrides 覆寫'),
);

final collectedVariantIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(cardCollectionProvider).watchCollectedVariantIds(),
);
