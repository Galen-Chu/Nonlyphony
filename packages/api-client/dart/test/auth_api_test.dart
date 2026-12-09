import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for AuthApi
void main() {
  final instance = NonlyphonyApi().getAuthApi();

  group(AuthApi, () {
    // 以裝置匿名 ID 取得訪客 Token
    //
    //Future<TokenResponse> authAnonymousPost(AuthAnonymousPostRequest authAnonymousPostRequest) async
    test('test authAnonymousPost', () async {
      // TODO
    });

    // 登入（FR-01，選用）。訪客 Token 一併送出時，伺服器合併訪客資料
    //
    //Future<TokenResponse> authLoginPost(AuthLoginPostRequest authLoginPostRequest) async
    test('test authLoginPost', () async {
      // TODO
    });

    // 刪除帳號（30 天內完全刪除伺服器端個人資料）
    //
    //Future meDelete() async
    test('test meDelete', () async {
      // TODO
    });

  });
}
