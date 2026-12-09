import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for ServerApi
void main() {
  final instance = NonlyphonyApi().getServerApi();

  group(ServerApi, () {
    // 語言清單與語系資訊（FR-03）
    //
    //Future<BuiltList<Language>> languagesGet() async
    test('test languagesGet', () async {
      // TODO
    });

    // 伺服器資訊（FR-26 切換伺服器時驗證）
    //
    //Future<ServerInfoGet200Response> serverInfoGet() async
    test('test serverInfoGet', () async {
      // TODO
    });

  });
}
