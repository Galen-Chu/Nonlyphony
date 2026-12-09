# Nonlyphony App（apps/mobile）

Flutter 3.x（iOS、Android）。規格：`docs/design/ui-spec.md`、線框稿 `docs/design/wireframes.html`。

## 骨架內容（T0.13）

- **路由**：go_router；首次啟動 → S01 設定流程（母語 → 研究參與 → 目標語言），完成後四分頁（翻譯／複習／句卡／設定）。
- **l10n**：`zh-Hant`（`app_zh.arb`）與 `en`（`app_en.arb`）；所有文字走 l10n，不寫死字串。
- **深色模式**：MaterialApp `theme`/`darkTheme`/`themeMode`，色碼來自 design tokens。
- **design tokens**：`lib/design/tokens.dart`；測試驗證與 `docs/design/design-tokens.json` 一致。
- **drift 本機資料庫**：`lib/db/app_db.dart`（cards、review_logs，欄位對應 `db/schema.sql`；FSRS 排程於 T1.14 接上）。

## 開發

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs   # 產生 app_db.g.dart
flutter analyze
flutter test
```

狀態管理 Riverpod；設定存 shared_preferences（訪客資料只在裝置，ADR-007）。
