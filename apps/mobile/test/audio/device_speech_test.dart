/// T3.03 FR-27：裝置端 TTS 離線後備與 locale 映射。
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/device_speech.dart';
import 'package:nonlyphony/audio/local_audio.dart';
import 'package:nonlyphony/state/session.dart';

class _FakeApi implements NonlyphonyApi {
  _FakeApi({this.audioUrlThrows = false});

  final bool audioUrlThrows;
  final audioCalls = <String>[];

  @override
  Future<Uri> audioUrl(String variantId,
      {required double speed, required String token}) async {
    audioCalls.add(variantId);
    if (audioUrlThrows) throw ApiException(503, 'offline');
    return Uri.parse('https://s3.test/audio-$variantId.mp3');
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDeviceTts implements DeviceTts {
  _FakeDeviceTts({this.availableLangs = const {'ja'}});

  final Set<String> availableLangs;
  final synthesizeCalls = <(String, String)>[];

  @override
  Future<bool> isLanguageAvailable(String lang) async =>
      availableLangs.contains(lang);

  @override
  Future<Uri?> synthesizeToFile(String text, String lang, String outPath) async {
    synthesizeCalls.add((lang, outPath));
    final f = File(outPath);
    await f.parent.create(recursive: true);
    await f.writeAsBytes([1, 2, 3], flush: true);
    return f.uri;
  }
}

void main() {
  test('localeIdOf：支援語言映射到 OS locale、未知語言原樣回傳', () {
    expect(localeIdOf('zh-Hant'), 'zh-TW');
    expect(localeIdOf('en'), 'en-US');
    expect(localeIdOf('ja'), 'ja-JP');
    expect(localeIdOf('ko'), 'ko-KR');
    expect(localeIdOf('es'), 'es-ES');
    expect(localeIdOf('fr'), 'fr-FR');
    expect(localeIdOf('de'), 'de-DE');
    expect(localeIdOf('th'), 'th');
  });

  group('AudioResolver 裝置端後備（FR-27）', () {
    late Directory tmp;
    late LocalAudioStore store;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('nonlyphony-device-');
      store = LocalAudioStore(tmp);
      addTearDown(() async {
        if (await tmp.exists()) await tmp.delete(recursive: true);
      });
    });

    test('AC-1：離線且裝置支援該語言 → 裝置端合成落入本機快取、回 file://', () async {
      final api = _FakeApi(audioUrlThrows: true); // 離線
      final tts = _FakeDeviceTts(); // 裝置已安裝 ja 語音
      final container = ProviderContainer(
        overrides: [
          apiProvider.overrideWithValue(api),
          tokenProvider.overrideWith((ref) async => 'tok'),
          localAudioProvider.overrideWithValue(store),
          deviceTtsProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      final resolved = await container.read(audioResolverProvider).resolve(
            'v-ja',
            speed: 1.0,
            text: 'こんにちは',
            lang: 'ja',
          );

      expect(resolved, store.uriFor('dev-v-ja'));
      // 不佔用伺服器音檔的位置：伺服器恢復後應改播伺服器音檔
      expect(store.uriFor('v-ja'), isNull);
      expect(resolved!.scheme, 'file');
      expect(tts.synthesizeCalls, [('ja', store.fileFor('dev-v-ja').path)]);
      expect(await File.fromUri(resolved).readAsBytes(), [1, 2, 3]);
      expect(api.audioCalls, ['v-ja']); // 先試伺服器、失敗才退裝置端

      // 再播一次：仍先試伺服器，失敗則重用已合成的檔案
      final again = await container.read(audioResolverProvider).resolve(
            'v-ja',
            speed: 1.0,
            text: 'こんにちは',
            lang: 'ja',
          );
      expect(again, resolved);
      expect(api.audioCalls, ['v-ja', 'v-ja']);
      expect(tts.synthesizeCalls, hasLength(1));
    });

    test('AC-2：裝置不支援該語言 → null（維持伺服器為主的行為）', () async {
      final container = ProviderContainer(
        overrides: [
          apiProvider.overrideWithValue(_FakeApi(audioUrlThrows: true)),
          tokenProvider.overrideWith((ref) async => 'tok'),
          localAudioProvider.overrideWithValue(store),
          deviceTtsProvider.overrideWithValue(_FakeDeviceTts(availableLangs: {})),
        ],
      );
      addTearDown(container.dispose);

      final resolved = await container.read(audioResolverProvider).resolve(
            'v-fr',
            speed: 1.0,
            text: 'bonjour',
            lang: 'fr',
          );
      expect(resolved, isNull);
    });

    test('線上 → 回伺服器位址、不觸發裝置端合成', () async {
      final tts = _FakeDeviceTts();
      final container = ProviderContainer(
        overrides: [
          apiProvider.overrideWithValue(_FakeApi()),
          tokenProvider.overrideWith((ref) async => 'tok'),
          localAudioProvider.overrideWithValue(store),
          deviceTtsProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      final resolved = await container.read(audioResolverProvider).resolve(
            'v-ko',
            speed: 1.0,
            text: '안녕',
            lang: 'ko',
          );
      expect(resolved.toString(), 'https://s3.test/audio-v-ko.mp3');
      expect(tts.synthesizeCalls, isEmpty);
    });
  });
}
