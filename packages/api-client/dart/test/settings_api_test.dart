import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for SettingsApi
void main() {
  final instance = NonlyphonyApi().getSettingsApi();

  group(SettingsApi, () {
    // 研究參與與錄音保存同意（FR-24、NFR-09）
    //
    //Future meConsentPut(MeConsentPutRequest meConsentPutRequest) async
    test('test meConsentPut', () async {
      // TODO
    });

    // 讀取母語與目標語言
    //
    //Future<LanguageSettings> meLanguagesGet() async
    test('test meLanguagesGet', () async {
      // TODO
    });

    // 更新母語與目標語言（FR-02）
    //
    //Future<LanguageSettings> meLanguagesPut(LanguageSettings languageSettings) async
    test('test meLanguagesPut', () async {
      // TODO
    });

  });
}
