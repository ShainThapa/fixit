// send-push: delivers one Fixit notification to all of a user's devices via
// Firebase Cloud Messaging (HTTP v1 API).
//
// Called by the `notifications_push` database trigger (see migration
// 20261125000014_push.sql) with the new notification row. Not meant for apps:
// requests must carry the shared secret in `x-push-secret`.
//
// Secrets (supabase/functions/.env locally, `supabase secrets set` hosted):
//   FIREBASE_SERVICE_ACCOUNT  the service-account JSON from Firebase console
//                             (Project settings → Service accounts → Generate key)
//   PUSH_WEBHOOK_SECRET       any long random string; the same value goes in
//                             private.push_settings.secret
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by Supabase.

import { createClient } from "npm:@supabase/supabase-js@2.49.4";

interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
  token_uri?: string;
}

interface PushRequest {
  notification_id: number;
  user_id: string;
  kind: string;
  title: string;
  body: string;
  data?: Record<string, unknown>;
}

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

// ---------------------------------------------------------------- OAuth ------

let cachedToken: { value: string; expiresAt: number } | null = null;

const b64url = (bytes: Uint8Array) =>
  btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");

const b64urlJson = (value: unknown) => b64url(new TextEncoder().encode(JSON.stringify(value)));

async function importPrivateKey(pem: string): Promise<CryptoKey> {
  const body = pem.replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "").replace(/\s+/g, "");
  const der = Uint8Array.from(atob(body), (c) => c.charCodeAt(0));
  return await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
}

/** A short-lived Google access token for FCM, cached until near expiry. */
async function accessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (cachedToken && cachedToken.expiresAt - 60 > now) return cachedToken.value;

  const tokenUri = sa.token_uri ?? "https://oauth2.googleapis.com/token";
  const unsigned = `${b64urlJson({ alg: "RS256", typ: "JWT" })}.${
    b64urlJson({
      iss: sa.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: tokenUri,
      iat: now,
      exp: now + 3600,
    })
  }`;
  const key = await importPrivateKey(sa.private_key);
  const signature = new Uint8Array(
    await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(unsigned)),
  );

  const res = await fetch(tokenUri, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${unsigned}.${b64url(signature)}`,
    }),
  });
  if (!res.ok) throw new Error(`Google token request failed: ${res.status} ${await res.text()}`);
  const { access_token, expires_in } = await res.json();
  cachedToken = { value: access_token, expiresAt: now + Number(expires_in ?? 3600) };
  return access_token;
}

// ---------------------------------------------------------------- FCM --------

/** FCM data values must all be strings. */
function stringData(req: PushRequest): Record<string, string> {
  const out: Record<string, string> = {
    notification_id: String(req.notification_id),
    kind: req.kind,
  };
  for (const [k, v] of Object.entries(req.data ?? {})) {
    if (v === null || v === undefined) continue;
    out[k] = typeof v === "string" ? v : JSON.stringify(v);
  }
  return out;
}

/** Sends to one device. Returns "sent", "gone" (token no longer valid) or "failed". */
async function sendOne(
  sa: ServiceAccount,
  token: string,
  req: PushRequest,
): Promise<"sent" | "gone" | "failed"> {
  const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${await accessToken(sa)}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      message: {
        token,
        notification: { title: req.title, body: req.body },
        data: stringData(req),
        android: { priority: "high" },
        apns: { payload: { aps: { sound: "default" } } },
      },
    }),
  });
  if (res.ok) return "sent";
  const text = await res.text();
  // UNREGISTERED: app uninstalled or token rotated. INVALID_ARGUMENT on the
  // token: malformed. Either way the token will never work again.
  if (res.status === 404 || text.includes("UNREGISTERED") || text.includes("registration token is not a valid")) {
    return "gone";
  }
  console.error(`FCM send failed (${res.status}): ${text}`);
  return "failed";
}

// ---------------------------------------------------------------- handler ----

Deno.serve(async (request) => {
  if (request.method !== "POST") return json(405, { error: "POST only" });

  const secret = Deno.env.get("PUSH_WEBHOOK_SECRET");
  if (!secret || request.headers.get("x-push-secret") !== secret) {
    return json(401, { error: "bad secret" });
  }

  const rawSa = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (!rawSa) return json(500, { error: "FIREBASE_SERVICE_ACCOUNT is not set" });
  const sa = JSON.parse(rawSa) as ServiceAccount;

  const req = (await request.json()) as PushRequest;
  if (!req?.user_id || !req.title) return json(400, { error: "user_id and title are required" });

  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false },
  });
  const { data: rows, error } = await db.from("push_tokens").select("token").eq("user_id", req.user_id);
  if (error) return json(500, { error: error.message });

  const results = await Promise.all((rows ?? []).map((r) => sendOne(sa, r.token, req)));
  const gone = (rows ?? []).filter((_, i) => results[i] === "gone").map((r) => r.token);
  if (gone.length > 0) await db.from("push_tokens").delete().in("token", gone);

  return json(200, {
    sent: results.filter((r) => r === "sent").length,
    removed: gone.length,
    failed: results.filter((r) => r === "failed").length,
  });
});
