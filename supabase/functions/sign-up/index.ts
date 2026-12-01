// sign-up: creates an email + password account that is confirmed straight
// away, so no confirmation email is sent. Fixit doesn't verify email sign-ups
// (Google sign-in is verified by Google). The app signs in right after with
// the same email and password.
//
// Public (verify_jwt = false): it only creates accounts, like Supabase's own
// sign-up endpoint. SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by
// Supabase. The role (customer / professional) goes in the user metadata,
// where the on_auth_user_created trigger reads it to create the profile.

import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json(405, { error: "Use POST" });

  let body: { email?: unknown; password?: unknown; role?: unknown };
  try {
    body = await req.json();
  } catch {
    return json(400, { error: "Invalid request" });
  }
  const email = String(body.email ?? "").trim().toLowerCase();
  const password = String(body.password ?? "");
  const role = body.role === "professional" ? "professional" : "customer";

  if (email.length > 254 || !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
    return json(400, { error: "Enter a valid email address" });
  }
  if (password.length < 6 || password.length > 72) {
    return json(400, { error: "Use at least 6 characters" });
  }

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { error } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { role },
  });
  if (error) {
    const taken = /already|exists|registered/i.test(error.message);
    return json(taken ? 409 : 400, { error: taken ? "User already registered" : error.message });
  }
  return json(200, { ok: true });
});
