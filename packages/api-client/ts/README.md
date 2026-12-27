## @nonlyphony/api-client@1.0.0

This generator creates TypeScript/JavaScript client that utilizes [axios](https://github.com/axios/axios). The generated Node module can be used in the following environments:

Environment
* Node.js
* Webpack
* Browserify

Language level
* ES5 - you must have a Promises/A+ library installed
* ES6

Module system
* CommonJS
* ES6 module system

It can be used in both TypeScript and JavaScript. In TypeScript, the definition will be automatically resolved via `package.json`. ([Reference](https://www.typescriptlang.org/docs/handbook/declaration-files/consumption.html))

### Building

To build and compile the typescript sources to javascript use:
```
npm install
npm run build
```

### Publishing

First build the package then run `npm publish`

### Consuming

navigate to the folder of your consuming project and run one of the following commands.

_published:_

```
npm install @nonlyphony/api-client@1.0.0 --save
```

_unPublished (not recommended):_

```
npm install PATH_TO_GENERATED_PACKAGE --save
```

### Documentation for API Endpoints

All URIs are relative to *https://api.nonlyphony.example/v1*

Class | Method | HTTP request | Description
------------ | ------------- | ------------- | -------------
*AdminApi* | [**adminAuthTokenPost**](docs/AdminApi.md#adminauthtokenpost) | **POST** /admin/auth/token | 管理員以管理碼取得 Token（自架部署用；FR-23）
*AdminApi* | [**adminCommunityContributionsContributionIdPatch**](docs/AdminApi.md#admincommunitycontributionscontributionidpatch) | **PATCH** /admin/community/contributions/{contribution_id} | 審核社群貢獻（approve＝上架為 origin&#x3D;community 句並機器翻譯六語；reject＝駁回）
*AdminApi* | [**adminCommunityContributionsGet**](docs/AdminApi.md#admincommunitycontributionsget) | **GET** /admin/community/contributions | 社群句庫貢獻清單（T3.04、ADR-014；content_admin）
*AdminApi* | [**adminConfusionRulesGet**](docs/AdminApi.md#adminconfusionrulesget) | **GET** /admin/confusion-rules | 混淆點規則清單（FR-23）
*AdminApi* | [**adminConfusionRulesPost**](docs/AdminApi.md#adminconfusionrulespost) | **POST** /admin/confusion-rules | 新增規則
*AdminApi* | [**adminConfusionRulesRuleIdPatch**](docs/AdminApi.md#adminconfusionrulesruleidpatch) | **PATCH** /admin/confusion-rules/{rule_id} | 編輯或停用規則
*AdminApi* | [**adminExperimentsExpIdExportGet**](docs/AdminApi.md#adminexperimentsexpidexportget) | **GET** /admin/experiments/{exp_id}/export | 匯出 A/B 指標資料（CSV，僅假名化 ID）
*AdminApi* | [**adminHealthGet**](docs/AdminApi.md#adminhealthget) | **GET** /admin/health | 各模型服務健康狀態與延遲
*AdminApi* | [**adminPhrasebookGet**](docs/AdminApi.md#adminphrasebookget) | **GET** /admin/phrasebook | 官方句庫清單（含停用；FR-23.AC-1）
*AdminApi* | [**adminPhrasebookPhraseIdPatch**](docs/AdminApi.md#adminphrasebookphraseidpatch) | **PATCH** /admin/phrasebook/{phrase_id} | 編輯或停用官方句庫句子（FR-23.AC-1）
*AdminApi* | [**adminPhrasebookPost**](docs/AdminApi.md#adminphrasebookpost) | **POST** /admin/phrasebook | 新增官方句庫句子與人工校對翻譯
*AdminApi* | [**adminReportsGet**](docs/AdminApi.md#adminreportsget) | **GET** /admin/reports | 翻譯回報清單
*AdminApi* | [**adminReportsReportIdPatch**](docs/AdminApi.md#adminreportsreportidpatch) | **PATCH** /admin/reports/{report_id} | 處理回報；修正時寫入新 variant（provider &#x3D; human）
*AdminApi* | [**adminSettingsGet**](docs/AdminApi.md#adminsettingsget) | **GET** /admin/settings | 用量上限與模型實作設定
*AdminApi* | [**adminSettingsPut**](docs/AdminApi.md#adminsettingsput) | **PUT** /admin/settings | 更新用量上限、啟用或停用模型實作
*AuthApi* | [**authAnonymousPost**](docs/AuthApi.md#authanonymouspost) | **POST** /auth/anonymous | 以裝置匿名 ID 取得訪客 Token
*AuthApi* | [**authLoginPost**](docs/AuthApi.md#authloginpost) | **POST** /auth/login | 登入（FR-01，選用）。訪客 Token 一併送出時，伺服器合併訪客資料
*AuthApi* | [**meDelete**](docs/AuthApi.md#medelete) | **DELETE** /me | 刪除伺服器端個人資料（FR-01.AC-4，訪客也適用；立即刪除，ADR-020）
*CommunityApi* | [**communityContributionsPost**](docs/CommunityApi.md#communitycontributionspost) | **POST** /community/contributions | 貢獻句子到社群句庫（T3.04；CC0——貢獻即以 CC0 1.0 釋出，ADR-014）
*ExperimentsApi* | [**experimentsAssignmentGet**](docs/ExperimentsApi.md#experimentsassignmentget) | **GET** /experiments/assignment | 取得 A/B 分組（FR-24）。未同意研究參與回傳 204
*LearningApi* | [**syncPost**](docs/LearningApi.md#syncpost) | **POST** /sync | 同步句卡與複習紀錄（FR-01 登入者；FR-24 A/B 參與者上傳假名化紀錄）
*PhrasesApi* | [**phrasebookGet**](docs/PhrasesApi.md#phrasebookget) | **GET** /phrasebook | 官方主題句庫（FR-20）
*PhrasesApi* | [**phrasesPhraseIdConfusionsGet**](docs/PhrasesApi.md#phrasesphraseidconfusionsget) | **GET** /phrases/{phrase_id}/confusions | 命中的混淆點規則（FR-11）
*PhrasesApi* | [**phrasesPhraseIdContrastGet**](docs/PhrasesApi.md#phrasesphraseidcontrastget) | **GET** /phrases/{phrase_id}/contrast | 對比解說（FR-09、FR-10）
*PhrasesApi* | [**phrasesTranslatePost**](docs/PhrasesApi.md#phrasestranslatepost) | **POST** /phrases/translate | 一句多語翻譯（FR-04、FR-06、FR-07），以 SSE 串流回傳
*PhrasesApi* | [**variantsVariantIdReportsPost**](docs/PhrasesApi.md#variantsvariantidreportspost) | **POST** /variants/{variant_id}/reports | 回報翻譯錯誤（FR-08）
*ServerApi* | [**languagesGet**](docs/ServerApi.md#languagesget) | **GET** /languages | 語言清單與語系資訊（FR-03）
*ServerApi* | [**serverInfoGet**](docs/ServerApi.md#serverinfoget) | **GET** /server/info | 伺服器資訊（FR-26 切換伺服器時驗證）
*SettingsApi* | [**meConsentPut**](docs/SettingsApi.md#meconsentput) | **PUT** /me/consent | 研究參與同意（FR-24；錄音一律評分後刪除——NFR-09 不提供保存選項）
*SettingsApi* | [**meLanguagesGet**](docs/SettingsApi.md#melanguagesget) | **GET** /me/languages | 讀取母語與目標語言
*SettingsApi* | [**meLanguagesPut**](docs/SettingsApi.md#melanguagesput) | **PUT** /me/languages | 更新母語與目標語言（FR-02）
*TutorApi* | [**tutorAskPost**](docs/TutorApi.md#tutoraskpost) | **POST** /tutor/ask | AI 家教追問（FR-21），以 SSE 串流回答
*VoiceApi* | [**asrPost**](docs/VoiceApi.md#asrpost) | **POST** /asr | 語音輸入轉文字（FR-05）
*VoiceApi* | [**variantsVariantIdAudioGet**](docs/VoiceApi.md#variantsvariantidaudioget) | **GET** /variants/{variant_id}/audio | 取得 TTS 音檔（FR-12）。回傳 302 轉址到限時簽名的串流網址（Location 為相對路徑）
*VoiceApi* | [**variantsVariantIdAudioStreamGet**](docs/VoiceApi.md#variantsvariantidaudiostreamget) | **GET** /variants/{variant_id}/audio/stream | 以簽名網址取得 TTS 音檔內容（FR-12）。網址由上一個端點產生，一小時內有效
*VoiceApi* | [**variantsVariantIdPronunciationPost**](docs/VoiceApi.md#variantsvariantidpronunciationpost) | **POST** /variants/{variant_id}/pronunciation | 跟讀評分（FR-14、FR-15）


### Documentation For Models

 - [AdminAuthTokenPostRequest](docs/AdminAuthTokenPostRequest.md)
 - [AdminCommunityContributionsContributionIdPatch200Response](docs/AdminCommunityContributionsContributionIdPatch200Response.md)
 - [AdminCommunityContributionsContributionIdPatchRequest](docs/AdminCommunityContributionsContributionIdPatchRequest.md)
 - [AdminHealthGet200ResponseInner](docs/AdminHealthGet200ResponseInner.md)
 - [AdminPhrasebookEntry](docs/AdminPhrasebookEntry.md)
 - [AdminPhrasebookEntryVariantsInner](docs/AdminPhrasebookEntryVariantsInner.md)
 - [AdminPhrasebookPhraseIdPatchRequest](docs/AdminPhrasebookPhraseIdPatchRequest.md)
 - [AdminPhrasebookPhraseIdPatchRequestVariantsInner](docs/AdminPhrasebookPhraseIdPatchRequestVariantsInner.md)
 - [AdminPhrasebookPostRequest](docs/AdminPhrasebookPostRequest.md)
 - [AdminPhrasebookPostRequestVariantsInner](docs/AdminPhrasebookPostRequestVariantsInner.md)
 - [AdminReport](docs/AdminReport.md)
 - [AdminReportVariant](docs/AdminReportVariant.md)
 - [AdminReportsReportIdPatchRequest](docs/AdminReportsReportIdPatchRequest.md)
 - [AdminSettings](docs/AdminSettings.md)
 - [AdminSettingsDailyLimits](docs/AdminSettingsDailyLimits.md)
 - [AsrPost200Response](docs/AsrPost200Response.md)
 - [AuthAnonymousPostRequest](docs/AuthAnonymousPostRequest.md)
 - [AuthLoginPostRequest](docs/AuthLoginPostRequest.md)
 - [Card](docs/Card.md)
 - [CommunityContribution](docs/CommunityContribution.md)
 - [CommunityContributionsPost201Response](docs/CommunityContributionsPost201Response.md)
 - [CommunityContributionsPostRequest](docs/CommunityContributionsPostRequest.md)
 - [ConfusionHit](docs/ConfusionHit.md)
 - [ConfusionRule](docs/ConfusionRule.md)
 - [ConfusionRuleExplanation](docs/ConfusionRuleExplanation.md)
 - [ContrastNote](docs/ContrastNote.md)
 - [ContrastNoteAlignmentInner](docs/ContrastNoteAlignmentInner.md)
 - [ContrastNoteAlignmentInnerSpansInner](docs/ContrastNoteAlignmentInnerSpansInner.md)
 - [ContrastNoteSectionsInner](docs/ContrastNoteSectionsInner.md)
 - [ContrastNoteSectionsInnerExamplesInner](docs/ContrastNoteSectionsInnerExamplesInner.md)
 - [ExperimentsAssignmentGet200Response](docs/ExperimentsAssignmentGet200Response.md)
 - [LangCode](docs/LangCode.md)
 - [Language](docs/Language.md)
 - [LanguageSettings](docs/LanguageSettings.md)
 - [MeConsentPutRequest](docs/MeConsentPutRequest.md)
 - [ModelError](docs/ModelError.md)
 - [NativeLang](docs/NativeLang.md)
 - [PhraseVariant](docs/PhraseVariant.md)
 - [PhrasebookGet200ResponseInner](docs/PhrasebookGet200ResponseInner.md)
 - [PhrasesTranslatePostRequest](docs/PhrasesTranslatePostRequest.md)
 - [PronunciationResult](docs/PronunciationResult.md)
 - [PronunciationResultInfluenceHint](docs/PronunciationResultInfluenceHint.md)
 - [PronunciationResultPitch](docs/PronunciationResultPitch.md)
 - [PronunciationResultWordsInner](docs/PronunciationResultWordsInner.md)
 - [PronunciationResultWordsInnerPhonemesInner](docs/PronunciationResultWordsInnerPhonemesInner.md)
 - [ReviewLog](docs/ReviewLog.md)
 - [ServerInfoGet200Response](docs/ServerInfoGet200Response.md)
 - [ServerInfoGet200ResponseDailyLimits](docs/ServerInfoGet200ResponseDailyLimits.md)
 - [ServerInfoGet200ResponseFeatures](docs/ServerInfoGet200ResponseFeatures.md)
 - [SyncPost200Response](docs/SyncPost200Response.md)
 - [SyncPostRequest](docs/SyncPostRequest.md)
 - [TokenResponse](docs/TokenResponse.md)
 - [TutorAskPostRequest](docs/TutorAskPostRequest.md)
 - [TutorAskPostRequestHistoryInner](docs/TutorAskPostRequestHistoryInner.md)
 - [VariantsVariantIdReportsPostRequest](docs/VariantsVariantIdReportsPostRequest.md)


<a id="documentation-for-authorization"></a>
## Documentation For Authorization


Authentication schemes defined for the API:
<a id="bearerAuth"></a>
### bearerAuth

- **Type**: Bearer authentication (JWT)

