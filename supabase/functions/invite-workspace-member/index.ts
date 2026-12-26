import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const appUrl = (Deno.env.get("APP_URL") ?? "https://nexus-business-intelligence-weld.vercel.app").replace(/\/+$/, "");
const allowedOrigins = new Set([
  appUrl,
  "https://nexus-business-intelligence-weld.vercel.app",
  "http://localhost:3000",
  "http://127.0.0.1:3000",
]);

function corsHeaders(origin: string | null) {
  const allowedOrigin = origin && allowedOrigins.has(origin) ? origin : "null";
  return {
    "Access-Control-Allow-Origin": allowedOrigin,
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Vary": "Origin",
  };
}

function json(body: Record<string, unknown>, status: number, origin: string | null) {
  return Response.json(body, { status, headers: corsHeaders(origin) });
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("Origin");
  const headers = corsHeaders(origin);

  if (req.method === "OPTIONS") {
    if (headers["Access-Control-Allow-Origin"] === "null") {
      return new Response("Origin not allowed.", { status: 403, headers });
    }
    return new Response("ok", { headers });
  }
  if (req.method !== "POST") return json({ error: "Method not allowed." }, 405, origin);
  if (headers["Access-Control-Allow-Origin"] === "null") return json({ error: "Origin not allowed." }, 403, origin);

  try {
    const authorization = req.headers.get("Authorization");
    if (!authorization) return json({ error: "Authentication required." }, 401, origin);

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authorization } },
      auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false },
    });
    const { data: authData, error: authError } = await userClient.auth.getUser();
    if (authError || !authData.user) return json({ error: "Invalid session." }, 401, origin);

    const body = await req.json().catch(() => null);
    if (!body || typeof body !== "object") return json({ error: "A valid JSON body is required." }, 400, origin);

    const organizationId = String(body.organization_id ?? "").trim();
    const email = String(body.email ?? "").trim().toLowerCase();
    const role = String(body.role ?? "sales");
    if (!organizationId || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return json({ error: "A valid email and workspace are required." }, 400, origin);
    }
    if (!["admin", "manager", "sales", "viewer"].includes(role)) {
      return json({ error: "Unsupported role." }, 400, origin);
    }
    if (email === (authData.user.email ?? "").toLowerCase()) {
      return json({ error: "You cannot invite your own account." }, 400, origin);
    }

    const admin = createClient(supabaseUrl, serviceKey, {
      auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false },
    });
    const { data: actorMembership, error: membershipError } = await admin
      .from("memberships")
      .select("role")
      .eq("organization_id", organizationId)
      .eq("user_id", authData.user.id)
      .maybeSingle();

    if (membershipError || !actorMembership || !["owner", "admin"].includes(actorMembership.role)) {
      return json({ error: "Only workspace owners and admins can invite members." }, 403, origin);
    }
    if (actorMembership.role === "admin" && role === "admin") {
      return json({ error: "Admins cannot invite another admin." }, 403, origin);
    }

    const { data: existingInvitation, error: existingInvitationError } = await admin
      .from("workspace_invitations")
      .select("id")
      .eq("organization_id", organizationId)
      .eq("email", email)
      .eq("status", "pending")
      .maybeSingle();
    if (existingInvitationError) throw existingInvitationError;
    if (existingInvitation) return json({ error: "An active invitation already exists for this email." }, 409, origin);

    let existingUser: { id: string; email_confirmed_at?: string | null } | null = null;
    for (let page = 1; page <= 20; page += 1) {
      const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 1000 });
      if (error) throw error;
      const users = data.users ?? [];
      existingUser = users.find((candidate) => candidate.email?.toLowerCase() === email) ?? null;
      if (existingUser || users.length < 1000) break;
    }

    const { data: invitation, error: insertError } = await admin
      .from("workspace_invitations")
      .insert({
        organization_id: organizationId,
        email,
        role,
        invited_by: authData.user.id,
        auth_user_id: existingUser?.id ?? null,
      })
      .select("id, expires_at")
      .single();
    if (insertError) throw insertError;

    const inviteRedirect = `${appUrl}/auth/callback?next=${encodeURIComponent(`/invite?invitation=${invitation.id}`)}`;
    const publicClient = createClient(supabaseUrl, anonKey, {
      auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false },
    });

    let sendError: { message: string } | null = null;
    if (existingUser?.email_confirmed_at) {
      const { error } = await publicClient.auth.signInWithOtp({
        email,
        options: { shouldCreateUser: false, emailRedirectTo: inviteRedirect },
      });
      sendError = error;
    } else if (existingUser) {
      const { error } = await publicClient.auth.resend({
        type: "signup",
        email,
        options: { emailRedirectTo: inviteRedirect },
      });
      sendError = error;
    } else {
      const { data, error } = await admin.auth.admin.inviteUserByEmail(email, {
        redirectTo: inviteRedirect,
        data: { workspace_invitation_id: invitation.id },
      });
      sendError = error;
      if (!error && data.user) {
        const { error: linkError } = await admin
          .from("workspace_invitations")
          .update({ auth_user_id: data.user.id })
          .eq("id", invitation.id);
        if (linkError) throw linkError;
      }
    }

    if (sendError) {
      await admin.from("workspace_invitations").update({ status: "revoked" }).eq("id", invitation.id);
      return json({ error: sendError.message }, 400, origin);
    }

    return json({
      success: true,
      expires_at: invitation.expires_at,
      delivery: existingUser?.email_confirmed_at ? "magic_link" : "confirmation",
    }, 200, origin);
  } catch (error) {
    return json({ error: error instanceof Error ? error.message : "Unexpected invitation error." }, 500, origin);
  }
});
