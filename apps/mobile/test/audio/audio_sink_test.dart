/// 播放速度與伺服器音檔下載（FR-12）。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nonlyphony/audio/audio_sink.dart';

void main() {
  test('伺服器音檔已依語速合成，不可再變速；本機檔才變速', () {
    expect(playerSpeedFor(Uri.parse('https://api.test/a?speed=0.5'), 0.5), 1.0);
    expect(playerSpeedFor(Uri.parse('file:///tmp/a.mp3'), 0.5), 0.5);
  });

  test('下載成暫存檔；失敗時拋例外且不留檔案', () async {
    final dir = await Directory.systemTemp.createTemp('sink-test');
    addTearDown(() => dir.delete(recursive: true));
    final url = Uri.parse('http://192.168.1.2:8000/v1/a.mp3');

    final file = await downloadForPlayback(
      MockClient((_) async => http.Response.bytes([1, 2, 3], 200)),
      url,
      dir,
    );
    expect(await file.readAsBytes(), [1, 2, 3]);
    await file.delete();

    await expectLater(
      downloadForPlayback(MockClient((_) async => http.Response('', 403)), url, dir),
      throwsA(isA<HttpException>()),
    );
    expect(dir.listSync(), isEmpty);
  });
}
