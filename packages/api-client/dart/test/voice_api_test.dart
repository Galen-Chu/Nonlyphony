import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for VoiceApi
void main() {
  final instance = NonlyphonyApi().getVoiceApi();

  group(VoiceApi, () {
    // 語音輸入轉文字（FR-05）
    //
    //Future<AsrPost200Response> asrPost(MultipartFile audio) async
    test('test asrPost', () async {
      // TODO
    });

    // 取得 TTS 音檔（FR-12）。回傳 302 轉址到物件儲存的簽名網址
    //
    //Future variantsVariantIdAudioGet(String variantId, { num speed }) async
    test('test variantsVariantIdAudioGet', () async {
      // TODO
    });

    // 跟讀評分（FR-14、FR-15）
    //
    //Future<PronunciationResult> variantsVariantIdPronunciationPost(String variantId, MultipartFile audio, { bool keepAudio }) async
    test('test variantsVariantIdPronunciationPost', () async {
      // TODO
    });

  });
}
