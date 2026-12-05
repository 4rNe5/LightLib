// Links another device (the e-ink reader, eink/) to the owner's account
// without signing in there.
//
//   POST {action: "issue"}  with the signed-in user's token
//     -> {code: "ABCD-EFGH", expires_at}  (ten minutes, one use)
//   POST {action: "redeem", code}  from the other device
//     -> {access_token, refresh_token, expires_in, user: {id, email}}
//
// Redeeming makes a magic-link token for the code's account and verifies
// it at once: the other device gets a session of its own, with its own
// refresh token, and the device that asked keeps its session. Only
// owners (public.owners) get a code. A code is kept as its SHA-256 only;
// wrong codes are counted and, past ten in fifteen minutes, every redeem
// is refused for a while. Deployed with verify_jwt off: the issue call
// checks the user's token itself, the redeem call has none.

const url = Deno.env.get("SUPABASE_URL")!;

function key(json: string, legacy: string): string {
  try {
    const keys = JSON.parse(Deno.env.get(json) ?? "{}");
    if (keys["default"]) return keys["default"];
  } catch (_) { /* the legacy one below */ }
  return Deno.env.get(legacy) ?? "";
}

const secret = key("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY");
const publishable = key("SUPABASE_PUBLISHABLE_KEYS", "SUPABASE_ANON_KEY");

// A legacy key is a JWT and goes in Authorization too; a new one may not.
const asAdmin = (headers: Record<string, string> = {}) => ({
  ...headers,
  apikey: secret,
  ...(secret.startsWith("sb_") ? {} : { Authorization: `Bearer ${secret}` }),
});

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const answer = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });

// No 0/O, 1/I/L: read off one screen and typed on another.
const alphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
const codeLength = 8;
const lifetimeMs = 10 * 60 * 1000;
const failureWindowMs = 15 * 60 * 1000;
const failuresAllowed = 10;

function newCode(): string {
  const out: string[] = [];
  const limit = 256 - (256 % alphabet.length);
  while (out.length < codeLength) {
    const bytes = crypto.getRandomValues(new Uint8Array(codeLength * 2));
    for (const b of bytes) {
      if (b < limit && out.length < codeLength) {
        out.push(alphabet[b % alphabet.length]);
      }
    }
  }
  return out.join("");
}

const normalised = (code: string) =>
  code.toUpperCase().replace(/[^A-Z0-9]/g, "");

async function sha256(text: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(text),
  );
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

async function rest(path: string, init: RequestInit = {}) {
  return await fetch(`${url}/rest/v1/${path}`, {
    ...init,
    headers: asAdmin({
      "Content-Type": "application/json",
      ...(init.headers as Record<string, string> ?? {}),
    }),
  });
}

async function issue(req: Request): Promise<Response> {
  const token = (req.headers.get("Authorization") ?? "")
    .replace(/^Bearer\s+/i, "");
  if (!token) return answer(401, { error: "not_signed_in" });
  const who = await fetch(`${url}/auth/v1/user`, {
    headers: { apikey: publishable, Authorization: `Bearer ${token}` },
  });
  if (!who.ok) return answer(401, { error: "not_signed_in" });
  const user = await who.json();
  const email: string = user.email ?? "";
  if (!user.id || !email) return answer(401, { error: "not_signed_in" });

  // As private.is_owner() asks it: the token's email, exactly.
  const owners = await rest(
    `owners?select=email&email=eq.${encodeURIComponent(email)}`,
  );
  if (!owners.ok || (await owners.json()).length === 0) {
    return answer(403, { error: "not_owner" });
  }

  // One code at a time for an account; old ones of anyone go too.
  await rest(`device_links?user_id=eq.${user.id}`, { method: "DELETE" });
  await rest(`device_links?expires_at=lt.${new Date().toISOString()}`, {
    method: "DELETE",
  });

  const code = newCode();
  const expires = new Date(Date.now() + lifetimeMs).toISOString();
  const saved = await rest("device_links", {
    method: "POST",
    body: JSON.stringify({
      code_hash: await sha256(code),
      user_id: user.id,
      email,
      expires_at: expires,
    }),
  });
  if (!saved.ok) return answer(500, { error: "not_saved" });
  return answer(200, {
    code: `${code.slice(0, 4)}-${code.slice(4)}`,
    expires_at: expires,
  });
}

async function redeem(body: Record<string, unknown>): Promise<Response> {
  const since = new Date(Date.now() - failureWindowMs).toISOString();
  const failures = await rest(
    `device_link_failures?select=id&at=gt.${since}`,
    { headers: { Prefer: "count=exact", Range: "0-0" } },
  );
  const range = failures.headers.get("Content-Range") ?? "*/0";
  if (Number(range.split("/")[1] ?? 0) >= failuresAllowed) {
    return answer(429, { error: "too_many_attempts" });
  }

  const code = normalised(String(body.code ?? ""));
  const now = new Date().toISOString();
  // Taken in one step: a code that two devices give at once goes to one.
  const taken = code.length === codeLength
    ? await rest(
      `device_links?code_hash=eq.${await sha256(code)}&expires_at=gt.${now}`,
      { method: "DELETE", headers: { Prefer: "return=representation" } },
    )
    : null;
  const rows = taken?.ok ? await taken.json() : [];
  if (rows.length === 0) {
    await rest("device_link_failures", { method: "POST", body: "{}" });
    return answer(400, { error: "bad_code" });
  }
  const { email } = rows[0];

  const link = await fetch(`${url}/auth/v1/admin/generate_link`, {
    method: "POST",
    headers: asAdmin({ "Content-Type": "application/json" }),
    body: JSON.stringify({ type: "magiclink", email }),
  });
  if (!link.ok) return answer(502, { error: "no_link", status: link.status });
  const made = await link.json();
  const hash = made.hashed_token ?? made.properties?.hashed_token;
  if (!hash) return answer(502, { error: "no_link" });

  let session: Response | null = null;
  for (const type of ["magiclink", "email"]) {
    session = await fetch(`${url}/auth/v1/verify`, {
      method: "POST",
      headers: { apikey: publishable, "Content-Type": "application/json" },
      body: JSON.stringify({ type, token_hash: hash }),
    });
    if (session.ok) break;
  }
  if (!session?.ok) {
    return answer(502, { error: "no_session", status: session?.status });
  }
  const s = await session.json();
  return answer(200, {
    access_token: s.access_token,
    refresh_token: s.refresh_token,
    expires_in: s.expires_in,
    user: { id: s.user?.id, email: s.user?.email },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return answer(405, { error: "post_only" });
  let body: Record<string, unknown> = {};
  try {
    body = await req.json();
  } catch (_) {
    return answer(400, { error: "bad_body" });
  }
  try {
    if (body.action === "issue") return await issue(req);
    if (body.action === "redeem") return await redeem(body);
    return answer(400, { error: "bad_action" });
  } catch (e) {
    console.error("device-link", e instanceof Error ? e.message : e);
    return answer(500, { error: "failed" });
  }
});
