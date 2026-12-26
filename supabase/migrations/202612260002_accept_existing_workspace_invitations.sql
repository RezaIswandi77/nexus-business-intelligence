create or replace function private.accept_workspace_invitation(p_invitation_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_user_email text;
  v_invitation public.workspace_invitations%rowtype;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select pg_catalog.lower(u.email) into v_user_email
  from auth.users as u where u.id = v_user_id;

  select * into v_invitation
  from public.workspace_invitations as wi
  where wi.id = p_invitation_id
  for update;

  if not found then raise exception 'Invitation not found'; end if;

  if v_invitation.status = 'accepted' then
    if exists (
      select 1 from public.memberships as m
      where m.organization_id = v_invitation.organization_id and m.user_id = v_user_id
    ) then return; end if;
    raise exception 'Invitation has already been accepted';
  end if;

  if v_invitation.status <> 'pending' then
    raise exception 'Invitation is no longer active';
  end if;

  if v_invitation.expires_at <= pg_catalog.now() then
    update public.workspace_invitations set status = 'expired' where id = p_invitation_id;
    raise exception 'Invitation has expired';
  end if;

  if v_user_email is null or v_user_email <> pg_catalog.lower(v_invitation.email) then
    raise exception 'This invitation belongs to a different email address' using errcode = '42501';
  end if;

  insert into public.memberships (organization_id, user_id, role)
  values (v_invitation.organization_id, v_user_id, v_invitation.role)
  on conflict (organization_id, user_id) do nothing;

  update public.workspace_invitations
    set auth_user_id = v_user_id, status = 'accepted', accepted_at = pg_catalog.now()
  where id = p_invitation_id;
end;
$$;

revoke all on function private.accept_workspace_invitation(uuid) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.accept_workspace_invitation(uuid) to authenticated;

create or replace function public.accept_workspace_invitation(p_invitation_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.accept_workspace_invitation(p_invitation_id);
$$;

revoke all on function public.accept_workspace_invitation(uuid) from public, anon;
grant execute on function public.accept_workspace_invitation(uuid) to authenticated;
