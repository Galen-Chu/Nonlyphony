/// 假名化同步（T1.17、FR-24.AC-3/4）：僅研究同意者、僅 FSRS 欄位（無原文，NFR-10）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import 'collection.dart';
import 'session.dart';
import 'settings.dart';

const kLastSyncKey = 'last_sync_at'; // FR-26.AC-3：實際鍵含伺服器（每部各自起算）

/// 伺服器目前記錄的研究同意；鍵含伺服器，缺少時表示未曾告知
const kConsentSentKey = 'research_consent_sent';

class SyncService {
  SyncService(this._ref);

  final Ref _ref;

  String get _consentKey => '$kConsentSentKey:${_ref.read(apiBaseUrlProvider)}';

  /// 把目前的研究同意告知伺服器；失敗時靜默，留待下次 [run] 補送
  Future<void> pushConsent() async {
    try {
      if (!_ref.read(serverConfiguredProvider)) return;
      await _sendConsent(_ref.read(settingsProvider).researchConsent);
    } on Exception {
      // 離線：見 run()
    }
  }

  Future<void> _sendConsent(bool value) async {
    final key = _consentKey;
    final prefs = _ref.read(sharedPrefsProvider);
    // 撤回時先記為「伺服器仍是同意」，送達後才更新，中途失敗才會補送
    if (!value) await prefs.setBool(key, true);
    final api = _ref.read(apiProvider);
    await api.putConsent(research: value, token: await _ref.read(tokenProvider.future));
    await prefs.setBool(key, value);
  }

  /// 最佳努力：失敗靜默（下次再試）；未同意者直接返回（AC-4 不上傳）
  Future<void> run() async {
    try {
      final prefs = _ref.read(sharedPrefsProvider);
      if (!_ref.read(settingsProvider).researchConsent) {
        if (prefs.getBool(_consentKey) ?? false) await _sendConsent(false);
        return;
      }
      final db = _ref.read(appDbProvider);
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
      Future<SyncResult> upload() =>
          api.sync(since: since, cards: cardPayload, logs: logPayload, token: token);
      SyncResult result;
      try {
        result = await upload();
      } on ApiException catch (e) {
        if (e.statusCode != 403) rethrow;
        // 伺服器尚未記錄同意（當時離線、換伺服器或事後才開啟）：補送後重試一次
        await _sendConsent(true);
        result = await upload();
      }
      await prefs.setBool(_consentKey, true);
      await prefs.setString(lastSyncKey, result.serverTime.toIso8601String());
    } on Exception {
      // 最佳努力：不阻斷使用者流程
    }
  }
}

final syncServiceProvider = Provider<SyncService>(SyncService.new);
