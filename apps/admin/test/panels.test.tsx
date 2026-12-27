// 四個面板：清單渲染與操作（PATCH/PUT 呼叫參數）
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { setToken } from "../src/api";
import { makeT } from "../src/i18n";
import { ContributionsPanel } from "../src/panels/ContributionsPanel";
import { PhrasebookPanel } from "../src/panels/PhrasebookPanel";
import { ReportsPanel } from "../src/panels/ReportsPanel";
import { RulesPanel } from "../src/panels/RulesPanel";
import { SystemPanel } from "../src/panels/SystemPanel";

type Handler = (url: string, method: string, body: unknown) => { status: number; body: unknown };

function mockFetch(handler: Handler) {
  const calls: { url: string; method: string; body: unknown }[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      const url = String(input);
      const method = init?.method ?? "GET";
      const body = init?.body ? JSON.parse(String(init.body)) : undefined;
      calls.push({ url, method, body });
      const { status, body: respBody } = handler(url, method, body);
      return new Response(JSON.stringify(respBody), {
        status,
        headers: { "Content-Type": "application/json" },
      });
    }),
  );
  return calls;
}

const t = makeT("zh-Hant");

describe("RulesPanel", () => {
  beforeEach(() => setToken("t"));
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  it("列出規則；切換啟用 → PATCH enabled（FR-23.AC-1）", async () => {
    const calls = mockFetch((url) => {
      if (url.includes("/admin/confusion-rules") && !url.includes("/r-1")) {
        return {
          status: 200,
          body: [
            {
              rule_id: "r-1",
              type: "false_friend",
              lang_a: "es",
              lang_b: "en",
              pattern: {},
              explanation: { "zh-Hant": "說明", en: "note" },
              enabled: true,
            },
          ],
        };
      }
      return { status: 200, body: {} };
    });
    render(<RulesPanel t={t} />);
    await waitFor(() => expect(screen.getByText("r-1")).toBeTruthy());
    fireEvent.click(screen.getByLabelText("啟用 r-1"));
    await waitFor(() => {
      const patch = calls.find((c) => c.method === "PATCH");
      expect(patch?.url).toContain("/admin/confusion-rules/r-1");
      expect(patch?.body).toEqual({ enabled: false });
    });
  });
});

describe("PhrasebookPanel", () => {
  beforeEach(() => setToken("t"));
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  it("列出句子；點停用 → PATCH active:false", async () => {
    const calls = mockFetch((url, method) => {
      if (url.includes("/admin/phrasebook") && method === "GET") {
        return {
          status: 200,
          body: [
            {
              phrase_id: "p-1",
              source_text: "早安",
              source_lang: "zh-Hant",
              topic: "daily",
              active: true,
              variants: [],
            },
          ],
        };
      }
      return { status: 200, body: {} };
    });
    render(<PhrasebookPanel t={t} />);
    await waitFor(() => expect(screen.getByText("早安")).toBeTruthy());
    fireEvent.click(screen.getByRole("button", { name: "停用" }));
    await waitFor(() => {
      const patch = calls.find((c) => c.method === "PATCH");
      expect(patch?.url).toContain("/admin/phrasebook/p-1");
      expect(patch?.body).toEqual({ active: false });
    });
  });
});

describe("ContributionsPanel", () => {
  beforeEach(() => setToken("t"));
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  it("T3.04：列出待審貢獻；點上架 → PATCH approve", async () => {
    const calls = mockFetch((url, method) => {
      if (url.includes("/admin/community/contributions") && method === "GET") {
        return {
          status: 200,
          body: [
            {
              contribution_id: "c-1",
              source_text: "想學這句",
              source_lang: "zh-Hant",
              topic: null,
              status: "pending",
              submitted_by: "u-1",
              created_at: "2026-12-15T00:00:00Z",
              phrase_id: null,
              review_note: null,
              reviewed_at: null,
            },
          ],
        };
      }
      return { status: 200, body: {} };
    });
    render(<ContributionsPanel t={t} />);
    await waitFor(() => expect(screen.getByText("想學這句")).toBeTruthy());
    expect(screen.getByText(/CC0 已同意/)).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "上架（自動翻譯六語）" }));
    await waitFor(() => {
      const patch = calls.find((c) => c.method === "PATCH");
      expect(patch?.url).toContain("/admin/community/contributions/c-1");
      expect(patch?.body).toEqual({ action: "approve" });
    });
  });
});

