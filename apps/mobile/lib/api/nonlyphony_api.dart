/// Nonlyphony API 客戶端（T1.06：SSE 翻譯串流；FR-04）。
///
/// 完整型別客戶端由 packages/api-client/dart 產生，此處為骨架期所需的最小實作
/// （SSE 串流不在生成器覆蓋範圍）。
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class SseEvent {
  const SseEvent({required this.event, required this.data});

  final String event;
  final Map<String, dynamic> data;
}

class TranslateRequest {
  const TranslateRequest({
    required this.text,
    required this.targets,
    this.sourceLang,
    this.register = 'neutral',
  });

  final String text;
  final List<String> targets;
  final String? sourceLang;
  final String register;

  Map<String, dynamic> toJson() => {
        'text': text,
        'targets': targets,
        'register': register,
        if (sourceLang != null) 'source_lang': sourceLang,
      };
}

class NonlyphonyApi {
  NonlyphonyApi({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl; // 如 http://localhost:55800/v1
  final http.Client _client;
  String? _token;

  /// FR-01：訪客以裝置匿名 ID 取得 Token（App 端產生 UUID，伺服器只存雜湊）
  Future<String> anonymousToken({required String Function() readDeviceId}) async {
    if (_token != null) return _token!;
    final deviceId = readDeviceId();
    final resp = await _client.post(
      Uri.parse('$baseUrl/auth/anonymous'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'device_id': deviceId, 'native_lang': 'zh-Hant'}),
    );
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'anonymous auth failed');
    }
    _token = (jsonDecode(resp.body) as Map<String, dynamic>)['access_token'] as String;
    return _token!;
  }

  /// FR-04.AC-1：SSE 串流——任一語言完成即可收到 variant 事件
  Stream<SseEvent> translate(TranslateRequest req, {required String token}) {
    final controller = StreamController<SseEvent>();
    () async {
      try {
        final request = http.Request('POST', Uri.parse('$baseUrl/phrases/translate'))
          ..headers['Authorization'] = 'Bearer $token'
          ..headers['Content-Type'] = 'application/json'
          ..headers['Accept'] = 'text/event-stream'
          ..body = jsonEncode(req.toJson());
        final response = await _client.send(request);
        if (response.statusCode != 200) {
          throw ApiException(response.statusCode, 'translate failed');
        }
        final lines = <String>[];
        await for (final chunk in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
          if (chunk.isEmpty) {
            if (lines.isNotEmpty) {
              final event = _pick(lines, 'event:') ?? 'message';
              final dataRaw = _pick(lines, 'data:');
              if (dataRaw != null && dataRaw != '[DONE]') {
                controller.add(
                  SseEvent(event: event, data: jsonDecode(dataRaw) as Map<String, dynamic>),
                );
              }
            }
            lines.clear();
          } else {
            lines.add(chunk);
          }
        }
        await controller.close();
      } catch (e) {
        controller.addError(e);
      }
    }();
    return controller.stream;
  }

  String? _pick(List<String> lines, String prefix) {
    for (final line in lines) {
      if (line.startsWith(prefix)) return line.substring(prefix.length).trim();
    }
    return null;
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// 裝置 ID：首次產生 UUID 存 shared_preferences（openapi：App 首次啟動產生）
String deviceIdFromPrefs(Map<String, Object?> prefs) {
  final existing = prefs['api_device_id'];
  if (existing is String && existing.isNotEmpty) return existing;
  return 'device-${const Uuid().v4()}';
}
