// 後台 API 客戶端（契約：docs/api/openapi.yaml 的 admin 標籤端點；
// 由 openapi-check job 把關，此處手寫輕量 typed fetch）
export const API_BASE: string =
  (import.meta.env.VITE_API_BASE as string | undefined) ?? "http://localhost:55800/v1";

const TOKEN_KEY = "nonlyphony_admin_token";

export function getToken(): string | null {
  return localStorage.getItem(TOKEN_KEY);
}

export function setToken(token: string | null): void {
  if (token === null) localStorage.removeItem(TOKEN_KEY);
  else localStorage.setItem(TOKEN_KEY, token);
}

export class ApiError extends Error {
  constructor(
    public status: number,
    message: string,
  ) {
    super(message);
  }
}

async function request<T>(method: string, path: string, body?: unknown): Promise<T> {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  const token = getToken();
  if (token) headers.Authorization = `Bearer ${token}`;
  const resp = await fetch(`${API_BASE}${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!resp.ok) {
    let message = `${resp.status}`;
    try {
      const data = (await resp.json()) as { message?: string };
      if (data?.message) message = data.message;
    } catch {
      // 非 JSON 錯誤回應
    }
    throw new ApiError(resp.status, message);
  }
  if (resp.status === 204 || resp.headers.get("content-length") === "0") {
    return undefined as T;
  }
  return (await resp.json()) as T;
}

// ── 型別（對應 openapi schemas） ────────────────────────────────────────────

export interface ConfusionRule {
  rule_id: string;
  type: "pronunciation" | "false_friend" | "spelling" | "word_order";
  lang_a: string;
  lang_b: string | null;
  pattern: Record<string, unknown>;
  explanation: { "zh-Hant"?: string; en?: string };
  enabled: boolean;
}

export interface PhrasebookVariant {
  variant_id: string;
  lang: string;
  text: string;
  romanization: string | null;
  provider: string;
  reviewed: boolean;
}

export interface PhrasebookEntry {
  phrase_id: string;
  source_text: string;
  source_lang: string;
  topic: string | null;
  active: boolean;
  variants: PhrasebookVariant[];
}

export interface CommunityContribution {
  contribution_id: string;
  source_text: string;
  source_lang: string;
  topic: string | null;
  status: string;
  submitted_by: string;
  created_at: string;
  phrase_id: string | null;
  review_note: string | null;
  reviewed_at: string | null;
}

export interface AdminReport {
  report_id: string;
  variant_id: string;
  phrase_id: string;
  source_text: string;
  category: string;
  note: string | null;
  status: "open" | "fixed" | "rejected";
  variant: { lang: string; text: string; romanization: string | null };
  created_at: string;
}

export interface AdminSettings {
  daily_limits: {
    translations: number | null;
    pronunciation_checks: number | null;
    tutor_questions: number | null;
    voice_inputs: number | null;
  } | null;
  implementations: Record<string, string[]>;
}

export interface HealthItem {
  capability: string;
  implementation: string;
  healthy: boolean;
  p95_ms: number | null;
}

export interface TokenResponse {
  access_token: string;
  expires_in: number;
  user_id: string;
  is_guest: boolean;
}

// ── API ─────────────────────────────────────────────────────────────────────

export const adminApi = {
  login: async (adminCode: string): Promise<TokenResponse> => {
    const resp = await request<TokenResponse>("POST", "/admin/auth/token", {
      admin_code: adminCode,
    });
    setToken(resp.access_token);
    return resp;
  },

  listRules: () => request<ConfusionRule[]>("GET", "/admin/confusion-rules"),
  createRule: (rule: Partial<ConfusionRule> & { rule_id: string }) =>
    request<{ rule_id: string }>("POST", "/admin/confusion-rules", rule),
  patchRule: (ruleId: string, patch: Partial<ConfusionRule>) =>
    request<{ rule_id: string }>("PATCH", `/admin/confusion-rules/${ruleId}`, patch),

  listPhrasebook: (topic?: string) =>
    request<PhrasebookEntry[]>("GET", `/admin/phrasebook${topic ? `?topic=${topic}` : ""}`),
  createSentence: (body: {
    source_text: string;
    source_lang: string;
    topic: string;
    variants?: { lang: string; text: string; romanization?: string }[];
  }) => request<{ phrase_id: string }>("POST", "/admin/phrasebook", body),
  patchSentence: (
    phraseId: string,
    patch: {
      source_text?: string;
      topic?: string;
      active?: boolean;
      variants?: { lang: string; text: string; romanization?: string }[];
    },
  ) => request<{ phrase_id: string }>("PATCH", `/admin/phrasebook/${phraseId}`, patch),

  listReports: (status: string) =>
    request<AdminReport[]>("GET", `/admin/reports?status=${status}`),

  listContributions: (status: string) =>
    request<CommunityContribution[]>(
      "GET",
      `/admin/community/contributions?status=${status}`,
    ),
  reviewContribution: (
    contributionId: string,
    body: { action: "approve" | "reject"; note?: string },
  ) =>
    request<{ contribution_id: string; status: string; phrase_id: string | null }>(
      "PATCH",
      `/admin/community/contributions/${contributionId}`,
      body,
    ),
  resolveReport: (reportId: string, patch: { status: string; corrected_text?: string }) =>
    request<{ report_id: string }>("PATCH", `/admin/reports/${reportId}`, patch),

  getSettings: () => request<AdminSettings>("GET", "/admin/settings"),
  putSettings: (body: {
    daily_limits?: Record<string, number | null>;
    implementations?: Record<string, string[]>;
  }) => request<AdminSettings>("PUT", "/admin/settings", body),

  health: () => request<HealthItem[]>("GET", "/admin/health"),
};