describe("ReportsPanel", () => {
  beforeEach(() => setToken("t"));
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  it("列出待處理回報；填修正文字 → PATCH fixed＋corrected_text（FR-23.AC-2）", async () => {
    const calls = mockFetch((url, method) => {
      if (url.includes("/admin/reports") && method === "GET") {
        return {
          status: 200,
          body: [
            {
              report_id: "rep-1",
              variant_id: "v-1",
              phrase_id: "p-1",
              source_text: "早安",
              category: "wrong_meaning",
              note: "不自然",
              status: "open",
              variant: { lang: "ja", text: "おはよう", romanization: null },
              created_at: "2026-12-11T00:00:00Z",
            },
          ],
        };
      }
      return { status: 200, body: {} };
    });
    render(<ReportsPanel t={t} />);
    await waitFor(() => expect(screen.getByText(/おはよう/)).toBeTruthy());
    fireEvent.change(screen.getByLabelText("修正文字"), { target: { value: "おはようございます" } });
    fireEvent.click(screen.getByRole("button", { name: "修正並關閉" }));
    await waitFor(() => {
      const patch = calls.find((c) => c.method === "PATCH");
      expect(patch?.url).toContain("/admin/reports/rep-1");
      expect(patch?.body).toEqual({ status: "fixed", corrected_text: "おはようございます" });
    });
  });

  it("駁回 → PATCH rejected", async () => {
    const calls = mockFetch((url, method) => {
      if (url.includes("/admin/reports") && method === "GET") {
        return {
          status: 200,
          body: [
            {
              report_id: "rep-2",
              variant_id: "v-2",
              phrase_id: "p-2",
              source_text: "晚安",
              category: "other",
              note: null,
              status: "open",
              variant: { lang: "es", text: "buenas noches", romanization: null },
              created_at: "2026-12-11T00:00:00Z",
            },
          ],
        };
      }
      return { status: 200, body: {} };
    });
    render(<ReportsPanel t={t} />);
    await waitFor(() => expect(screen.getByText(/buenas noches/)).toBeTruthy());
    fireEvent.click(screen.getByRole("button", { name: "駁回" }));
    await waitFor(() => {
      const patch = calls.find((c) => c.method === "PATCH");
      expect(patch?.body).toEqual({ status: "rejected" });
    });
  });
});

describe("SystemPanel", () => {
  beforeEach(() => setToken("t"));
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  function routes() {
    return {
      settings: {
        daily_limits: { translations: 10, pronunciation_checks: null, tutor_questions: null, voice_inputs: null },
        implementations: { translate: ["madlad400-3b", "opus-mt"] },
      },
      health: [
        { capability: "translate", implementation: "madlad400-3b", healthy: true, p95_ms: 120 },
        { capability: "tts", implementation: "mock-tts", healthy: false, p95_ms: null },
      ],
    };
  }

  it("顯示設定與健康狀態", async () => {
    const r = routes();
    mockFetch((url, method) => {
      if (url.includes("/admin/health") && method === "GET") return { status: 200, body: r.health };
      if (url.includes("/admin/settings") && method === "GET")
        return { status: 200, body: r.settings };
      return { status: 200, body: {} };
    });
    render(<SystemPanel t={t} />);
    await waitFor(() => expect(screen.getAllByText("madlad400-3b").length).toBeGreaterThan(0));
    expect(screen.getByText("opus-mt")).toBeTruthy();
    expect(screen.getByText("mock-tts")).toBeTruthy();
  });

  it("儲存上限 → PUT daily_limits（FR-23.AC-3）", async () => {
    const r = routes();
    const calls = mockFetch((url, method) => {
      if (url.includes("/admin/health") && method === "GET") return { status: 200, body: r.health };
      if (url.includes("/admin/settings")) return { status: 200, body: r.settings };
      return { status: 200, body: {} };
    });
    render(<SystemPanel t={t} />);
    await waitFor(() => expect(screen.getAllByText("madlad400-3b").length).toBeGreaterThan(0));
    const input = screen.getByLabelText("翻譯", { exact: false });
    fireEvent.change(input, { target: { value: "5" } });
    fireEvent.click(screen.getAllByRole("button", { name: "儲存" })[0]);
    await waitFor(() => {
      const put = calls.find((c) => c.method === "PUT");
      expect(put?.body).toEqual({
        daily_limits: { translations: 5, pronunciation_checks: null, tutor_questions: null, voice_inputs: null },
      });
    });
  });

  it("取消勾選實作 → PUT implementations 不含該實作", async () => {
    const r = routes();
    const calls = mockFetch((url, method) => {
      if (url.includes("/admin/health") && method === "GET") return { status: 200, body: r.health };
      if (url.includes("/admin/settings")) return { status: 200, body: r.settings };
      return { status: 200, body: {} };
    });
    render(<SystemPanel t={t} />);
    await waitFor(() => expect(screen.getByText("opus-mt")).toBeTruthy());
    fireEvent.click(screen.getByRole("checkbox", { name: /opus-mt/ }));
    fireEvent.click(screen.getAllByRole("button", { name: "儲存" })[1]);
    await waitFor(() => {
      const put = calls.filter((c) => c.method === "PUT").at(-1);
      expect(put?.body).toEqual({
        implementations: { translate: ["madlad400-3b"] },
      });
    });
  });
});
