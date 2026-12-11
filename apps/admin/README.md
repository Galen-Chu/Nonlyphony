# Nonlyphony 管理後台（apps/admin）

React 18 + Vite + TypeScript（T2.12、FR-23）。四個面板：句庫管理（A01）、混淆點規則（A02）、回報審核（A03）、用量與模型（A04）。

## 開發

```bash
npm install
npm run dev        # http://localhost:5173
npm test           # vitest
npm run build      # tsc --noEmit + vite build
```

API 位址由 `VITE_API_BASE` 環境變數指定（預設 `http://localhost:55800/v1`）。

## 登入

以伺服器設定的 `ADMIN_CODE` 登入（`POST /v1/admin/auth/token`，取得 system_admin JWT；連錯 5 次鎖 15 分鐘）。Token 存於 `localStorage`。

## 與生成客戶端的關係

API 契約由 `docs/api/openapi.yaml` 把關（CI openapi-check job 重產生並比對 `packages/api-client`）。此處以輕量 typed fetch（`src/api.ts`）對接 admin 端點，避免引入生成客戶端的建置鏈；端點形態變更時同步更新 `src/api.ts` 的型別即可（後端 pydantic 模型為單一來源）。
