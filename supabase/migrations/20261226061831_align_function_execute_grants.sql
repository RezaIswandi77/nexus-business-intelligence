-- Align function execution grants on clean installs with the secured live project.
-- RPC wrappers and RLS helpers are available only to authenticated users (and
-- service_role where required). Trigger functions are not directly executable
-- by API roles.

revoke all on function private.accept_workspace_invitation(uuid) from public, anon, authenticated, service_role;
grant execute on function private.accept_workspace_invitation(uuid) to authenticated;

revoke all on function private.capture_nexus_audit_log() from public, anon, authenticated, service_role;

revoke all on function private.has_org_role(uuid, public.member_role[]) from public, anon, authenticated, service_role;
grant execute on function private.has_org_role(uuid, public.member_role[]) to authenticated;

revoke all on function private.is_org_member(uuid) from public, anon, authenticated, service_role;
grant execute on function private.is_org_member(uuid) to authenticated;

revoke all on function private.manage_workspace_member(uuid, text, public.member_role) from public, anon, authenticated, service_role;
grant execute on function private.manage_workspace_member(uuid, text, public.member_role) to authenticated;

revoke all on function public.accept_workspace_invitation(uuid) from public, anon, authenticated, service_role;
grant execute on function public.accept_workspace_invitation(uuid) to authenticated, service_role;

revoke all on function public.bootstrap_organization_owner() from public, anon, authenticated, service_role;
grant execute on function public.bootstrap_organization_owner() to service_role;

revoke all on function public.capture_org_audit_event() from public, anon, authenticated, service_role;
grant execute on function public.capture_org_audit_event() to service_role;

revoke all on function public.handle_new_user_profile() from public, anon, authenticated, service_role;
grant execute on function public.handle_new_user_profile() to service_role;

revoke all on function public.manage_workspace_member(uuid, text, public.member_role) from public, anon, authenticated, service_role;
grant execute on function public.manage_workspace_member(uuid, text, public.member_role) to authenticated, service_role;

revoke all on function public.mark_workspace_invitation_accepted() from public, anon, authenticated, service_role;
grant execute on function public.mark_workspace_invitation_accepted() to service_role;

revoke all on function public.set_updated_at() from public, anon, authenticated, service_role;

grant usage on schema private to authenticated;
