import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for CommunityApi
void main() {
  final instance = NonlyphonyApi().getCommunityApi();

  group(CommunityApi, () {
    // 貢獻句子到社群句庫（T3.04；CC0——貢獻即以 CC0 1.0 釋出，ADR-014）
    //
    // 句子以貢獻者母語提交（伺服器以 native_lang 為 source_lang）， 進入待審佇列由 content_admin 審核；同一句（normalize 後）只收一次， 每日每使用者上限 20 筆。
    //
    //Future<CommunityContributionsPost201Response> communityContributionsPost(CommunityContributionsPostRequest communityContributionsPostRequest) async
    test('test communityContributionsPost', () async {
      // TODO
    });

  });
}
