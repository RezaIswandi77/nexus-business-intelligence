create or replace function public.mark_workspace_invitation_accepted()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_invitation public.workspace_invitations%rowtype;
begin
  if new.email_confirmed_at is not null and old.email_confirmed_at is null then
    select * into v_invitation
      from public.workspace_invitations
     where auth_user_id = new.id
       and lower(email) = lower(new.email)
       and status = 'pending'
     order by created_at desc
     limit 1
     for update;

    if found and v_invitation.expires_at > now() then
      insert into public.memberships (organization_id, user_id, role)
      select v_invitation.organization_id, new.id, v_invitation.role
       where not exists (
         select 1 from public.memberships
          where organization_id = v_invitation.organization_id
            and user_id = new.id
       );
      update public.workspace_invitations
         set status = 'accepted', accepted_at = now()
       where id = v_invitation.id;
    elsif found then
      update public.workspace_invitations
         set status = 'expired'
       where id = v_invitation.id;
    end if;
  end if;
  return new;
end;
$$;
drop trigger if exists on_auth_user_confirmed_workspace_invitation on auth.users;
create trigger on_auth_user_confirmed_workspace_invitation
after update of email_confirmed_at on auth.users
for each row execute function public.mark_workspace_invitation_accepted();
revoke all on function public.mark_workspace_invitation_accepted() from public, anon, authenticated;