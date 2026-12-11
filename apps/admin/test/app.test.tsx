// App：登入閘門、分頁與雙語切換
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { App } from "../src/App";

function mockFetchByRoute(routes: Record<string, unknown>) {
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: RequestInfo | URL) => {
      const url = String(input);
      for (const [suffix, body] of Object.entries(routes)) {
        if (url.includes(suffix)) {
          return new Response(JSON.stringify(body), {
            status: 200,
            headers: { "Content-Type": "application/json" },
          });
        }
      }
      return new Response("{}", { status: 404 });
    }),
  );
}

describe("App", () => {
  beforeEach(() => {
    localStorage.clear();
  });
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  it("未登入 → 顯示管理碼登入表單", () => {
    mockFetchByRoute({});
    render(<App />);
    expect(screen.getByText("Nonlyphony 管理後台")).toBeTruthy();
    expect(screen.getByLabelText("管理碼")).toBeTruthy();
  });

  it("管理碼錯誤 → 顯示失敗訊息", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn(async () =>
        new Response(JSON.stringify({ code: "invalid_admin_code", message: "x" }), {
          status: 403,
        }),
      ),
    );
    render(<App />);
    fireEvent.change(screen.getByLabelText("管理碼"), { target: { value: "wrong-code-123" } });
    fireEvent.click(screen.getByRole("button", { name: "登入" }));
    await waitFor(() => expect(screen.getByRole("alert").textContent).toContain("登入失敗"));
  });

  it("登入成功 → 進入四個分頁（預設句庫）", async () => {
    mockFetchByRoute({
      "/admin/auth/token": { access_token: "t", expires_in: 1, user_id: "u", is_guest: false },
      "/admin/phrasebook": [],
    });
    render(<App />);
    fireEvent.change(screen.getByLabelText("管理碼"), { target: { value: "correct-code-1" } });
    fireEvent.click(screen.getByRole("button", { name: "登入" }));
    await waitFor(() => expect(screen.getByRole("button", { name: "混淆規則" })).toBeTruthy());
    expect(screen.getByRole("button", { name: "回報審核" })).toBeTruthy();
    expect(screen.getByRole("button", { name: "用量與模型" })).toBeTruthy();
    await waitFor(() => expect(screen.getByText("Nonlyphony 管理後台")).toBeTruthy());
  });

  it("語言切換 → 標題與分頁改為英文", async () => {
    mockFetchByRoute({
      "/admin/auth/token": { access_token: "t", expires_in: 1, user_id: "u", is_guest: false },
      "/admin/phrasebook": [],
    });
    render(<App />);
    fireEvent.change(screen.getByLabelText("管理碼"), { target: { value: "correct-code-1" } });
    fireEvent.click(screen.getByRole("button", { name: "登入" }));
    await waitFor(() => expect(screen.getByRole("button", { name: "混淆規則" })).toBeTruthy());
    fireEvent.change(screen.getByLabelText("language"), { target: { value: "en" } });
    await waitFor(() => expect(screen.getByText("Nonlyphony Admin")).toBeTruthy());
    expect(screen.getByRole("button", { name: "Phrasebook" })).toBeTruthy();
  });

  it("登出 → 回到登入畫面並清掉 Token", async () => {
    mockFetchByRoute({
      "/admin/auth/token": { access_token: "t", expires_in: 1, user_id: "u", is_guest: false },
      "/admin/phrasebook": [],
    });
    render(<App />);
    fireEvent.change(screen.getByLabelText("管理碼"), { target: { value: "correct-code-1" } });
    fireEvent.click(screen.getByRole("button", { name: "登入" }));
    await waitFor(() => expect(screen.getByRole("button", { name: "登出" })).toBeTruthy());
    fireEvent.click(screen.getByRole("button", { name: "登出" }));
    await waitFor(() => expect(screen.getByLabelText("管理碼")).toBeTruthy());
    expect(localStorage.getItem("nonlyphony_admin_token")).toBeNull();
  });
});
