import { useCallback, useEffect, useState } from "react";
import { adminApi, type ConfusionRule } from "../api";

type T = (key: string) => string;

const TYPES = ["pronunciation", "false_friend", "spelling", "word_order"] as const;

export function RulesPanel({ t }: { t: T }): JSX.Element {
  const [rules, setRules] = useState<ConfusionRule[] | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    setError(null);
    try {
      setRules(await adminApi.listRules());
    } catch {
      setError(t("loadFailed"));
    }
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    void load();
  }, [load]);

  if (error) {
    return (
      <section>
        <p role="alert">{error}</p>
        <button onClick={() => void load()}>{t("retry")}</button>
      </section>
    );
  }
  if (rules === null) return <p aria-busy="true">{t("loading")}</p>;

  return (
    <section>
      <NewRuleForm t={t} onCreated={load} />
      <table>
        <thead>
          <tr>
            <th>{t("ruleId")}</th>
            <th>{t("ruleType")}</th>
            <th>{t("langs")}</th>
            <th>{t("explanation")}</th>
            <th>{t("enabled")}</th>
          </tr>
        </thead>
        <tbody>
          {rules.map((rule) => (
            <tr key={rule.rule_id} data-rule={rule.rule_id}>
              <td>
                <code>{rule.rule_id}</code>
              </td>
              <td>{rule.type}</td>
              <td>
                {rule.lang_a}
                {rule.lang_b ? ` → ${rule.lang_b}` : ""}
              </td>
              <td>{rule.explanation["zh-Hant"] ?? rule.explanation.en ?? ""}</td>
              <td>
                <input
                  type="checkbox"
                  aria-label={`${t("enabled")} ${rule.rule_id}`}
                  checked={rule.enabled}
                  onChange={async (e) => {
                    await adminApi.patchRule(rule.rule_id, { enabled: e.target.checked });
                    await load();
                  }}
                />
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

function NewRuleForm({ t, onCreated }: { t: T; onCreated: () => Promise<void> }) {
  const [ruleId, setRuleId] = useState("");
  const [type, setType] = useState<(typeof TYPES)[number]>("false_friend");
  const [langA, setLangA] = useState("es");
  const [langB, setLangB] = useState("en");
  const [word, setWord] = useState("");
  const [zh, setZh] = useState("");
  const [en, setEn] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  return (
    <form
      onSubmit={async (e) => {
        e.preventDefault();
        setBusy(true);
        setError(null);
        try {
          await adminApi.createRule({
            rule_id: ruleId,
            type,
            lang_a: langA,
            lang_b: langB || null,
            pattern: { kind: "contains", text: word },
            explanation: { "zh-Hant": zh, en },
          });
          setRuleId("");
          setWord("");
          setZh("");
          setEn("");
          await onCreated();
        } catch (err) {
          setError(err instanceof Error ? err.message : "error");
        } finally {
          setBusy(false);
        }
      }}
      style={{ margin: "1rem 0", padding: "0.75rem", border: "1px solid #ccc" }}
    >
      <fieldset>
        <legend>{t("addRule")}</legend>
        <label>
          {t("ruleId")} <input value={ruleId} onChange={(e) => setRuleId(e.target.value)} required minLength={3} />
        </label>{" "}
        <label>
          {t("ruleType")}{" "}
          <select value={type} onChange={(e) => setType(e.target.value as (typeof TYPES)[number])}>
            {TYPES.map((tp) => (
              <option key={tp}>{tp}</option>
            ))}
          </select>
        </label>{" "}
        <label>
          lang_a <input value={langA} onChange={(e) => setLangA(e.target.value)} required />
        </label>{" "}
        <label>
          lang_b <input value={langB} onChange={(e) => setLangB(e.target.value)} />
        </label>{" "}
        <label>
          word <input value={word} onChange={(e) => setWord(e.target.value)} required />
        </label>{" "}
        <label>
          {t("explanation")}（zh-Hant）{" "}
          <input value={zh} onChange={(e) => setZh(e.target.value)} required />
        </label>{" "}
        <label>
          {t("explanation")}(en) <input value={en} onChange={(e) => setEn(e.target.value)} required />
        </label>{" "}
        <button type="submit" disabled={busy}>
          {t("addRule")}
        </button>
        {error && <p role="alert">{error}</p>}
      </fieldset>
    </form>
  );
}
