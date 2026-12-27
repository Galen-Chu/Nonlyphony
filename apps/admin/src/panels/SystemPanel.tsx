import { useCallback, useEffect, useState } from "react";
import { adminApi, type AdminSettings, type HealthItem } from "../api";

type T = (key: string) => string;

export function SystemPanel({ t }: { t: T }): JSX.Element {
  const [settings, setSettings] = useState<AdminSettings | null>(null);
  const [health, setHealth] = useState<HealthItem[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [saved, setSaved] = useState(false);

  const load = useCallback(async () => {
    setError(null);
    try {
      const [s, h] = await Promise.all([adminApi.getSettings(), adminApi.health()]);
      setSettings(s);
      setHealth(h);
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
  if (settings === null || health === null) return <p aria-busy="true">{t("loading")}</p>;

  const limits = settings.daily_limits ?? {
    translations: null,
    pronunciation_checks: null,
    tutor_questions: null,
    voice_inputs: null,
  };
  const impls = settings.implementations ?? {};

  return (
    <section>
      <LimitsForm
        t={t}
        initial={limits}
        onSaved={async (body) => {
          await adminApi.putSettings(body);
          setSaved(true);
          await load();
        }}
        saved={saved}
      />
      <ImplsForm
        t={t}
        impls={impls}
        onSaved={async (body) => {
          await adminApi.putSettings(body);
          await load();
        }}
      />
      <h2>{t("health")}</h2>
      <table>
        <thead>
          <tr>
            <th>{t("capability")}</th>
            <th>{t("implementation")}</th>
            <th>{t("healthy")}</th>
            <th>{t("p95")}</th>
          </tr>
        </thead>
        <tbody>
          {health.map((item) => (
            <tr key={`${item.capability}:${item.implementation}`}>
              <td>{item.capability}</td>
              <td>{item.implementation}</td>
              <td>{item.healthy ? "✅" : "❌"}</td>
              <td>{item.p95_ms ?? "—"}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

function LimitsForm({
  t,
  initial,
  onSaved,
  saved,
}: {
  t: T;
  initial: { translations: number | null; pronunciation_checks: number | null; tutor_questions: number | null; voice_inputs: number | null };
  onSaved: (body: { daily_limits: Record<string, number | null> }) => Promise<void>;
  saved: boolean;
}) {
  const [translations, setTranslations] = useState(String(initial.translations ?? ""));
  const [pronunciation, setPronunciation] = useState(String(initial.pronunciation_checks ?? ""));
  const [tutor, setTutor] = useState(String(initial.tutor_questions ?? ""));
  const [voice, setVoice] = useState(String(initial.voice_inputs ?? ""));

  const parse = (v: string): number | null => (v === "" ? null : Number(v));

  return (
    <form
      onSubmit={async (e) => {
        e.preventDefault();
        await onSaved({
          daily_limits: {
            translations: parse(translations),
            pronunciation_checks: parse(pronunciation),
            tutor_questions: parse(tutor),
            voice_inputs: parse(voice),
          },
        });
      }}
      style={{ margin: "1rem 0", padding: "0.75rem", border: "1px solid #ccc" }}
    >
      <fieldset>
        <legend>{t("dailyLimits")}</legend>
        <label>
          {t("translations")}{" "}
          <input
            type="number"
            min={0}
            value={translations}
            onChange={(e) => setTranslations(e.target.value)}
          />
        </label>{" "}
        <label>
          {t("pronunciationChecks")}{" "}
          <input
            type="number"
            min={0}
            value={pronunciation}
            onChange={(e) => setPronunciation(e.target.value)}
          />
        </label>{" "}
        <label>
          {t("tutorQuestions")}{" "}
          <input
            type="number"
            min={0}
            value={tutor}
            onChange={(e) => setTutor(e.target.value)}
          />
        </label>{" "}
        <label>
          {t("voiceInputs")}{" "}
          <input
            type="number"
            min={0}
            value={voice}
            onChange={(e) => setVoice(e.target.value)}
          />
        </label>{" "}
        <button type="submit">{t("save")}</button>
        {saved && <span> {t("saved")}</span>}
      </fieldset>
    </form>
  );
}

function ImplsForm({
  t,
  impls,
  onSaved,
}: {
  t: T;
  impls: Record<string, string[]>;
  onSaved: (body: { implementations: Record<string, string[]> }) => Promise<void>;
}) {
  const [checked, setChecked] = useState<Record<string, boolean>>(() => {
    const state: Record<string, boolean> = {};
    for (const [capability, names] of Object.entries(impls)) {
      for (const name of names) state[`${capability}:${name}`] = true;
    }
    return state;
  });

  return (
    <form
      onSubmit={async (e) => {
        e.preventDefault();
        const body: Record<string, string[]> = {};
        for (const [capability, names] of Object.entries(impls)) {
          body[capability] = names.filter((n) => checked[`${capability}:${n}`]);
        }
        await onSaved({ implementations: body });
      }}
      style={{ margin: "1rem 0", padding: "0.75rem", border: "1px solid #ccc" }}
    >
      <fieldset>
        <legend>{t("implementations")}</legend>
        {Object.entries(impls).map(([capability, names]) => (
          <div key={capability}>
            <strong>{capability}</strong>:{" "}
            {names.map((name) => (
              <label key={name} style={{ marginRight: "1rem" }}>
                <input
                  type="checkbox"
                  checked={checked[`${capability}:${name}`] ?? false}
                  onChange={(e) =>
                    setChecked({ ...checked, [`${capability}:${name}`]: e.target.checked })
                  }
                />{" "}
                {name}
              </label>
            ))}
          </div>
        ))}
        <button type="submit">{t("save")}</button>
      </fieldset>
    </form>
  );
}
