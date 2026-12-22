create table if not exists public.workspace_invitations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  email text not null,
  role public.member_role not null default 'sales',
  invited_by uuid not null references auth.users(id) on delete restrict,
  auth_user_id uuid references auth.users(id) on delete set null,
  status text not null default 'pending' check (status in ('pending','accepted','revoked','expired')),
  expires_at timestamptz not null default (now() + interval '7 days'),
  accepted_at timestamptz,
  created_at timestamptz not null default now(),
  constraint workspace_invitations_email_lower check (email = lower(email))
);
create unique index if not exists workspace_invitations_pending_email_org_idx
  on public.workspace_invitations (organization_id, email) where status = 'pending';
create index if not exists workspace_invitations_org_created_idx
  on public.workspace_invitations (organization_id, created_at desc);
alter table public.workspace_invitations enable row level security;
drop policy if exists "workspace invitations owner admin read" on public.workspace_invitations;
create policy "workspace invitations owner admin read"
  on public.workspace_invitations for select to authenticated
  using (private.has_org_role(organization_id, array['owner','admin']::public.member_role[]));
revoke all on public.workspace_invitations from anon, authenticated;
grant select on public.workspace_invitations to authenticated;

create or replace function public.mark_workspace_invitation_accepted()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.email_confirmed_at is not null and old.email_confirmed_at is null then
    update public.workspace_invitations
       set status = 'accepted', accepted_at = now()
     where auth_user_id = new.id
       and status = 'pending'
       and expires_at > now();
  end if;
  return new;
end;
$$;
drop trigger if exists on_auth_user_confirmed_workspace_invitation on auth.users;
create trigger on_auth_user_confirmed_workspace_invitation
after update of email_confirmed_at on auth.users
for each row execute function public.mark_workspace_invitation_accepted();
revoke all on function public.mark_workspace_invitation_accepted() from public, anon, authenticated;