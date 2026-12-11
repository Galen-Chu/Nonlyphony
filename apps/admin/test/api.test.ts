// API 客戶端：登入、Token 傳遞與錯誤處理
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError, adminApi, getToken, setToken } from "../src/api";

function mockFetch(handler: (url: string, init?: RequestInit) => { status: number; body: unknown }) {
  const fetchMock = vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = String(input);
    const { status, body } = handler(url, init);
    return new Response(JSON.stringify(body), {
      status,
      headers: { "Content-Type": "application/json" },
    });
  });
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
}

describe("adminApi", () => {
  beforeEach(() => {
    localStorage.clear();
  });
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("login 成功後保存 Token", async () => {
    const fetchMock = mockFetch((url) => {
      if (url.endsWith("/admin/auth/token")) {
        return {
          status: 200,
          body: { access_token: "tok-123", expires_in: 99, user_id: "u1", is_guest: false },
        };
      }
      return { status: 404, body: {} };
    });
    const resp = await adminApi.login("super-secret-code");
    expect(resp.access_token).toBe("tok-123");
    expect(getToken()).toBe("tok-123");
    expect(fetchMock).toHaveBeenCalledOnce();
  });

  it("login 失敗（403）拋 ApiError 且不保存 Token", async () => {
    mockFetch(() => ({ status: 403, body: { code: "invalid_admin_code", message: "x" } }));
    await expect(adminApi.login("wrong-code-xx")).rejects.toBeInstanceOf(ApiError);
    expect(getToken()).toBeNull();
  });

  it("後續請求帶 Authorization 標頭", async () => {
    setToken("tok-abc");
    const calls: Record<string, string>[] = [];
    mockFetch((_url: string, init?: RequestInit) => {
      calls.push(JSON.parse(JSON.stringify(init?.headers ?? {})));
      return { status: 200, body: [] };
    });
    await adminApi.listRules();
    expect(calls[0].Authorization).toBe("Bearer tok-abc");
  });

  it("setToken(null) 清除 Token", () => {
    setToken("x");
    setToken(null);
    expect(getToken()).toBeNull();
  });
});
