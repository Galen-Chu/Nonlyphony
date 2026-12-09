import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for AdminApi
void main() {
  final instance = NonlyphonyApi().getAdminApi();

  group(AdminApi, () {
    // 混淆點規則清單（FR-23）
    //
    //Future<BuiltList<ConfusionRule>> adminConfusionRulesGet() async
    test('test adminConfusionRulesGet', () async {
      // TODO
    });

    // 新增規則
    //
    //Future adminConfusionRulesPost(ConfusionRule confusionRule) async
    test('test adminConfusionRulesPost', () async {
      // TODO
    });

    // 編輯或停用規則
    //
    //Future adminConfusionRulesRuleIdPatch(String ruleId, ConfusionRule confusionRule) async
    test('test adminConfusionRulesRuleIdPatch', () async {
      // TODO
    });

    // 匯出 A/B 指標資料（CSV，僅假名化 ID）
    //
    //Future<String> adminExperimentsExpIdExportGet(String expId) async
    test('test adminExperimentsExpIdExportGet', () async {
      // TODO
    });

    // 各模型服務健康狀態與延遲
    //
    //Future<BuiltList<AdminHealthGet200ResponseInner>> adminHealthGet() async
    test('test adminHealthGet', () async {
      // TODO
    });

    // 新增官方句庫句子與人工校對翻譯
    //
    //Future adminPhrasebookPost(AdminPhrasebookPostRequest adminPhrasebookPostRequest) async
    test('test adminPhrasebookPost', () async {
      // TODO
    });

    // 翻譯回報清單
    //
    //Future adminReportsGet({ String status }) async
    test('test adminReportsGet', () async {
      // TODO
    });

    // 處理回報；修正時寫入新 variant（provider = human）
    //
    //Future adminReportsReportIdPatch(String reportId, AdminReportsReportIdPatchRequest adminReportsReportIdPatchRequest) async
    test('test adminReportsReportIdPatch', () async {
      // TODO
    });

    // 用量上限與模型實作設定
    //
    //Future<AdminSettings> adminSettingsGet() async
    test('test adminSettingsGet', () async {
      // TODO
    });

    // 更新用量上限、啟用或停用模型實作
    //
    //Future adminSettingsPut(AdminSettings adminSettings) async
    test('test adminSettingsPut', () async {
      // TODO
    });

  });
}
