import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for PhrasesApi
void main() {
  final instance = NonlyphonyApi().getPhrasesApi();

  group(PhrasesApi, () {
    // 官方主題句庫（FR-20）
    //
    //Future<BuiltList<PhrasebookGet200ResponseInner>> phrasebookGet(String langs, { String topic }) async
    test('test phrasebookGet', () async {
      // TODO
    });

    // 命中的混淆點規則（FR-11）
    //
    //Future<BuiltList<ConfusionHit>> phrasesPhraseIdConfusionsGet(String phraseId, String langs) async
    test('test phrasesPhraseIdConfusionsGet', () async {
      // TODO
    });

    // 對比解說（FR-09、FR-10）
    //
    //Future<ContrastNote> phrasesPhraseIdContrastGet(String phraseId, String langs) async
    test('test phrasesPhraseIdContrastGet', () async {
      // TODO
    });

    // 一句多語翻譯（FR-04、FR-06、FR-07），以 SSE 串流回傳
    //
    //Future<String> phrasesTranslatePost(PhrasesTranslatePostRequest phrasesTranslatePostRequest) async
    test('test phrasesTranslatePost', () async {
      // TODO
    });

    // 回報翻譯錯誤（FR-08）
    //
    //Future variantsVariantIdReportsPost(String variantId, VariantsVariantIdReportsPostRequest variantsVariantIdReportsPostRequest) async
    test('test variantsVariantIdReportsPost', () async {
      // TODO
    });

  });
}
