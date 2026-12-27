/// 刪除個人資料（FR-01.AC-4、ADR-020）：本機與伺服器分開，互不影響。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/local_audio.dart';
import 'collection.dart';
import 'session.dart';
import 'settings.dart';
import 'sync.dart';

class DataDeletion {
  DataDeletion(this._ref);

  final Ref _ref;

  /// 句卡、複習紀錄與離線音檔；學習設定與伺服器網址保留
  Future<void> clearLocal() async {
    await _ref.read(appDbProvider).wipe();
    await _ref.read(localAudioProvider).clear();
  }

  /// 目前伺服器上的個人資料；失敗時拋出例外，本機狀態不變
  Future<void> deleteFromServer() async {
    // 重建客戶端以取得新 Token：快取的 Token 可能已過期
    _ref.invalidate(apiProvider);
    _ref.invalidate(tokenProvider);
    final api = _ref.read(apiProvider);
    final syncKey = '$kLastSyncKey:${_ref.read(apiBaseUrlProvider)}';
    final consentKey = '$kConsentSentKey:${_ref.read(apiBaseUrlProvider)}';
    await api.deleteMe(token: await _ref.read(tokenProvider.future));

    // 關閉研究參與，否則下次複習又會把紀錄傳上去
    await _ref.read(settingsProvider.notifier).setResearchConsent(false);
    await _ref.read(sharedPrefsProvider).remove(syncKey);
    await _ref.read(sharedPrefsProvider).remove(consentKey);
    // 原 Token 已失效；之後使用時會以新的訪客身分連線
    _ref.invalidate(apiProvider);
    _ref.invalidate(tokenProvider);
  }
}

final dataDeletionProvider = Provider<DataDeletion>(DataDeletion.new);
