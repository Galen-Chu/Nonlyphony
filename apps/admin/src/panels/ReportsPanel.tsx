import { useCallback, useEffect, useState } from "react";
import { adminApi, type AdminReport } from "../api";

type T = (key: string) => string;

const STATUSES = ["open", "fixed", "rejected"] as const;

export function ReportsPanel({ t }: { t: T }): JSX.Element {
  const [status, setStatus] = useState<(typeof STATUSES)[number]>("open");
  const [reports, setReports] = useState<AdminReport[] | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    setError(null);
    try {
      setReports(await adminApi.listReports(status));
    } catch {
      setError(t("loadFailed"));
    }
  }, [status]); // eslint-disable-line react-hooks/exhaustive-deps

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

  return (
    <section>
      <nav style={{ margin: "0.5rem 0" }}>
        {STATUSES.map((s) => (
          <button
            key={s}
            aria-current={status === s}
            style={{ fontWeight: status === s ? "bold" : "normal" }}
            onClick={() => setStatus(s)}
          >
            {t(s)}
          </button>
        ))}
      </nav>
      {reports === null ? (
        <p aria-busy="true">{t("loading")}</p>
      ) : reports.length === 0 ? (
        <p>—</p>
      ) : (
        <ul>
          {reports.map((report) => (
            <li key={report.report_id} data-report={report.report_id} style={{ marginBottom: "1rem" }}>
              <div>
                <strong>{report.source_text}</strong>{" "}
                <small>
                  [{t(report.status)}] {t("category")}: {report.category}
                </small>
              </div>
              <div>
                {t("reportedVariant")}：{report.variant.lang} — {report.variant.text}
              </div>
              {report.note && (
                <div>
                  {t("note")}: {report.note}
                </div>
              )}
              {report.status === "open" && (
                <ReportActions t={t} report={report} onDone={load} />
              )}
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function ReportActions({
  t,
  report,
  onDone,
}: {
  t: T;
  report: AdminReport;
  onDone: () => Promise<void>;
}) {
  const [corrected, setCorrected] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  return (
    <form
      style={{ marginTop: "0.5rem" }}
      onSubmit={async (e) => {
        e.preventDefault();
        setBusy(true);
        setError(null);
        try {
          await adminApi.resolveReport(report.report_id, {
            status: "fixed",
            corrected_text: corrected,
          });
          setCorrected("");
          await onDone();
        } catch (err) {
          setError(err instanceof Error ? err.message : "error");
        } finally {
          setBusy(false);
        }
      }}
    >
      <label>
        {t("correctedText")}{" "}
        <input value={corrected} onChange={(e) => setCorrected(e.target.value)} required />
      </label>{" "}
      <button type="submit" disabled={busy}>
        {t("fix")}
      </button>{" "}
      <button
        type="button"
        disabled={busy}
        onClick={async () => {
          setBusy(true);
          try {
            await adminApi.resolveReport(report.report_id, { status: "rejected" });
            await onDone();
          } finally {
            setBusy(false);
          }
        }}
      >
        {t("reject")}
      </button>
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
