import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for LearningApi
void main() {
  final instance = NonlyphonyApi().getLearningApi();

  group(LearningApi, () {
    // 同步句卡與複習紀錄（FR-01 登入者；FR-24 A/B 參與者上傳假名化紀錄）
    //
    // 以 `card_id` 為鍵、`updated_at` 較新者為準；review_log 只增不改。
    //
    //Future<SyncPost200Response> syncPost(SyncPostRequest syncPostRequest) async
    test('test syncPost', () async {
      // TODO
    });

  });
}
