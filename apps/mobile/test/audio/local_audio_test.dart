/// T2.15：離線複習音檔（NFR-13、FR-17.AC-3）——本機快取、收藏觸發下載、
/// 播放位址解析（1.0x 本機優先）。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/audio/local_audio.dart';
import 'package:nonlyphony/db/app_db.dart';
import 'package:nonlyphony/state/collection.dart';
import 'package:nonlyphony/state/session.dart';
import 'package:nonlyphony/ui/language_card.dart';

class _FakeApi implements NonlyphonyApi {
  _FakeApi({this.audioUrlThrows = false});

  final bool audioUrlThrows;
  final audioCalls = <(String, double)>[];
  final downloads = <Uri>[];

  @override
  Future<Uri> audioUrl(String variantId,
      {required double speed, required String token}) async {
    audioCalls.add((variantId, speed));
    if (audioUrlThrows) throw ApiException(503, 'offline');
    return Uri.parse('https://s3.test/audio-$variantId.mp3');
  }

  @override
  Future<Uint8List> downloadAudio(Uri url) async {
    downloads.add(url);
    return Uint8List.fromList([1, 2, 3, 4]);
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

VariantView _view(String lang, String id) => VariantView(
      lang: lang,
      variantId: id,
      text: 'text-$lang',
      romanization: 'ro-$lang',
      status: VariantStatus.done,
    );

/// 輪詢直到 fire-and-forget 下載鏈完成（Windows 上 flush 寫入較慢）
Future<T> _untilNotNull<T>(T? Function() probe) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (probe() == null) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待背景下載逾時（5 秒）');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  return probe() as T;
}

void main() {
  late Directory tmp;
  late LocalAudioStore store;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('nonlyphony-audio-');
    store = LocalAudioStore(tmp);
    addTearDown(() async {
      if (await tmp.exists()) await tmp.delete(recursive: true);
    });
  });

  group('LocalAudioStore', () {
    test('save 後 uriFor 回傳 file:// 位址、內容相符', () async {
      expect(store.uriFor('v-1'), isNull); // 尚無快取
      await store.save('v-1', Uint8List.fromList([9, 9]));
      final uri = store.uriFor('v-1');
      expect(uri, isNotNull);
      expect(uri!.scheme, 'file');
      expect(uri.toFilePath(), store.fileFor('v-1').path); // 平台路徑比對
      expect(await File.fromUri(uri).readAsBytes(), [9, 9]);
    });

    test('不同 variantId 各自獨立檔案', () async {
      await store.save('v-a', Uint8List.fromList([1]));
      await store.save('v-b', Uint8List.fromList([2]));
      expect(store.uriFor('v-c'), isNull);
      expect(store.fileFor('v-a').path, isNot(store.fileFor('v-b').path));
    });

    test('clear 清除全部快取', () async {
      await store.save('v-a', Uint8List.fromList([1]));
      await store.clear();
      expect(store.uriFor('v-a'), isNull);
      expect(store.fileFor('v-a').existsSync(), isFalse);
    });

    test('disabled 實例：不讀不寫、isEnabled 為 false', () async {
      final disabled = LocalAudioStore.disabled();
      expect(disabled.isEnabled, isFalse);
      expect(disabled.uriFor('v-1'), isNull);
      await disabled.save('v-1', Uint8List.fromList([1]));
      expect(disabled.uriFor('v-1'), isNull);
    });
  });

  group('CardCollection onSaved（FR-17.AC-3）', () {
    late AppDb db;

    setUp(() {
      db = AppDb(NativeDatabase.memory());
      addTearDown(db.close);
    });

    test('新收藏與重新收藏會觸發 hook；取消收藏不觸發', () async {
      final calls = <String>[];
      final collection = CardCollection(db, onSaved: (id) async => calls.add(id));

      await collection.toggle(_view('ja', 'v-ja'), '原文');
      await collection.toggle(_view('ja', 'v-ja'), '原文'); // 取消
      await collection.toggle(_view('ja', 'v-ja'), '原文'); // 重新收藏
      await pumpEventQueue();
      expect(calls, ['v-ja', 'v-ja']);
    });

    test('hook 拋出 Error 也不影響收藏寫入', () async {
      final collection = CardCollection(db, onSaved: (id) async {
        throw StateError('boom');
      });
      await collection.toggle(_view('ja', 'v-ja'), '原文');
      await pumpEventQueue();
      final rows = await db.select(db.cards).get();
      expect(rows.single.deleted, isFalse); // 收藏仍成功
    });

    test('provider 接線：收藏後下載 1.0x 音檔落地、重複收藏不重下載', () async {
      final api = _FakeApi();
      final container = ProviderContainer(
        overrides: [
          appDbProvider.overrideWithValue(db),
          apiProvider.overrideWithValue(api),
          tokenProvider.overrideWith((ref) async => 'tok'),
          localAudioProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await container.read(cardCollectionProvider).toggle(
            _view('ja', 'v-ja'),
            '原文',
          );
      // fire-and-forget 下載鏈含真實檔案寫入（flush）：輪詢直到落地
      final uri = await _untilNotNull(() => store.uriFor('v-ja'));

      expect(api.audioCalls, [('v-ja', 1.0)]); // FR-17.AC-3：固定 1.0x
      expect(api.downloads, hasLength(1));
      expect(await File.fromUri(uri).readAsBytes(), [1, 2, 3, 4]);

      // 取消後再收藏：已有快取 → 不再打 API
      await container.read(cardCollectionProvider).toggle(
            _view('ja', 'v-ja'),
            '原文',
          );
      await container.read(cardCollectionProvider).toggle(
            _view('ja', 'v-ja'),
            '原文',
          );
      await pumpEventQueue();
      expect(api.downloads, hasLength(1));
    });
  });

  group('AudioResolver（NFR-13）', () {
    late _FakeApi api;
    late ProviderContainer container;

    setUp(() {
      api = _FakeApi();
      container = ProviderContainer(
        overrides: [
          apiProvider.overrideWithValue(api),
          tokenProvider.overrideWith((ref) async => 'tok'),
          localAudioProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);
    });

    test('1.0x 且有本機檔 → file://，不連線', () async {
      await store.save('v-local', Uint8List.fromList([7]));
      final resolved =
          await container.read(audioResolverProvider).resolve('v-local', speed: 1.0);
      expect(resolved, store.uriFor('v-local'));
      expect(api.audioCalls, isEmpty); // 離線：完全不觸碰伺服器
    });

    test('1.0x 但無本機檔 → 向伺服器取得', () async {
      final resolved =
          await container.read(audioResolverProvider).resolve('v-net', speed: 1.0);
      expect(resolved.toString(), 'https://s3.test/audio-v-net.mp3');
      expect(api.audioCalls, [('v-net', 1.0)]);
    });

    test('非 1.0x 語速一律走伺服器（本機只有 1.0x 快取）', () async {
      await store.save('v-fast', Uint8List.fromList([7]));
      final resolved =
          await container.read(audioResolverProvider).resolve('v-fast', speed: 1.5);
      expect(resolved.toString(), 'https://s3.test/audio-v-fast.mp3');
      expect(api.audioCalls, [('v-fast', 1.5)]);
    });

    test('離線（API 失敗）且無本機檔 → null', () async {
      final offline = ProviderContainer(
        overrides: [
          apiProvider.overrideWithValue(_FakeApi(audioUrlThrows: true)),
          tokenProvider.overrideWith((ref) async => 'tok'),
          localAudioProvider.overrideWithValue(store),
        ],
      );
      addTearDown(offline.dispose);
      final resolved =
          await offline.read(audioResolverProvider).resolve('v-none', speed: 1.0);
      expect(resolved, isNull);
    });
  });
}
