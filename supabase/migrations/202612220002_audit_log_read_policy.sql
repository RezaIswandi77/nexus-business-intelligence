-- Restrict audit history to workspace owners and admins.
drop policy if exists "admins read audit logs" on public.audit_logs;
drop policy if exists "Owners and admins can read audit logs" on public.audit_logs;
create policy "Owners and admins can read audit logs"
on public.audit_logs
for select
to authenticated
using (private.has_org_role(organization_id, array['owner','admin']::public.member_role[]));
