/// 收藏句卡（T1.13、FR-17）：drift 本機資料庫；每個目標語言一張卡。
library;

import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../audio/local_audio.dart';
import '../db/app_db.dart';
import '../ui/language_card.dart';
import 'session.dart';

class CardCollection {
  CardCollection(this._db, {this.onSaved});

  final AppDb _db;

  /// T2.15（FR-17.AC-3）：收藏寫入後觸發（fire-and-forget：下載 1.0x 音檔離線用；
  /// 失敗只影響離線快取，不影響收藏本身）
  final Future<void> Function(String variantId)? onSaved;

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
      unawaited(_notifySaved(view.variantId!));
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
    if (existing.deleted) unawaited(_notifySaved(view.variantId!));
  }

  /// FR-17.AC-3：收藏成功後最佳努力下載離線音檔（fire-and-forget 側通道，
  /// 任何失敗都不得影響收藏流程或測試穩定性）
  Future<void> _notifySaved(String variantId) async {
    final hook = onSaved;
    if (hook == null) return;
    try {
      await hook(variantId);
    } on Object {
      // 下載失敗（含測試樁未實作的下載方法）不影響收藏流程
    }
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
  (ref) => CardCollection(
    ref.watch(appDbProvider),
    onSaved: (variantId) => _downloadForOffline(ref, variantId),
  ),
);

/// FR-17.AC-3：收藏後下載 1.0x 音檔到本機（未接線或已有快取則跳過；錯誤由
/// CardCollection._notifySaved 吞掉——離線複習為最佳努力功能）
Future<void> _downloadForOffline(Ref ref, String variantId) async {
  final store = ref.read(localAudioProvider);
  if (!store.isEnabled || store.uriFor(variantId) != null) return;
  final api = ref.read(apiProvider);
  final token = await ref.read(tokenProvider.future);
  final url = await api.audioUrl(variantId, speed: 1.0, token: token);
  await store.save(variantId, await api.downloadAudio(url));
}

/// 本機資料庫（main() 開啟後覆寫；測試以 NativeDatabase.memory 注入）
final appDbProvider = Provider<AppDb>(
  (ref) => throw UnimplementedError('須在 main() 以 ProviderScope overrides 覆寫'),
);

final collectedVariantIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(cardCollectionProvider).watchCollectedVariantIds(),
);
