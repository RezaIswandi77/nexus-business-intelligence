import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return Response.json({ error: "Method not allowed." }, { status: 405, headers: corsHeaders });
  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const authorization = req.headers.get("Authorization");
    if (!authorization) return Response.json({ error: "Authentication required." }, { status: 401, headers: corsHeaders });
    const userClient = createClient(supabaseUrl, anonKey, { global: { headers: { Authorization: authorization } } });
    const { data: authData, error: authError } = await userClient.auth.getUser();
    if (authError || !authData.user) return Response.json({ error: "Invalid session." }, { status: 401, headers: corsHeaders });
    const body = await req.json();
    const organizationId = String(body.organization_id ?? "");
    const email = String(body.email ?? "").trim().toLowerCase();
    const role = String(body.role ?? "sales");
    if (!organizationId || !/^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$/.test(email)) return Response.json({ error: "A valid email and workspace are required." }, { status: 400, headers: corsHeaders });
    if (!["admin", "manager", "sales", "viewer"].includes(role)) return Response.json({ error: "Unsupported role." }, { status: 400, headers: corsHeaders });
    const admin = createClient(supabaseUrl, serviceKey, { auth: { autoRefreshToken: false, persistSession: false } });
    const { data: actorMembership, error: membershipError } = await admin.from("memberships").select("role").eq("organization_id", organizationId).eq("user_id", authData.user.id).maybeSingle();
    if (membershipError || !actorMembership || !["owner", "admin"].includes(actorMembership.role)) return Response.json({ error: "Only workspace owners and admins can invite members." }, { status: 403, headers: corsHeaders });
    if (actorMembership.role === "admin" && role === "admin") return Response.json({ error: "Admins cannot invite another admin." }, { status: 403, headers: corsHeaders });
    const { data: existing, error: existingError } = await admin.from("workspace_invitations").select("id").eq("organization_id", organizationId).eq("email", email).eq("status", "pending").maybeSingle();
    if (existingError) throw existingError;
    if (existing) return Response.json({ error: "An active invitation already exists for this email." }, { status: 409, headers: corsHeaders });
    const { data: invitation, error: insertError } = await admin.from("workspace_invitations").insert({ organization_id: organizationId, email, role, invited_by: authData.user.id }).select("id, expires_at").single();
    if (insertError) throw insertError;
    const appUrl = Deno.env.get("APP_URL") ?? "https://nexus-business-intelligence-weld.vercel.app";
    const { data: inviteData, error: inviteError } = await admin.auth.admin.inviteUserByEmail(email, { redirectTo: appUrl + "/auth/callback", data: { workspace_invitation_id: invitation.id, organization_id: organizationId, workspace_role: role } });
    if (inviteError || !inviteData.user) {
      await admin.from("workspace_invitations").update({ status: "revoked" }).eq("id", invitation.id);
      return Response.json({ error: inviteError?.message ?? "Could not send invitation email." }, { status: 400, headers: corsHeaders });
    }
    const { error: memberInsertError } = await admin.from("memberships").insert({ organization_id: organizationId, user_id: inviteData.user.id, role });
    if (memberInsertError) {
      await admin.from("workspace_invitations").update({ status: "revoked" }).eq("id", invitation.id);
      return Response.json({ error: "Invitation email was sent, but workspace access could not be assigned. Contact an owner." }, { status: 500, headers: corsHeaders });
    }
    await admin.from("workspace_invitations").update({ auth_user_id: inviteData.user.id }).eq("id", invitation.id);
    return Response.json({ success: true, expires_at: invitation.expires_at }, { headers: corsHeaders });
  } catch (error) {
    return Response.json({ error: error instanceof Error ? error.message : "Unexpected invitation error." }, { status: 500, headers: corsHeaders });
  }
});