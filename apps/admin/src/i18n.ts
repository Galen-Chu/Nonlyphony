// 極簡雙語字典（zh-Hant 為基底；管理後台僅少量文字）
export type Lang = "zh-Hant" | "en";

type Dict = Record<string, [string, string]>;

const DICT: Dict = {
  appTitle: ["Nonlyphony 管理後台", "Nonlyphony Admin"],
  login: ["登入", "Sign in"],
  adminCode: ["管理碼", "Admin code"],
  loginFailed: ["登入失敗：管理碼不正確", "Sign-in failed: invalid admin code"],
  lockedOut: ["錯誤次數過多，請稍後再試", "Too many attempts, try again later"],
  logout: ["登出", "Sign out"],
  tabPhrasebook: ["句庫", "Phrasebook"],
  tabRules: ["混淆規則", "Confusion rules"],
  tabReports: ["回報審核", "Reports"],
  tabSystem: ["用量與模型", "Usage & models"],
  loading: ["載入中…", "Loading…"],
  loadFailed: ["載入失敗", "Failed to load"],
  retry: ["重試", "Retry"],
  active: ["啟用中", "Active"],
  inactive: ["已停用", "Disabled"],
  disable: ["停用", "Disable"],
  enable: ["啟用", "Enable"],
  topic: ["主題", "Topic"],
  allTopics: ["全部", "All"],
  sourceText: ["句子", "Sentence"],
  sourceLang: ["語言", "Language"],
  variants: ["譯文", "Translations"],
  addSentence: ["新增句子", "Add sentence"],
  editTranslations: ["編輯譯文", "Edit translations"],
  save: ["儲存", "Save"],
  cancel: ["取消", "Cancel"],
  lang: ["目標語言", "Target lang"],
  text: ["文字", "Text"],
  romanization: ["拼音", "Romanization"],
  humanReviewed: ["已校對", "Reviewed"],
  ruleId: ["規則 ID", "Rule ID"],
  ruleType: ["類型", "Type"],
  langs: ["語言", "Languages"],
  enabled: ["啟用", "Enabled"],
  addRule: ["新增規則", "Add rule"],
  explanation: ["說明", "Explanation"],
  status: ["狀態", "Status"],
  category: ["分類", "Category"],
  note: ["備註", "Note"],
  reportedVariant: ["被回報譯文", "Reported translation"],
  correctedText: ["修正文字", "Corrected text"],
  fix: ["修正並關閉", "Fix & close"],
  reject: ["駁回", "Reject"],
  open: ["待處理", "Open"],
  fixed: ["已修正", "Fixed"],
  rejected: ["已駁回", "Rejected"],
  dailyLimits: ["每日用量上限（留空＝不設限）", "Daily limits (blank = unlimited)"],
  translations: ["翻譯", "Translations"],
  pronunciationChecks: ["發音評分", "Pronunciation checks"],
  tutorQuestions: ["家教提問", "Tutor questions"],
  implementations: ["模型實作（勾選＝啟用）", "Model implementations (checked = enabled)"],
  health: ["服務健康狀態", "Service health"],
  capability: ["能力", "Capability"],
  implementation: ["實作", "Implementation"],
  healthy: ["健康", "Healthy"],
  p95: ["P95 (ms)", "P95 (ms)"],
  saved: ["已儲存", "Saved"],
};

export function makeT(lang: Lang): (key: string) => string {
  return (key: string): string => {
    const row = DICT[key];
    if (!row) return key;
    return lang === "en" ? row[1] : row[0];
  };
}
