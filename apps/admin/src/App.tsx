import { useState } from "react";
import { ApiError, adminApi, getToken, setToken } from "./api";
import { makeT, type Lang } from "./i18n";
import { ContributionsPanel } from "./panels/ContributionsPanel";
import { PhrasebookPanel } from "./panels/PhrasebookPanel";
import { RulesPanel } from "./panels/RulesPanel";
import { ReportsPanel } from "./panels/ReportsPanel";
import { SystemPanel } from "./panels/SystemPanel";

type Tab = "phrasebook" | "community" | "rules" | "reports" | "system";

export function App(): JSX.Element {
  const [lang, setLang] = useState<Lang>("zh-Hant");
  const t = makeT(lang);
  const [token, setTokenState] = useState<string | null>(getToken());
  const [tab, setTab] = useState<Tab>("phrasebook");
  const [code, setCode] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  if (!token) {
    return (
      <main style={{ maxWidth: 420, margin: "4rem auto", fontFamily: "system-ui" }}>
        <h1>{t("appTitle")}</h1>
        <form
          onSubmit={async (e) => {
            e.preventDefault();
            setBusy(true);
            setError(null);
            try {
              const resp = await adminApi.login(code);
              setToken(resp.access_token);
              setTokenState(resp.access_token);
            } catch (err) {
              if (err instanceof ApiError && err.status === 429) setError(t("lockedOut"));
              else if (err instanceof ApiError && err.status !== 503) setError(t("loginFailed"));
              else setError(err instanceof Error ? err.message : "error");
            } finally {
              setBusy(false);
            }
          }}
        >
          <label>
            {t("adminCode")}
            <input
              type="password"
              value={code}
              onChange={(e) => setCode(e.target.value)}
              minLength={8}
              required
              style={{ display: "block", width: "100%", margin: "0.5rem 0" }}
            />
          </label>
          <button type="submit" disabled={busy}>
            {t("login")}
          </button>
          {error && <p role="alert">{error}</p>}
        </form>
      </main>
    );
  }

  const tabs: { key: Tab; label: string }[] = [
    { key: "phrasebook", label: t("tabPhrasebook") },
    { key: "community", label: t("tabCommunity") },
    { key: "rules", label: t("tabRules") },
    { key: "reports", label: t("tabReports") },
    { key: "system", label: t("tabSystem") },
  ];

  return (
    <main style={{ fontFamily: "system-ui", padding: "1rem 2rem" }}>
      <header
        style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}
      >
        <h1>{t("appTitle")}</h1>
        <div>
          <select
            aria-label="language"
            value={lang}
            onChange={(e) => setLang(e.target.value as Lang)}
          >
            <option value="zh-Hant">zh-Hant</option>
            <option value="en">en</option>
          </select>{" "}
          <button
            onClick={() => {
              setToken(null);
              setTokenState(null);
              setCode("");
            }}
          >
            {t("logout")}
          </button>
        </div>
      </header>
      <nav style={{ display: "flex", gap: "0.5rem", margin: "0.5rem 0 1.5rem" }}>
        {tabs.map(({ key, label }) => (
          <button
            key={key}
            aria-current={tab === key}
            style={{ fontWeight: tab === key ? "bold" : "normal" }}
            onClick={() => setTab(key)}
          >
            {label}
          </button>
        ))}
      </nav>
      {tab === "phrasebook" && <PhrasebookPanel t={t} />}
      {tab === "community" && <ContributionsPanel t={t} />}
      {tab === "rules" && <RulesPanel t={t} />}
      {tab === "reports" && <ReportsPanel t={t} />}
      {tab === "system" && <SystemPanel t={t} />}
    </main>
  );
}
