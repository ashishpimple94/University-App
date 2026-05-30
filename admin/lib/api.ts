const BASE = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:3001/api";

function token(): string {
  if (typeof document === "undefined") return "";
  const match = document.cookie.match(/(?:^|;\s*)admin_token=([^;]*)/);
  return match ? decodeURIComponent(match[1]) : "";
}

function headers(extra?: Record<string, string>): Record<string, string> {
  const t = token();
  return {
    "Content-Type": "application/json",
    ...(t ? { Authorization: `Bearer ${t}` } : {}),
    ...extra,
  };
}

async function parse(res: Response) {
  const json = await res.json();
  if (!res.ok) throw new Error(json.error ?? `HTTP ${res.status}`);
  return json;
}

export const api = {
  get: (path: string) =>
    fetch(`${BASE}${path}`, { headers: headers() }).then(parse),

  post: (path: string, body?: unknown) =>
    fetch(`${BASE}${path}`, {
      method: "POST",
      headers: headers(),
      body: body !== undefined ? JSON.stringify(body) : undefined,
    }).then(parse),

  postForm: (path: string, form: FormData) => {
    const t = token();
    return fetch(`${BASE}${path}`, {
      method: "POST",
      headers: t ? { Authorization: `Bearer ${t}` } : {},
      body: form,
    }).then(parse);
  },

  postText: (path: string, text: string) =>
    fetch(`${BASE}${path}`, {
      method: "POST",
      headers: { ...headers(), "Content-Type": "text/csv" },
      body: text,
    }).then(parse),

  patch: (path: string, body?: unknown) =>
    fetch(`${BASE}${path}`, {
      method: "PATCH",
      headers: headers(),
      body: body !== undefined ? JSON.stringify(body) : undefined,
    }).then(parse),

  del: (path: string) =>
    fetch(`${BASE}${path}`, {
      method: "DELETE",
      headers: headers(),
    }).then(parse),
};

export function saveToken(t: string) {
  document.cookie = `admin_token=${encodeURIComponent(t)}; path=/; max-age=${7 * 86400}`;
}

export function clearToken() {
  document.cookie = "admin_token=; path=/; max-age=0";
}
