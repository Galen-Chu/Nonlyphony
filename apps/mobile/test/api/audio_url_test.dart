/// T1.10：audioUrl（FR-12）——302 → Location 解析。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';

void main() {
  test('302 → 回傳 Location 網址，speed 進 query', () async {
    late http.Request seen;
    final client = MockClient((request) async {
      seen = request;
      return http.Response('', 302, headers: {'location': 'https://s3.test/a.mp3?sig=1'});
    });
    final api = NonlyphonyApi(baseUrl: 'http://localhost:55800/v1', client: client);

    final url = await api.audioUrl('v-123', speed: 1.25, token: 'tok');

    expect(url.toString(), 'https://s3.test/a.mp3?sig=1');
    expect(seen.url.path, '/v1/variants/v-123/audio');
    expect(seen.url.queryParameters['speed'], '1.25');
    expect(seen.headers['Authorization'], 'Bearer tok');
    expect(seen.followRedirects, isFalse);
  });

  test('相對 Location → 以伺服器網址補全（API 串流音檔）', () async {
    final client = MockClient(
      (request) async => http.Response('', 302, headers: {
        'location': 'audio/stream?speed=1.0&expires=9&signature=abc',
      }),
    );
    final api = NonlyphonyApi(baseUrl: 'https://my.test/sub/v1', client: client);

    final url = await api.audioUrl('v-123', speed: 1, token: 'tok');

    expect(
      url.toString(),
      'https://my.test/sub/v1/variants/v-123/audio/stream?speed=1.0&expires=9&signature=abc',
    );
  });

  test('非 302 → ApiException', () async {
    final client = MockClient((request) async => http.Response('{}', 200));
    final api = NonlyphonyApi(baseUrl: 'http://localhost:55800/v1', client: client);
    await expectLater(
      api.audioUrl('v-1', speed: 1.0, token: 'tok'),
      throwsA(isA<ApiException>()),
    );
  });

  test('302 但缺 Location → ApiException', () async {
    final client = MockClient((request) async => http.Response('', 302));
    final api = NonlyphonyApi(baseUrl: 'http://localhost:55800/v1', client: client);
    await expectLater(
      api.audioUrl('v-1', speed: 1.0, token: 'tok'),
      throwsA(isA<ApiException>()),
    );
  });
}
