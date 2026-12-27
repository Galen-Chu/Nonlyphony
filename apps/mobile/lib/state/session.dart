/// 連線階段狀態：裝置 ID、訪客 Token、API 客戶端（T1.06）；
/// 切換伺服器（T2.13、FR-26）——base URL 與伺服器能力存裝置。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import 'settings.dart';

/// 只供本機開發；正式版由使用者在首次設定時輸入（FR-26.AC-4、ADR-018）
const kDefaultServerBaseUrl = 'http://localhost:55800/v1';
const kServerBaseUrlKey = 'server_base_url';
const kServerTargetsKey = 'server_target_languages';

/// API 基底 URL（FR-26：切換伺服器＝寫入 prefs 後 invalidate）
final apiBaseUrlProvider = Provider<String>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  return prefs.getString(kServerBaseUrlKey) ?? kDefaultServerBaseUrl;
});

/// 使用者是否已設定伺服器（FR-26.AC-4）
final serverConfiguredProvider = Provider<bool>(
  (ref) => ref.watch(sharedPrefsProvider).containsKey(kServerBaseUrlKey),
);

/// 使用者輸入 → API 基底網址；無法解析時回 null。
///
/// 補上 `/v1`；沒寫通訊協定時，網域用 https，IP 與 localhost 用 http（區網自架）。
String? normalizeServerUrl(String input) {
  var text = input.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) {
    final host = Uri.tryParse('http://$text')?.host ?? '';
    final isLocal = host == 'localhost' || RegExp(r'^\d+(\.\d+){3}$').hasMatch(host);
    text = '${isLocal ? 'http' : 'https'}://$text';
  }
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) return null;
  if (!uri.isScheme('http') && !uri.isScheme('https')) return null;
  final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
  final apiPath = path.endsWith('/v1') ? path : '$path/v1';
  return '${uri.scheme}://${uri.authority}$apiPath';
}

final apiProvider = Provider<NonlyphonyApi>((ref) {
  return NonlyphonyApi(baseUrl: ref.watch(apiBaseUrlProvider));
});

/// FR-26.AC-2：目前伺服器支援的目標語言（null＝未記錄，視為全部支援）
final serverTargetLanguagesProvider = Provider<Set<String>?>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  return prefs.getStringList(kServerTargetsKey)?.toSet();
});

/// FR-26.AC-1：驗證成功後套用新伺服器（寫 prefs＋重建客戶端鏈）
class ServerSwitchController {
  ServerSwitchController(this._ref);

  final Ref _ref;

  Future<void> apply(String baseUrl, ServerInfo info) async {
    final prefs = _ref.read(sharedPrefsProvider);
    await prefs.setString(kServerBaseUrlKey, baseUrl);
    await prefs.setStringList(kServerTargetsKey, info.targetLanguages);
    // sharedPrefsProvider 不會因寫入而通知： invalidate 兩個根，
    // apiProvider→tokenProvider 依 watch 關係自動級聯失效
    _ref.invalidate(apiBaseUrlProvider);
    _ref.invalidate(serverConfiguredProvider);
    _ref.invalidate(serverTargetLanguagesProvider);
  }
}

final serverSwitchProvider = Provider<ServerSwitchController>(ServerSwitchController.new);

/// 候選伺服器探測（測試可覆寫；預設建立拋棄式客戶端呼叫 /server/info）
typedef ServerProbe = Future<ServerInfo> Function(String baseUrl);

final serverProbeProvider = Provider<ServerProbe>(
  (ref) => (baseUrl) => NonlyphonyApi(baseUrl: baseUrl).serverInfo(),
);

/// 裝置匿名 ID（存裝置；伺服器只存雜湊——ADR-007）
final deviceIdProvider = Provider<String>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  final existing = prefs.getString('api_device_id');
  if (existing != null && existing.isNotEmpty) return existing;
  final id = deviceIdFromPrefs(prefs.getKeys().fold<Map<String, Object?>>({}, (m, k) {
    m[k] = prefs.get(k);
    return m;
  }));
  prefs.setString('api_device_id', id);
  return id;
});

/// 訪客 Token（FR-01 匿名；每部伺服器各自建立——AC-3 帳號以伺服器為單位）
final tokenProvider = FutureProvider<String>((ref) async {
  final api = ref.watch(apiProvider);
  final deviceId = ref.watch(deviceIdProvider);
  return api.anonymousToken(
    readDeviceId: () {
      final prefs = ref.watch(sharedPrefsProvider);
      return prefs.getString('api_device_id') ?? deviceId;
    },
  );
});
