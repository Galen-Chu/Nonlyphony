import { useCallback, useEffect, useState } from "react";
import { adminApi, type PhrasebookEntry } from "../api";

type T = (key: string) => string;

const TOPICS = ["travel", "work", "daily"];
const LANGS = ["ja", "en", "ko", "es", "fr", "de"];

export function PhrasebookPanel({ t }: { t: T }): JSX.Element {
  const [entries, setEntries] = useState<PhrasebookEntry[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [topic, setTopic] = useState<string>("");
  const [editing, setEditing] = useState<string | null>(null);

  const load = useCallback(async () => {
    setError(null);
    try {
      setEntries(await adminApi.listPhrasebook(topic || undefined));
    } catch {
      setError(t("loadFailed"));
    }
    // t 為穩定字典查表函式，不列入相依
  }, [topic]); // eslint-disable-line react-hooks/exhaustive-deps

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
  if (entries === null) return <p aria-busy="true">{t("loading")}</p>;

  return (
    <section>
      <label>
        {t("topic")}：{" "}
        <select value={topic} onChange={(e) => setTopic(e.target.value)}>
          <option value="">{t("allTopics")}</option>
          {TOPICS.map((tp) => (
            <option key={tp} value={tp}>
              {tp}
            </option>
          ))}
        </select>
      </label>

      <NewSentenceForm t={t} onCreated={load} />

      <table>
        <tbody>
          {entries.map((entry) => (
            <tr key={entry.phrase_id} data-phrase={entry.phrase_id}>
              <td>
                {editing === entry.phrase_id ? (
                  <EditForm t={t} entry={entry} onDone={() => { setEditing(null); void load(); }} />
                ) : (
                  <div>
                    <strong>{entry.source_text}</strong>{" "}
                    <small>
                      [{entry.topic}] {entry.active ? t("active") : t("inactive")}
                    </small>
                    <ul>
                      {entry.variants.map((v) => (
                        <li key={v.variant_id}>
                          {v.lang}: {v.text}
                          {v.reviewed ? ` ✅${t("humanReviewed")}` : ""}{" "}
                          <small>({v.provider})</small>
                        </li>
                      ))}
                    </ul>
                    <button onClick={() => setEditing(entry.phrase_id)}>
                      {t("editTranslations")}
                    </button>{" "}
                    <button
                      onClick={async () => {
                        await adminApi.patchSentence(entry.phrase_id, {
                          active: !entry.active,
                        });
                        await load();
                      }}
                    >
                      {entry.active ? t("disable") : t("enable")}
                    </button>
                  </div>
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

function NewSentenceForm({ t, onCreated }: { t: T; onCreated: () => Promise<void> }) {
  const [sourceText, setSourceText] = useState("");
  const [sourceLang, setSourceLang] = useState("zh-Hant");
  const [topic, setTopic] = useState("daily");
  const [lang, setLang] = useState("ja");
  const [text, setText] = useState("");
  const [busy, setBusy] = useState(false);

  return (
    <form
      onSubmit={async (e) => {
        e.preventDefault();
        setBusy(true);
        try {
          await adminApi.createSentence({
            source_text: sourceText,
            source_lang: sourceLang,
            topic,
            variants: text ? [{ lang, text }] : [],
          });
          setSourceText("");
          setText("");
          await onCreated();
        } finally {
          setBusy(false);
        }
      }}
      style={{ margin: "1rem 0", padding: "0.75rem", border: "1px solid #ccc" }}
    >
      <fieldset>
        <legend>{t("addSentence")}</legend>
        <label>
          {t("sourceText")}{" "}
          <input value={sourceText} onChange={(e) => setSourceText(e.target.value)} required />
        </label>{" "}
        <label>
          {t("sourceLang")}{" "}
          <select value={sourceLang} onChange={(e) => setSourceLang(e.target.value)}>
            <option value="zh-Hant">zh-Hant</option>
            <option value="en">en</option>
          </select>
        </label>{" "}
        <label>
          {t("topic")}{" "}
          <select value={topic} onChange={(e) => setTopic(e.target.value)}>
            {TOPICS.map((tp) => (
              <option key={tp}>{tp}</option>
            ))}
          </select>
        </label>{" "}
        <label>
          {t("lang")}{" "}
          <select value={lang} onChange={(e) => setLang(e.target.value)}>
            {LANGS.map((l) => (
              <option key={l}>{l}</option>
            ))}
          </select>
        </label>{" "}
        <label>
          {t("text")}{" "}
          <input value={text} onChange={(e) => setText(e.target.value)} />
        </label>{" "}
        <button type="submit" disabled={busy}>
          {t("addSentence")}
        </button>
      </fieldset>
    </form>
  );
}

function EditForm({
  t,
  entry,
  onDone,
}: {
  t: T;
  entry: PhrasebookEntry;
  onDone: () => void;
}) {
  const [lang, setLang] = useState(entry.variants[0]?.lang ?? "ja");
  const [text, setText] = useState(entry.variants[0]?.text ?? "");
  const [romanization, setRomanization] = useState(entry.variants[0]?.romanization ?? "");
  const [busy, setBusy] = useState(false);

  return (
    <form
      onSubmit={async (e) => {
        e.preventDefault();
        setBusy(true);
        try {
          await adminApi.patchSentence(entry.phrase_id, {
            variants: [{ lang, text, romanization: romanization || undefined }],
          });
          onDone();
        } finally {
          setBusy(false);
        }
      }}
    >
      <label>
        {t("lang")}{" "}
        <select value={lang} onChange={(e) => setLang(e.target.value)}>
          {LANGS.map((l) => (
            <option key={l}>{l}</option>
          ))}
        </select>
      </label>{" "}
      <label>
        {t("text")} <input value={text} onChange={(e) => setText(e.target.value)} required />
      </label>{" "}
      <label>
        {t("romanization")}{" "}
        <input value={romanization} onChange={(e) => setRomanization(e.target.value)} />
      </label>{" "}
      <button type="submit" disabled={busy}>
        {t("save")}
      </button>{" "}
      <button type="button" onClick={onDone}>
        {t("cancel")}
      </button>
    </form>
  );
}
