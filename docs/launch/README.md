# T2.16 上架規劃（App Store／Google Play）

> 狀態：規劃文件（2026-12-15）。上架前需完成 `docs/manual-acceptance.md` §1 的實機人工驗收。
> 費用結論：**App Store 需要 Apple Developer Program（US$99／年，無免費上架管道）；
> Google Play 需要 US$25（終身一次）。** 免費替代：Android 直接散布 APK（如 GitHub Releases）。

## 步驟（建議順序）

1. **實機人工驗收**——`docs/manual-acceptance.md` §1 全清單跑完（含 T3.03 裝置端語音包、
   T3.04 社群貢獻流程）。被商店退件重審比事前驗收更花時間。
2. **商標查名**（半天）——經濟部智慧財產局商標檢索＋App Store／Play 店內搜尋
   「Nonlyphony」「不只譯」有無近似名稱。個人開源專案風險低，但留下查核紀錄。
3. **隱私政策上線**——以 `privacy-policy.zh-Hant.md`／`privacy-policy.en.md` 為底，
   填入 🧑 標記的欄位（聯絡信箱、實例網址、生效日期），放到任何靜態網址
   （GitHub Pages 即可，零成本）。**兩家商店都強制要求隱私政策 URL。**
4. **開發者帳號**（🧑 本人申請，CLAUDE.md §7）——Apple Developer Program US$99／年；
   Google Play Console US$25 一次性。付款與個資皆需帳號持有人。
5. **提審素材**——螢幕截圖（6.7"／6.5"＋平板）、描述文案（zh-Hant／en）、年齡分級
   （教育／學習，無不當內容）、**資料安全聲明**（見下方對照表）、Demo 說明
   （自架伺服器或提供測試帳號——訪客模式免帳號是優勢）。

## 商店「資料安全聲明」對照表（依現行實作填寫）

| 商店欄位 | 實況 | 填法 |
| --- | --- | --- |
| 收集的資料類型 | 裝置 ID（訪客辨識）、輸入文字（翻譯）、學習紀錄（同意研究後、假名化） | App 活動／其他使用者內容 |
| 錄音 | **評分後立即刪除，不保存**（ADR-011） | 不宣告為「收集」（暫時處理）；Apple 麥克風用途須在審核備註說明 |
| 資料分享 | 無廣告、無追蹤式分析、無第三方分享 | 不分享 |
| 資料加密 | `https://` 伺服器全程 TLS；App 也允許區網 `http://` 自架伺服器（不加密） | 🧑 上架前確認：保留 `http://` 時不宜填「全部加密」 |
| 刪除權 | 設定頁可刪除本機資料與伺服器資料，訪客也適用、立即生效（FR-01.AC-4、ADR-020）；經營者須在 30 天內清除備份 | 提供刪除機制：是 |

## Apple 審核注意（UGC 政策）

- 目前版本**不含公開社群功能**（T3.04 的社群句庫預設由各自架實例的 content_admin 審核），
  以**工具／教育類**送審最單純。
- 日後若開放跨實例的公開貢獻內容，Apple 要求 UGC App 具備：檢舉機制、封鎖使用者機制、
  延遲發布（我們已有 content_admin 審核）——到時補檢舉入口即可。
- 訪客模式不需帳號（FR-01 選用）→ 不觸發「帳號註冊」相關審核要求（如 Apple 刪帳號規定
  仍建議保留——設定頁已提供刪除，ADR-020）。

## Android 正式簽章

金鑰由你保管，**遺失就無法更新已散布的 App**；請備份在 repo 以外的安全位置。

1. 建立金鑰（依提示設定密碼）：

   ```bash
   keytool -genkeypair -v -keystore ~/nonlyphony-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```

2. 新增 `apps/mobile/android/key.properties`（已列入 `.gitignore`，不可提交）：

   ```properties
   storeFile=/你的路徑/nonlyphony-upload.jks
   storePassword=你的密碼
   keyAlias=upload
   keyPassword=你的密碼
   ```

3. 在 `apps/mobile` 打包：上架 Google Play 用 `flutter build appbundle --release`；直接散布用 `flutter build apk --release`。

沒有 `key.properties` 時會使用測試簽章，這種成品只能自己試用，不能上架。

## 免費替代路徑（不上商店）

- **Android**：`flutter build apk` 直接散布（GitHub Releases），零成本；須在 README 說明
  安裝未知來源的步驟與風險。
- 網頁版：目前無（Flutter 行動 App）；日後可評估 Flutter Web。
