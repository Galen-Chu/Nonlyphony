/// 假名化同步（T1.17、FR-24.AC-3/4）：僅研究同意者、僅 FSRS 欄位（無原文，NFR-10）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'collection.dart';
import 'session.dart';
import 'settings.dart';

const kLastSyncKey = 'last_sync_at'; // FR-26.AC-3：實際鍵含伺服器（每部各自起算）

class SyncService {
  SyncService(this._ref);

  final Ref _ref;

  /// 最佳努力：失敗靜默（下次再試）；未同意者直接返回（AC-4 不上傳）
  Future<void> run() async {
    try {
      if (!_ref.read(settingsProvider).researchConsent) return;
      final db = _ref.read(appDbProvider);
      final prefs = _ref.read(sharedPrefsProvider);
      // AC-3：同步進度以伺服器為單位分開（切換伺服器後從頭上傳）
      final lastSyncKey = '$kLastSyncKey:${_ref.read(apiBaseUrlProvider)}';
      final since = DateTime.tryParse(prefs.getString(lastSyncKey) ?? '');

      final cards = await db.select(db.cards).get();
      final logs = await db.select(db.reviewLogs).get();
      final cardPayload = cards
          .where((c) => since == null || c.updatedAt.isAfter(since))
          .map((c) => {
                'card_id': c.cardId,
                'variant_id': c.variantId,
                'stability': c.stability,
                'difficulty': c.difficulty,
                'reps': c.reps,
                'lapses': c.lapses,
                'state': c.state,
                'due_at': c.dueAt.toIso8601String(),
                'deleted': c.deleted,
                'updated_at': c.updatedAt.toIso8601String(),
              })
          .toList();
      final logPayload = logs
          .where((l) => since == null || l.reviewedAt.isAfter(since))
          .map((l) => {
                'log_id': l.logId,
                'card_id': l.cardId,
                'question_type': l.questionType,
                'rating': l.rating,
                'correct': l.correct,
                if (l.confusedWithLang != null) 'confused_with_lang': l.confusedWithLang,
                if (l.pronunciationGrade != null)
                  'pronunciation_grade': l.pronunciationGrade,
                'is_delayed_test': l.isDelayedTest,
                'reviewed_at': l.reviewedAt.toIso8601String(),
              })
          .toList();

      final api = _ref.read(apiProvider);
      final token = await _ref.read(tokenProvider.future);
      final result = await api.sync(
        since: since,
        cards: cardPayload,
        logs: logPayload,
        token: token,
      );
      await prefs.setString(lastSyncKey, result.serverTime.toIso8601String());
    } on Exception {
      // 最佳努力：不阻斷使用者流程
    }
  }
}

final syncServiceProvider = Provider<SyncService>(SyncService.new);
