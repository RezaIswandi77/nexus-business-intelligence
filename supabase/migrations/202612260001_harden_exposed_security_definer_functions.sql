-- Move privileged trigger logic out of the exposed public schema and
-- make the public member-management RPC an invoker-only wrapper.

create or replace function private.capture_nexus_audit_log()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_org_id uuid;
  v_entity_id uuid;
  v_before jsonb;
  v_after jsonb;
begin
  if tg_op = 'DELETE' then
    v_org_id := old.organization_id;
    v_entity_id := old.id;
    v_before := pg_catalog.to_jsonb(old);
    v_after := null;
  elsif tg_op = 'INSERT' then
    v_org_id := new.organization_id;
    v_entity_id := new.id;
    v_before := null;
    v_after := pg_catalog.to_jsonb(new);
  else
    v_org_id := new.organization_id;
    v_entity_id := new.id;
    v_before := pg_catalog.to_jsonb(old);
    v_after := pg_catalog.to_jsonb(new);
  end if;

  insert into public.audit_logs (
    organization_id, actor_id, action, entity_type, entity_id, before_data, after_data
  )
  values (
    v_org_id, auth.uid(), pg_catalog.lower(tg_op), tg_table_name, v_entity_id, v_before, v_after
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;

revoke all on function private.capture_nexus_audit_log() from public, anon, authenticated;

drop trigger if exists audit_leads_changes on public.leads;
drop trigger if exists audit_deals_changes on public.deals;
drop trigger if exists audit_customers_changes on public.customers;

create trigger audit_leads_changes
after insert or update or delete on public.leads
for each row execute function private.capture_nexus_audit_log();

create trigger audit_deals_changes
after insert or update or delete on public.deals
for each row execute function private.capture_nexus_audit_log();

create trigger audit_customers_changes
after insert or update or delete on public.customers
for each row execute function private.capture_nexus_audit_log();

drop function if exists public.capture_nexus_audit_log();

create or replace function private.manage_workspace_member(
  p_membership_id uuid,
  p_action text,
  p_role public.member_role default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_org_id uuid;
  v_target_user uuid;
  v_target_role public.member_role;
  v_actor_role public.member_role;
begin
  if v_actor is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select m.organization_id, m.user_id, m.role
    into v_org_id, v_target_user, v_target_role
  from public.memberships as m
  where m.id = p_membership_id
  for update;

  if not found then raise exception 'Membership not found'; end if;

  select m.role into v_actor_role
  from public.memberships as m
  where m.organization_id = v_org_id and m.user_id = v_actor;

  if v_actor_role is null or v_actor_role not in ('owner'::public.member_role, 'admin'::public.member_role) then
    raise exception 'Only workspace owners and admins can manage members' using errcode = '42501';
  end if;
  if v_target_role = 'owner'::public.member_role then
    raise exception 'The owner membership cannot be changed or removed';
  end if;
  if v_actor_role = 'admin'::public.member_role and v_target_role = 'admin'::public.member_role then
    raise exception 'Admins cannot manage other admins' using errcode = '42501';
  end if;
  if v_target_user = v_actor then
    raise exception 'You cannot change or remove your own membership';
  end if;

  if p_action = 'role' then
    if p_role is null or p_role not in (
      'admin'::public.member_role, 'manager'::public.member_role,
      'sales'::public.member_role, 'viewer'::public.member_role
    ) then raise exception 'Invalid target role'; end if;
    if v_actor_role = 'admin'::public.member_role and p_role = 'admin'::public.member_role then
      raise exception 'Only owners can promote a member to admin' using errcode = '42501';
    end if;
    update public.memberships set role = p_role where id = p_membership_id;
  elsif p_action = 'remove' then
    delete from public.memberships where id = p_membership_id;
  else
    raise exception 'Unsupported member action';
  end if;
end;
$$;

revoke all on function private.manage_workspace_member(uuid, text, public.member_role) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.manage_workspace_member(uuid, text, public.member_role) to authenticated;

create or replace function public.manage_workspace_member(
  p_membership_id uuid,
  p_action text,
  p_role public.member_role default null
)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.manage_workspace_member(p_membership_id, p_action, p_role);
$$;

revoke all on function public.manage_workspace_member(uuid, text, public.member_role) from public, anon;
grant execute on function public.manage_workspace_member(uuid, text, public.member_role) to authenticated;
