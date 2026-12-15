// 社群句庫貢獻審核（T3.04、ADR-014 CC0）：pending → approve（上架＋自動翻譯六語）／reject。
import { useCallback, useEffect, useState } from "react";
import { adminApi, type CommunityContribution } from "../api";

type T = (key: string) => string;

const STATUSES = ["pending", "approved", "rejected"];

const STATUS_LABEL: Record<string, string> = {
  pending: "communityPending",
  approved: "communityApproved",
  rejected: "communityRejected",
};

export function ContributionsPanel({ t }: { t: T }): JSX.Element {
  const [status, setStatus] = useState("pending");
  const [items, setItems] = useState<CommunityContribution[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<string | null>(null);

  const load = useCallback(async () => {
    setError(null);
    try {
      setItems(await adminApi.listContributions(status));
    } catch {
      setError(t("loadFailed"));
    }
    // t 為穩定字典查表函式，不列入相依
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
  if (items === null) return <p aria-busy="true">{t("loading")}</p>;

  return (
    <section>
      <label>
        {t("communityStatus")}：{" "}
        <select value={status} onChange={(e) => setStatus(e.target.value)}>
          {STATUSES.map((s) => (
            <option key={s} value={s}>
              {t(STATUS_LABEL[s])}
            </option>
          ))}
        </select>
      </label>

      {items.length === 0 ? (
        <p>{t("communityEmpty")}</p>
      ) : (
        <table>
          <tbody>
            {items.map((c) => (
              <tr key={c.contribution_id} data-contribution={c.contribution_id}>
                <td>
                  <strong>{c.source_text}</strong>{" "}
                  <small>
                    [{c.topic ?? "—"}] {c.source_lang} · {t("communityCc0")}
                  </small>
                  {c.review_note ? <small> — {c.review_note}</small> : null}
                  {c.status === "pending" && (
                    <div>
                      <button
                        disabled={busy === c.contribution_id}
                        onClick={async () => {
                          setBusy(c.contribution_id);
                          try {
                            await adminApi.reviewContribution(c.contribution_id, {
                              action: "approve",
                            });
                            await load();
                          } finally {
                            setBusy(null);
                          }
                        }}
                      >
                        {t("communityApprove")}
                      </button>{" "}
                      <button
                        disabled={busy === c.contribution_id}
                        onClick={async () => {
                          setBusy(c.contribution_id);
                          try {
                            await adminApi.reviewContribution(c.contribution_id, {
                              action: "reject",
                            });
                            await load();
                          } finally {
                            setBusy(null);
                          }
                        }}
                      >
                        {t("communityReject")}
                      </button>
                    </div>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </section>
  );
}
