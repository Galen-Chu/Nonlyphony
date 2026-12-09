/// 連線階段狀態：裝置 ID、訪客 Token、API 客戶端（T1.06）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import 'settings.dart';

/// API 基底 URL（階段 1 開發預設本機 dev compose；T2.13 切換伺服器）
final apiBaseUrlProvider = Provider<String>((ref) => 'http://localhost:55800/v1');

final apiProvider = Provider<NonlyphonyApi>((ref) {
  return NonlyphonyApi(baseUrl: ref.watch(apiBaseUrlProvider));
});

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

/// 訪客 Token（FR-01 匿名）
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
