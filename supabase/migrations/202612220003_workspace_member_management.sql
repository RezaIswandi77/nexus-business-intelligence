-- Secure owner/admin management of existing workspace memberships.
create or replace function public.manage_workspace_member(
  p_membership_id uuid,
  p_action text,
  p_role public.member_role default null
)
returns void
language plpgsql
security definer
set search_path = public, private, pg_temp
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

  select organization_id, user_id, role
    into v_org_id, v_target_user, v_target_role
  from public.memberships
  where id = p_membership_id
  for update;

  if not found then
    raise exception 'Membership not found';
  end if;

  select role into v_actor_role
  from public.memberships
  where organization_id = v_org_id and user_id = v_actor;

  if v_actor_role is null or v_actor_role not in ('owner', 'admin') then
    raise exception 'Only workspace owners and admins can manage members' using errcode = '42501';
  end if;

  if v_target_role = 'owner' then
    raise exception 'The owner membership cannot be changed or removed';
  end if;

  if v_actor_role = 'admin' and v_target_role = 'admin' then
    raise exception 'Admins cannot manage other admins' using errcode = '42501';
  end if;

  if v_target_user = v_actor then
    raise exception 'You cannot change or remove your own membership';
  end if;

  if p_action = 'role' then
    if p_role is null or p_role not in ('admin', 'manager', 'sales', 'viewer') then
      raise exception 'Invalid target role';
    end if;
    if v_actor_role = 'admin' and p_role = 'admin' then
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

revoke all on function public.manage_workspace_member(uuid, text, public.member_role) from public;
grant execute on function public.manage_workspace_member(uuid, text, public.member_role) to authenticated;
