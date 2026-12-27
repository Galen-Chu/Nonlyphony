// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '不只譯';

  @override
  String get tabTranslate => '翻譯';

  @override
  String get tabReview => '複習';

  @override
  String get tabCards => '句卡';

  @override
  String get tabSettings => '設定';

  @override
  String get onboardingNativeTitle => '你的母語';

  @override
  String get onboardingNativeSubtitle => '解說與介面文字會使用這個語言。';

  @override
  String get nativeLangZhHant => '繁體中文';

  @override
  String get nativeLangEn => 'English';

  @override
  String get onboardingServerTitle => '連接伺服器';

  @override
  String get onboardingServerBody => 'Nonlyphony 需要連到自架伺服器才能翻譯。請輸入管理者提供的網址。';

  @override
  String get onboardingServerConnect => '驗證並繼續';

  @override
  String get onboardingServerFailed => '無法連線。請確認網址正確，且伺服器已啟動。';

  @override
  String get onboardingServerLater => '稍後設定';

  @override
  String get serverNotSet => '尚未設定';

  @override
  String get serverMissing => '尚未設定伺服器，無法翻譯。';

  @override
  String get serverSetUp => '設定';

  @override
  String get onboardingConsentTitle => '學習研究（選填）';

  @override
  String get onboardingConsentBody => '同意後，假名化的複習紀錄將用於改進多語學習設計。可隨時在設定中變更。';

  @override
  String get onboardingConsentAgree => '同意參與';

  @override
  String get onboardingConsentSkip => '略過';

  @override
  String get onboardingTargetsTitle => '選擇目標語言';

  @override
  String onboardingTargetsCount(Object count, Object max) {
    return '已選 $count／$max';
  }

  @override
  String onboardingTargetsCount_plural(Object count, Object max) {
    return '$count/$max selected';
  }

  @override
  String get onboardingTargetsTooFew => '至少選擇 2 種語言。';

  @override
  String get onboardingTargetsTooMany => '最多選擇 6 種語言。';

  @override
  String get onboardingStart => '開始學習';

  @override
  String get inputHint => '輸入任何語言的一句話';

  @override
  String charCount(Object count) {
    return '$count／200';
  }

  @override
  String get translateButton => '翻譯';

  @override
  String reviewDueToday(Object count) {
    return '今日待複習：$count 張';
  }

  @override
  String get reviewEmpty => '目前沒有到期卡片。翻譯並收藏一些句子吧！';

  @override
  String get cardsEmpty => '收藏的句卡會顯示在這裡。';

  @override
  String get settingsLearning => '學習';

  @override
  String get settingsNativeLang => '母語';

  @override
  String get settingsTargets => '目標語言';

  @override
  String get settingsShowIpa => '顯示 IPA 音標';

  @override
  String get settingsPrivacy => '隱私';

  @override
  String get settingsResearch => '參與學習研究';

  @override
  String get settingsReminder => '複習提醒';

  @override
  String get reminderHint => '有句卡到期時，每天提醒一次';

  @override
  String get reminderTime => '提醒時間';

  @override
  String get reminderDenied => '尚未允許通知。請到系統設定開啟 Nonlyphony 的通知。';

  @override
  String get reminderTitle => '該複習了';

  @override
  String get reminderBody => '有句卡到期，花幾分鐘複習一下吧。';

  @override
  String get reminderTestTitle => '學習測驗開放了';

  @override
  String get reminderTestBody => '請到複習頁完成這次測驗。';

  @override
  String get settingsDeleteLocalData => '刪除本機資料';

  @override
  String get settingsDeleteServerData => '刪除伺服器上的資料';

  @override
  String get deleteLocalSubtitle => '句卡、複習紀錄與離線音檔';

  @override
  String get deleteLocalConfirm =>
      '這支裝置上的所有句卡、複習紀錄與離線音檔都會刪除，無法復原。學習設定會保留，已上傳到伺服器的資料不受影響。';

  @override
  String get deleteLocalDone => '已刪除本機資料';

  @override
  String get deleteLocalFailed => '刪除未完成，請再試一次';

  @override
  String get deleteServerConfirm =>
      '目前伺服器上與你有關的資料（訪客身分、語言設定、發音分數、已上傳的複習紀錄、翻譯回報與投稿紀錄）會立即刪除，無法復原，並停止參與學習研究。\n\n已公開的社群句子會保留，但不再連結到你。這支裝置上的句卡不受影響。';

  @override
  String get deleteServerDone => '已刪除伺服器上的資料';

  @override
  String get deleteServerFailed => '無法刪除，請確認已連上伺服器後再試';

  @override
  String get deleteConfirmButton => '刪除';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsVersion => '版本';

  @override
  String get settingsLicenses => '開源授權';

  @override
  String get machineGeneratedNotice => '機器產生，可能有誤';

  @override
  String get languageBadgeSource => '原文';

  @override
  String get contrastButton => '對比';

  @override
  String get contrastTitle => '對比解說';

  @override
  String get harmonyPlay => '和聲播放';

  @override
  String get modeSequential => '依序';

  @override
  String get modeInterleaved => '交錯';

  @override
  String get stopButton => '停止';

  @override
  String get speedLabel => '語速';

  @override
  String get saveAll => '全部收藏';

  @override
  String get shadowTitle => '跟讀';

  @override
  String get listenStandard => '聽標準音';

  @override
  String get recordStart => '開始錄音';

  @override
  String get recordStop => '結束錄音';

  @override
  String recordCountdown(Object seconds) {
    return '$seconds 秒';
  }

  @override
  String get gradeGreat => '很棒';

  @override
  String get gradeGood => '不錯';

  @override
  String get gradeTryAgain => '再試一次';

  @override
  String get unsupportedScoring => '這個語言暫不支援評分，可以錄音後對照標準音練習';

  @override
  String get playMyRecording => '回放我的錄音';

  @override
  String get micDenied => '需要麥克風權限才能跟讀';

  @override
  String get micOpenSettings => '前往設定';

  @override
  String get skip => '略過';

  @override
  String get uploadFailed => '上傳失敗，請再試一次';

  @override
  String get tryAgainButton => '再錄一次';

  @override
  String get startReview => '開始複習';

  @override
  String get startDelayedTest => '開始延遲測驗';

  @override
  String reviewProgress(Object index, Object total) {
    return '第 $index／$total 題';
  }

  @override
  String get reviewDone => '今日複習完成！';

  @override
  String get qTypeSpeak => '看母語說目標語';

  @override
  String get qTypeListen => '聽音選句';

  @override
  String get qTypeCloze => '填空';

  @override
  String sayItPrompt(Object lang) {
    return '用 $lang 說出這句';
  }

  @override
  String get selfForgot => '忘記';

  @override
  String get selfFuzzy => '模糊';

  @override
  String get selfRemembered => '記得';

  @override
  String get chooseSentence => '選出你聽到的句子';

  @override
  String get correct => '答對了';

  @override
  String get wrong => '答錯了';

  @override
  String get clozePrompt => '填入空格中的詞';

  @override
  String get submitAnswer => '確定';

  @override
  String get nextQuestion => '下一題';

  @override
  String get backToCards => '完成';

  @override
  String onboardingTargetsRange(Object min, Object max) {
    return '參與研究中：目標語言須為 $min–$max 種。';
  }

  @override
  String get contrastUnavailable => '解說暫時無法產生';

  @override
  String get retry => '重試';

  @override
  String get cancel => '取消';

  @override
  String get sectionTypeWordOrder => '語序';

  @override
  String get sectionTypeKeyWords => '關鍵詞';

  @override
  String get sectionTypePoliteness => '正式程度';

  @override
  String get sectionTypeGrammar => '文法';

  @override
  String get sectionTypeCulture => '文化';

  @override
  String get reportButton => '回報';

  @override
  String get reportTitle => '回報翻譯問題';

  @override
  String get reportPickVariant => '哪個語言的翻譯有問題？';

  @override
  String get reportCategoryWrongMeaning => '意思錯誤';

  @override
  String get reportCategoryUnnatural => '不自然';

  @override
  String get reportCategoryWrongRomanization => '拼音錯誤';

  @override
  String get reportCategoryOffensive => '冒犯性內容';

  @override
  String get reportCategoryOther => '其他';

  @override
  String get reportNoteHint => '補充說明（選填）';

  @override
  String get reportSubmit => '送出回報';

  @override
  String get reportSent => '已回報，感謝你';

  @override
  String get reportFailed => '回報失敗，請稍後再試';

  @override
  String get darkModeSystem => '跟隨系統';

  @override
  String get darkModeLight => '淺色';

  @override
  String get darkModeDark => '深色';

  @override
  String get settingsAppearance => '外觀';

  @override
  String interferenceHint(Object langs, Object branch) {
    return '$langs 同屬$branch，學習初期容易互相干擾。';
  }

  @override
  String get cognitiveLoadHint => '超過 3 種語言的認知負荷較高，建議熟悉後再增加。';

  @override
  String get settingsTargetsEdit => '調整';

  @override
  String get settingsTargetsEditorTitle => '調整目標語言';

  @override
  String get saveButton => '儲存';

  @override
  String get registerLabel => '語氣';

  @override
  String get registerFormal => '正式';

  @override
  String get registerCasual => '口語';

  @override
  String get voiceHoldToTalk => '長按麥克風說話';

  @override
  String voiceRecording(Object seconds) {
    return '錄音中 $seconds 秒（放開結束，最長 15 秒）';
  }

  @override
  String get asrProcessing => '辨識中…';

  @override
  String get asrFailed => '語音辨識失敗，請再試一次';

  @override
  String get micPermissionNeeded => '需要麥克風權限才能語音輸入';

  @override
  String detectedInputLabel(Object lang) {
    return '偵測輸入語言：$lang';
  }

  @override
  String get cardsTabMine => '我的收藏';

  @override
  String get cardsTabPhrasebook => '官方句庫';

  @override
  String get phrasebookTopicAll => '全部';

  @override
  String get phrasebookTopicTravel => '旅遊';

  @override
  String get phrasebookTopicWork => '職場';

  @override
  String get phrasebookTopicDaily => '日常';

  @override
  String get phrasebookCollect => '一鍵收藏';

  @override
  String get phrasebookNoVariants => '尚未有校對譯文，收藏時將自動翻譯。';

  @override
  String get phrasebookEmpty => '這個主題目前沒有句子。';

  @override
  String get communityContribute => '貢獻句子';

  @override
  String get communityContributeTitle => '貢獻到社群句庫';

  @override
  String get communityContributeHint =>
      '用您的母語寫一句想學的話。審核通過後會出現在所有人的句庫，並自動翻譯成各目標語言。';

  @override
  String get communityTopicLabel => '主題（選填）';

  @override
  String get communityTopicNone => '不指定';

  @override
  String get communityCc0 => '我同意這句貢獻以 CC0 1.0 釋出到公眾領域（不保留著作權，任何人都能自由使用與修改）。';

  @override
  String get communitySubmit => '送出';

  @override
  String get communitySubmitted => '已送出，審核通過後上架。';

  @override
  String get communityDuplicate => '這句已在句庫中，或已有人貢獻過。';

  @override
  String get communityRateLimited => '今日的貢獻次數已達上限。';

  @override
  String get communityFailed => '送出失敗，請稍後再試。';

  @override
  String get communityBadge => '社群貢獻';

  @override
  String get phrasebookLoading => '載入中…';

  @override
  String get phrasebookLoadFailed => '句庫載入失敗';

  @override
  String get collectFailed => '收藏失敗，請再試一次';

  @override
  String get reviewedBadge => '已校對';

  @override
  String get settingsServer => '伺服器';

  @override
  String get serverSwitch => '切換伺服器';

  @override
  String get serverCurrent => '目前';

  @override
  String get serverUrlHint => '自架伺服器網址（例：https://example.com/v1）';

  @override
  String get serverValidate => '驗證並切換';

  @override
  String get serverValidateFailed => '無法連線或驗證失敗，已保留原本伺服器。';

  @override
  String serverSwitched(Object name) {
    return '已切換到 $name';
  }

  @override
  String get serverUnsupported => '此伺服器不支援';

  @override
  String get alignmentTitle => '詞對齊（點詞比對）';

  @override
  String get tutorButton => '問家教';

  @override
  String get tutorTitle => 'AI 家教';

  @override
  String get tutorHint => '問關於這句的語言問題';

  @override
  String get tutorSend => '送出';

  @override
  String get tutorFailed => '回答暫時無法產生，請再試一次';

  @override
  String get settingsStats => '學習統計';

  @override
  String get statsLearned => '已學句數';

  @override
  String get statsRecall30d => '近 30 天回想正確率';

  @override
  String get statsPronunciationDist => '發音等級分布';

  @override
  String get statsConfusionErrors => '混淆錯誤次數';

  @override
  String get statsLocalOnly => '統計僅以本機資料計算。';

  @override
  String get statsNoData => '還沒有學習紀錄，翻譯並收藏句子開始吧！';

  @override
  String influenceHint(Object lang) {
    return '可能受 $lang 影響';
  }

  @override
  String get wrongPhonemeLabel => '唸錯的音素';

  @override
  String get pitchCurveTitle => '音高曲線對照';

  @override
  String get pitchLegendUser => '我的音高';

  @override
  String get pitchLegendStandard => '標準音';
}
