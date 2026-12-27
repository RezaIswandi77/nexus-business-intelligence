-- Nexus Agency — live schema snapshot

-- Generated from the connected Supabase project on 2026-12-26.

-- Reference snapshot through live migration 20261227002527; not a replacement for the executable migration chain.
-- Project-delivery and template DDL is appended from the corresponding committed forward migrations.

-- Assumes Supabase platform schemas, roles, and auth.users already exist.

create schema if not exists private;

create schema if not exists extensions;

create extension if not exists pgtap with schema extensions;

create type public.member_role as enum ('owner', 'admin', 'manager', 'sales', 'viewer');

create table public.activities (id uuid default gen_random_uuid() not null, organization_id uuid not null, deal_id uuid, lead_id uuid, customer_id uuid, type text not null, title text not null, description text, due_at timestamp with time zone, completed_at timestamp with time zone, created_by uuid default auth.uid() not null, created_at timestamp with time zone default now() not null);

create table public.audit_logs (id bigint generated always as identity not null, organization_id uuid not null, actor_id uuid, action text not null, entity_type text not null, entity_id uuid, before_data jsonb, after_data jsonb, created_at timestamp with time zone default now() not null);

create table public.customers (id uuid default gen_random_uuid() not null, organization_id uuid not null, name text not null, email text, phone text, company text, status text default 'active'::text not null, notes text, created_by uuid default auth.uid() not null, created_at timestamp with time zone default now() not null, updated_at timestamp with time zone default now() not null);

create table public.deals (id uuid default gen_random_uuid() not null, organization_id uuid not null, customer_id uuid, lead_id uuid, title text not null, value numeric(14,2) default 0 not null, stage text default 'qualification'::text not null, probability integer default 20 not null, expected_close_date date, owner_id uuid, created_by uuid default auth.uid() not null, created_at timestamp with time zone default now() not null, updated_at timestamp with time zone default now() not null);

create table public.leads (id uuid default gen_random_uuid() not null, organization_id uuid not null, customer_id uuid, name text not null, email text, phone text, company text, source text default 'website'::text not null, status text default 'new'::text not null, estimated_value numeric(14,2) default 0 not null, assigned_to uuid, created_by uuid default auth.uid() not null, created_at timestamp with time zone default now() not null, updated_at timestamp with time zone default now() not null);

create table public.memberships (id uuid default gen_random_uuid() not null, organization_id uuid not null, user_id uuid not null, role member_role default 'sales'::member_role not null, created_at timestamp with time zone default now() not null);

create table public.organizations (id uuid default gen_random_uuid() not null, name text not null, slug text not null, created_by uuid not null, created_at timestamp with time zone default now() not null, updated_at timestamp with time zone default now() not null);

create table public.profiles (id uuid not null, full_name text, avatar_url text, created_at timestamp with time zone default now() not null, updated_at timestamp with time zone default now() not null);

create table public.sales_targets (id uuid default gen_random_uuid() not null, organization_id uuid not null, user_id uuid, period_start date not null, period_end date not null, target_amount numeric(14,2) not null, created_at timestamp with time zone default now() not null);

create table public.workspace_invitations (id uuid default gen_random_uuid() not null, organization_id uuid not null, email text not null, role member_role default 'sales'::member_role not null, invited_by uuid not null, auth_user_id uuid, status text default 'pending'::text not null, expires_at timestamp with time zone default (now() + '7 days'::interval) not null, accepted_at timestamp with time zone, created_at timestamp with time zone default now() not null);

CREATE INDEX idx_activities_created_by ON public.activities USING btree (created_by);

CREATE INDEX idx_activities_customer_org ON public.activities USING btree (customer_id, organization_id);

CREATE INDEX idx_activities_deal_org ON public.activities USING btree (deal_id, organization_id);

CREATE INDEX idx_activities_lead_org ON public.activities USING btree (lead_id, organization_id);

CREATE INDEX idx_activities_org_due ON public.activities USING btree (organization_id, due_at);

CREATE INDEX idx_audit_logs_actor_id ON public.audit_logs USING btree (actor_id);

CREATE INDEX idx_audit_org_created ON public.audit_logs USING btree (organization_id, created_at DESC);

CREATE INDEX idx_customers_created_by ON public.customers USING btree (created_by);

CREATE INDEX idx_customers_org_created ON public.customers USING btree (organization_id, created_at DESC);

CREATE INDEX idx_deals_created_by ON public.deals USING btree (created_by);

CREATE INDEX idx_deals_customer_org ON public.deals USING btree (customer_id, organization_id);

CREATE INDEX idx_deals_lead_org ON public.deals USING btree (lead_id, organization_id);

CREATE INDEX idx_deals_org_stage ON public.deals USING btree (organization_id, stage);

CREATE INDEX idx_deals_owner_id ON public.deals USING btree (owner_id);

CREATE INDEX idx_leads_assigned_to ON public.leads USING btree (assigned_to);

CREATE INDEX idx_leads_created_by ON public.leads USING btree (created_by);

CREATE INDEX idx_leads_customer_org ON public.leads USING btree (customer_id, organization_id);

CREATE INDEX idx_leads_org_status ON public.leads USING btree (organization_id, status);

CREATE INDEX idx_memberships_user_org ON public.memberships USING btree (user_id, organization_id);

CREATE INDEX idx_organizations_created_by ON public.organizations USING btree (created_by);

CREATE INDEX idx_sales_targets_organization_id ON public.sales_targets USING btree (organization_id);

CREATE INDEX idx_sales_targets_user_id ON public.sales_targets USING btree (user_id);

CREATE INDEX idx_workspace_invitations_auth_user_id ON public.workspace_invitations USING btree (auth_user_id);

CREATE INDEX idx_workspace_invitations_invited_by ON public.workspace_invitations USING btree (invited_by);

CREATE INDEX workspace_invitations_org_created_idx ON public.workspace_invitations USING btree (organization_id, created_at DESC);

CREATE UNIQUE INDEX workspace_invitations_pending_email_org_idx ON public.workspace_invitations USING btree (organization_id, email) WHERE (status = 'pending'::text);

alter table public.activities add constraint activities_pkey PRIMARY KEY (id);

alter table public.audit_logs add constraint audit_logs_pkey PRIMARY KEY (id);

alter table public.customers add constraint customers_pkey PRIMARY KEY (id);

alter table public.deals add constraint deals_pkey PRIMARY KEY (id);

alter table public.leads add constraint leads_pkey PRIMARY KEY (id);

alter table public.memberships add constraint memberships_pkey PRIMARY KEY (id);

alter table public.organizations add constraint organizations_pkey PRIMARY KEY (id);

alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id);

alter table public.sales_targets add constraint sales_targets_pkey PRIMARY KEY (id);

alter table public.workspace_invitations add constraint workspace_invitations_pkey PRIMARY KEY (id);

alter table public.customers add constraint customers_id_org_unique UNIQUE (id, organization_id);

alter table public.deals add constraint deals_id_org_unique UNIQUE (id, organization_id);

alter table public.leads add constraint leads_id_org_unique UNIQUE (id, organization_id);

alter table public.memberships add constraint memberships_organization_id_user_id_key UNIQUE (organization_id, user_id);

alter table public.organizations add constraint organizations_slug_key UNIQUE (slug);

alter table public.activities add constraint activities_check CHECK ((num_nonnulls(deal_id, lead_id, customer_id) <= 1));

alter table public.activities add constraint activities_type_check CHECK ((type = ANY (ARRAY['call'::text, 'email'::text, 'meeting'::text, 'note'::text, 'task'::text])));

alter table public.customers add constraint customers_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text, 'prospect'::text])));

alter table public.deals add constraint deals_probability_check CHECK (((probability >= 0) AND (probability <= 100)));

alter table public.deals add constraint deals_stage_check CHECK ((stage = ANY (ARRAY['qualification'::text, 'proposal'::text, 'negotiation'::text, 'won'::text, 'lost'::text])));

alter table public.deals add constraint deals_value_check CHECK ((value >= (0)::numeric));

alter table public.leads add constraint leads_estimated_value_check CHECK ((estimated_value >= (0)::numeric));

alter table public.leads add constraint leads_status_check CHECK ((status = ANY (ARRAY['new'::text, 'contacted'::text, 'qualified'::text, 'unqualified'::text, 'converted'::text])));

alter table public.sales_targets add constraint sales_targets_check CHECK ((period_end >= period_start));

alter table public.sales_targets add constraint sales_targets_target_amount_check CHECK ((target_amount >= (0)::numeric));

alter table public.workspace_invitations add constraint workspace_invitations_email_lower CHECK ((email = lower(email)));

alter table public.workspace_invitations add constraint workspace_invitations_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'accepted'::text, 'revoked'::text, 'expired'::text])));

alter table public.activities add constraint activities_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.activities add constraint activities_customer_same_org_fkey FOREIGN KEY (customer_id, organization_id) REFERENCES customers(id, organization_id);

alter table public.activities add constraint activities_deal_same_org_fkey FOREIGN KEY (deal_id, organization_id) REFERENCES deals(id, organization_id);

alter table public.activities add constraint activities_lead_same_org_fkey FOREIGN KEY (lead_id, organization_id) REFERENCES leads(id, organization_id);

alter table public.activities add constraint activities_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.audit_logs add constraint audit_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.audit_logs add constraint audit_logs_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.customers add constraint customers_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.customers add constraint customers_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.deals add constraint deals_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.deals add constraint deals_customer_same_org_fkey FOREIGN KEY (customer_id, organization_id) REFERENCES customers(id, organization_id);

alter table public.deals add constraint deals_lead_same_org_fkey FOREIGN KEY (lead_id, organization_id) REFERENCES leads(id, organization_id);

alter table public.deals add constraint deals_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.deals add constraint deals_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.leads add constraint leads_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.leads add constraint leads_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.leads add constraint leads_customer_same_org_fkey FOREIGN KEY (customer_id, organization_id) REFERENCES customers(id, organization_id);

alter table public.leads add constraint leads_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.memberships add constraint memberships_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.memberships add constraint memberships_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.organizations add constraint organizations_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.sales_targets add constraint sales_targets_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.sales_targets add constraint sales_targets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.workspace_invitations add constraint workspace_invitations_auth_user_id_fkey FOREIGN KEY (auth_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.workspace_invitations add constraint workspace_invitations_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES auth.users(id) ON DELETE RESTRICT;

alter table public.workspace_invitations add constraint workspace_invitations_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

CREATE OR REPLACE FUNCTION private.accept_workspace_invitation(p_invitation_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_user_id uuid := auth.uid();
  v_user_email text;
  v_invitation public.workspace_invitations%rowtype;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select pg_catalog.lower(u.email)
    into v_user_email
  from auth.users as u
  where u.id = v_user_id;

  select *
    into v_invitation
  from public.workspace_invitations as wi
  where wi.id = p_invitation_id
  for update;

  if not found then
    raise exception 'Invitation not found';
  end if;

  if v_invitation.status = 'accepted' then
    if exists (
      select 1 from public.memberships as m
      where m.organization_id = v_invitation.organization_id
        and m.user_id = v_user_id
    ) then
      return;
    end if;
    raise exception 'Invitation has already been accepted';
  end if;

  if v_invitation.status <> 'pending' then
    raise exception 'Invitation is no longer active';
  end if;

  if v_invitation.expires_at <= pg_catalog.now() then
    update public.workspace_invitations
      set status = 'expired'
    where id = p_invitation_id;
    raise exception 'Invitation has expired';
  end if;

  if v_user_email is null or v_user_email <> pg_catalog.lower(v_invitation.email) then
    raise exception 'This invitation belongs to a different email address' using errcode = '42501';
  end if;

  insert into public.memberships (organization_id, user_id, role)
  values (v_invitation.organization_id, v_user_id, v_invitation.role)
  on conflict (organization_id, user_id) do nothing;

  update public.workspace_invitations
    set auth_user_id = v_user_id,
        status = 'accepted',
        accepted_at = pg_catalog.now()
  where id = p_invitation_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION private.capture_nexus_audit_log()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION private.has_org_role(p_org_id uuid, p_roles member_role[])
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from public.memberships m
    where m.organization_id = p_org_id
      and m.user_id = (select auth.uid())
      and m.role = any(p_roles)
  );
$function$
;

CREATE OR REPLACE FUNCTION private.is_org_member(p_org_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from public.memberships m
    where m.organization_id = p_org_id and m.user_id = (select auth.uid())
  );
$function$
;

CREATE OR REPLACE FUNCTION private.manage_workspace_member(p_membership_id uuid, p_action text, p_role member_role DEFAULT NULL::member_role)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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

  if not found then
    raise exception 'Membership not found';
  end if;

  select m.role
    into v_actor_role
  from public.memberships as m
  where m.organization_id = v_org_id
    and m.user_id = v_actor;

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
      'admin'::public.member_role,
      'manager'::public.member_role,
      'sales'::public.member_role,
      'viewer'::public.member_role
    ) then
      raise exception 'Invalid target role';
    end if;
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
$function$
;

CREATE OR REPLACE FUNCTION public.accept_workspace_invitation(p_invitation_id uuid)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  select private.accept_workspace_invitation(p_invitation_id);
$function$
;

CREATE OR REPLACE FUNCTION public.bootstrap_organization_owner()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin insert into public.memberships(organization_id,user_id,role) values(new.id,new.created_by,'owner'); return new; end; $function$
;

CREATE OR REPLACE FUNCTION public.capture_org_audit_event()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  row_data jsonb;
  org_id uuid;
  record_id uuid;
begin
  if tg_op = 'DELETE' then
    row_data := to_jsonb(old);
    org_id := (row_data ->> 'organization_id')::uuid;
    record_id := (row_data ->> 'id')::uuid;
  else
    row_data := to_jsonb(new);
    org_id := (row_data ->> 'organization_id')::uuid;
    record_id := (row_data ->> 'id')::uuid;
  end if;

  insert into public.audit_logs (
    organization_id, actor_id, action, entity_type, entity_id, before_data, after_data
  ) values (
    org_id, (select auth.uid()), lower(tg_op), tg_table_name, record_id,
    case when tg_op in ('UPDATE','DELETE') then to_jsonb(old) else null end,
    case when tg_op in ('INSERT','UPDATE') then to_jsonb(new) else null end
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.handle_new_user_profile()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''))
  on conflict (id) do nothing;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.manage_workspace_member(p_membership_id uuid, p_action text, p_role member_role DEFAULT NULL::member_role)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  select private.manage_workspace_member(p_membership_id, p_action, p_role);
$function$
;

CREATE OR REPLACE FUNCTION public.mark_workspace_invitation_accepted()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  new.updated_at = now();
  return new;
end;
$function$
;

alter table public.activities enable row level security;

alter table public.audit_logs enable row level security;

alter table public.customers enable row level security;

alter table public.deals enable row level security;

alter table public.leads enable row level security;

alter table public.memberships enable row level security;

alter table public.organizations enable row level security;

alter table public.profiles enable row level security;

alter table public.sales_targets enable row level security;

alter table public.workspace_invitations enable row level security;

create policy "managers delete activities" on public.activities as permissive for DELETE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "members read activities" on public.activities as permissive for SELECT to authenticated using (private.is_org_member(organization_id));

create policy "staff insert activities" on public.activities as permissive for INSERT to authenticated with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "staff update activities" on public.activities as permissive for UPDATE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role])) with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "Owners and admins can read audit logs" on public.audit_logs as permissive for SELECT to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role]));

create policy "managers delete customers" on public.customers as permissive for DELETE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "members read customers" on public.customers as permissive for SELECT to authenticated using (private.is_org_member(organization_id));

create policy "staff insert customers" on public.customers as permissive for INSERT to authenticated with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "staff update customers" on public.customers as permissive for UPDATE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role])) with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "managers delete deals" on public.deals as permissive for DELETE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "members read deals" on public.deals as permissive for SELECT to authenticated using (private.is_org_member(organization_id));

create policy "staff insert deals" on public.deals as permissive for INSERT to authenticated with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "staff update deals" on public.deals as permissive for UPDATE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role])) with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "managers delete leads" on public.leads as permissive for DELETE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "members read leads" on public.leads as permissive for SELECT to authenticated using (private.is_org_member(organization_id));

create policy "staff insert leads" on public.leads as permissive for INSERT to authenticated with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "staff update leads" on public.leads as permissive for UPDATE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role])) with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role, 'sales'::member_role]));

create policy "members read memberships" on public.memberships as permissive for SELECT to authenticated using (private.is_org_member(organization_id));

create policy "authenticated create org" on public.organizations as permissive for INSERT to authenticated with check ((( SELECT auth.uid() AS uid) = created_by));

create policy "org admins update" on public.organizations as permissive for UPDATE to authenticated using (private.has_org_role(id, ARRAY['owner'::member_role, 'admin'::member_role])) with check (private.has_org_role(id, ARRAY['owner'::member_role, 'admin'::member_role]));

create policy "org members read" on public.organizations as permissive for SELECT to authenticated using (private.is_org_member(id));

create policy "profile insert own" on public.profiles as permissive for INSERT to authenticated with check ((id = ( SELECT auth.uid() AS uid)));

create policy "profile read" on public.profiles as permissive for SELECT to authenticated using (((id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM (memberships mine
     JOIN memberships theirs ON ((theirs.organization_id = mine.organization_id)))
  WHERE ((mine.user_id = ( SELECT auth.uid() AS uid)) AND (theirs.user_id = profiles.id))))));

create policy "profile update own" on public.profiles as permissive for UPDATE to authenticated using ((id = ( SELECT auth.uid() AS uid))) with check ((id = ( SELECT auth.uid() AS uid)));

create policy "managers delete targets" on public.sales_targets as permissive for DELETE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "managers insert targets" on public.sales_targets as permissive for INSERT to authenticated with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "managers update targets" on public.sales_targets as permissive for UPDATE to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role])) with check (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role, 'manager'::member_role]));

create policy "members read targets" on public.sales_targets as permissive for SELECT to authenticated using (private.is_org_member(organization_id));

create policy "workspace invitations owner admin read" on public.workspace_invitations as permissive for SELECT to authenticated using (private.has_org_role(organization_id, ARRAY['owner'::member_role, 'admin'::member_role]));

CREATE TRIGGER on_auth_user_confirmed_workspace_invitation AFTER UPDATE OF email_confirmed_at ON auth.users FOR EACH ROW EXECUTE FUNCTION mark_workspace_invitation_accepted();

CREATE TRIGGER on_auth_user_created_profile AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user_profile();

CREATE TRIGGER audit_customers_changes AFTER INSERT OR DELETE OR UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION private.capture_nexus_audit_log();

CREATE TRIGGER trg_customer_updated BEFORE UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER audit_deals_changes AFTER INSERT OR DELETE OR UPDATE ON deals FOR EACH ROW EXECUTE FUNCTION private.capture_nexus_audit_log();

CREATE TRIGGER trg_deal_updated BEFORE UPDATE ON deals FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER audit_leads_changes AFTER INSERT OR DELETE OR UPDATE ON leads FOR EACH ROW EXECUTE FUNCTION private.capture_nexus_audit_log();

CREATE TRIGGER trg_lead_updated BEFORE UPDATE ON leads FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_org_updated BEFORE UPDATE ON organizations FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_organization_owner AFTER INSERT ON organizations FOR EACH ROW EXECUTE FUNCTION bootstrap_organization_owner();

CREATE TRIGGER trg_profile_updated BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE FUNCTION set_updated_at();

grant usage on schema public to anon, authenticated, service_role;

grant usage on schema private to authenticated;

grant usage on schema extensions to anon, authenticated, service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.activities to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.activities to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.audit_logs to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.audit_logs to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.customers to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.customers to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.deals to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.deals to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.leads to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.leads to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.memberships to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.memberships to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.organizations to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.organizations to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.profiles to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.profiles to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.sales_targets to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.sales_targets to service_role;

grant SELECT on table public.workspace_invitations to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.workspace_invitations to service_role;

grant execute on function private.accept_workspace_invitation(uuid) to authenticated;

grant execute on function private.has_org_role(uuid, member_role[]) to authenticated;

grant execute on function private.is_org_member(uuid) to authenticated;

grant execute on function private.manage_workspace_member(uuid, text, member_role) to authenticated;

grant execute on function public.accept_workspace_invitation(uuid) to authenticated;

grant execute on function public.accept_workspace_invitation(uuid) to service_role;

grant execute on function public.bootstrap_organization_owner() to service_role;

grant execute on function public.capture_org_audit_event() to service_role;

grant execute on function public.handle_new_user_profile() to service_role;

grant execute on function public.manage_workspace_member(uuid, text, member_role) to authenticated;

grant execute on function public.manage_workspace_member(uuid, text, member_role) to service_role;

grant execute on function public.mark_workspace_invitation_accepted() to service_role;

revoke all privileges on all tables in schema public from anon;

revoke all privileges on all sequences in schema public from anon;

revoke execute on function public.set_updated_at() from PUBLIC, anon, authenticated, service_role;


-- -----------------------------------------------------------------------------
-- Agency project/task engine (live migration 20261226060807)
-- -----------------------------------------------------------------------------

-- Agency project and task domain.
-- Tenant scope is enforced by composite foreign keys, RLS, and column-level grants.

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  customer_id uuid not null,
  name text not null check (length(btrim(name)) between 1 and 160),
  description text,
  project_type text not null default 'fixed_price' check (project_type in ('fixed_price', 'retainer', 'hourly')),
  status text not null default 'planning' check (status in ('planning', 'active', 'on_hold', 'completed', 'cancelled')),
  start_date date,
  due_date date,
  budget numeric(14,2) not null default 0 check (budget >= 0),
  currency text not null default 'IDR' check (currency ~ '^[A-Z]{3}$'),
  project_manager_id uuid,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint projects_id_org_unique unique (id, organization_id),
  constraint projects_customer_same_org_fkey foreign key (customer_id, organization_id)
    references public.customers(id, organization_id) on delete restrict,
  constraint projects_manager_same_org_fkey foreign key (organization_id, project_manager_id)
    references public.memberships(organization_id, user_id) on delete set null (project_manager_id),
  constraint projects_date_order_check check (due_date is null or start_date is null or due_date >= start_date)
);

create table public.project_milestones (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  project_id uuid not null,
  title text not null check (length(btrim(title)) between 1 and 160),
  description text,
  due_date date,
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed', 'cancelled')),
  completed_at timestamptz,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint project_milestones_id_org_unique unique (id, organization_id),
  constraint project_milestones_project_same_org_fkey foreign key (project_id, organization_id)
    references public.projects(id, organization_id) on delete cascade
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  project_id uuid not null,
  parent_task_id uuid,
  title text not null check (length(btrim(title)) between 1 and 200),
  description text,
  status text not null default 'todo' check (status in ('backlog', 'todo', 'in_progress', 'review', 'blocked', 'done')),
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high', 'urgent')),
  assignee_id uuid,
  due_at timestamptz,
  completed_at timestamptz,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint tasks_id_org_project_unique unique (id, organization_id, project_id),
  constraint tasks_project_same_org_fkey foreign key (project_id, organization_id)
    references public.projects(id, organization_id) on delete cascade,
  constraint tasks_assignee_same_org_fkey foreign key (organization_id, assignee_id)
    references public.memberships(organization_id, user_id) on delete set null (assignee_id),
  constraint tasks_parent_same_project_fkey foreign key (parent_task_id, organization_id, project_id)
    references public.tasks(id, organization_id, project_id) on delete set null (parent_task_id)
);

create table public.task_comments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  project_id uuid not null,
  task_id uuid not null,
  body text not null check (length(btrim(body)) between 1 and 10000),
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint task_comments_task_same_project_fkey foreign key (task_id, organization_id, project_id)
    references public.tasks(id, organization_id, project_id) on delete cascade
);

create index projects_org_status_created_idx on public.projects (organization_id, status, created_at desc);
create index projects_org_customer_idx on public.projects (organization_id, customer_id);
create index project_milestones_org_project_due_idx on public.project_milestones (organization_id, project_id, due_date);
create index tasks_org_project_status_idx on public.tasks (organization_id, project_id, status);
create index tasks_org_assignee_due_idx on public.tasks (organization_id, assignee_id, due_at);
create index tasks_parent_idx on public.tasks (parent_task_id) where parent_task_id is not null;
create index task_comments_org_task_created_idx on public.task_comments (organization_id, task_id, created_at);

alter table public.projects enable row level security;
alter table public.project_milestones enable row level security;
alter table public.tasks enable row level security;
alter table public.task_comments enable row level security;

create policy "project members read projects" on public.projects for select to authenticated
  using (private.is_org_member(organization_id));
create policy "agency managers create projects" on public.projects for insert to authenticated
  with check (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    and created_by = (select auth.uid())
  );
create policy "agency managers update projects" on public.projects for update to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  with check (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));
create policy "agency managers delete projects" on public.projects for delete to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));

create policy "project members read milestones" on public.project_milestones for select to authenticated
  using (private.is_org_member(organization_id));
create policy "agency managers create milestones" on public.project_milestones for insert to authenticated
  with check (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    and created_by = (select auth.uid())
  );
create policy "agency managers update milestones" on public.project_milestones for update to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  with check (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));
create policy "agency managers delete milestones" on public.project_milestones for delete to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));

create policy "project members read tasks" on public.tasks for select to authenticated
  using (private.is_org_member(organization_id));
create policy "agency managers create tasks" on public.tasks for insert to authenticated
  with check (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    and created_by = (select auth.uid())
  );
create policy "managers or assignees update tasks" on public.tasks for update to authenticated
  using (
    private.is_org_member(organization_id)
    and (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
      or assignee_id = (select auth.uid()))
  )
  with check (
    private.is_org_member(organization_id)
    and (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
      or assignee_id = (select auth.uid()))
  );
create policy "agency managers delete tasks" on public.tasks for delete to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));

create policy "project members read task comments" on public.task_comments for select to authenticated
  using (private.is_org_member(organization_id));
create policy "project members add task comments" on public.task_comments for insert to authenticated
  with check (private.is_org_member(organization_id) and created_by = (select auth.uid()));
create policy "authors or managers update task comments" on public.task_comments for update to authenticated
  using (
    private.is_org_member(organization_id)
    and (created_by = (select auth.uid())
      or private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  )
  with check (
    private.is_org_member(organization_id)
    and (created_by = (select auth.uid())
      or private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  );
create policy "authors or managers delete task comments" on public.task_comments for delete to authenticated
  using (
    private.is_org_member(organization_id)
    and (created_by = (select auth.uid())
      or private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  );

revoke all on public.projects, public.project_milestones, public.tasks, public.task_comments from public, anon, authenticated;
grant select, insert, delete on public.projects, public.project_milestones, public.tasks, public.task_comments to authenticated;
grant update (customer_id, name, description, project_type, status, start_date, due_date, budget, currency, project_manager_id) on public.projects to authenticated;
grant update (title, description, due_date, status, completed_at) on public.project_milestones to authenticated;
grant update (title, description, status, priority, assignee_id, due_at, completed_at, parent_task_id) on public.tasks to authenticated;
grant update (body) on public.task_comments to authenticated;
grant all on public.projects, public.project_milestones, public.tasks, public.task_comments to service_role;

create trigger trg_project_updated before update on public.projects for each row execute function public.set_updated_at();
create trigger trg_project_milestone_updated before update on public.project_milestones for each row execute function public.set_updated_at();
create trigger trg_task_updated before update on public.tasks for each row execute function public.set_updated_at();
create trigger trg_task_comment_updated before update on public.task_comments for each row execute function public.set_updated_at();

create trigger audit_projects_changes after insert or update or delete on public.projects for each row execute function private.capture_nexus_audit_log();
create trigger audit_project_milestones_changes after insert or update or delete on public.project_milestones for each row execute function private.capture_nexus_audit_log();
create trigger audit_tasks_changes after insert or update or delete on public.tasks for each row execute function private.capture_nexus_audit_log();


-- -----------------------------------------------------------------------------
-- Project templates (live migration 20261226063514)
-- -----------------------------------------------------------------------------

-- Project templates and reusable task/milestone starter definitions.
-- Reconstructed from the connected production schema migration 20261226063514.

create table public.project_templates (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null check (length(btrim(name)) between 1 and 120),
  description text,
  category text not null check (category in ('web_development', 'digital_marketing', 'general')),
  project_type text not null check (project_type in ('fixed_price', 'retainer', 'hourly')),
  is_default boolean not null default false,
  is_archived boolean not null default false,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint project_templates_id_org_unique unique (id, organization_id),
  constraint project_templates_org_name_unique unique (organization_id, name)
);

create table public.project_template_tasks (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  template_id uuid not null,
  title text not null check (length(btrim(title)) between 1 and 200),
  description text,
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high', 'urgent')),
  sort_order integer not null default 0 check (sort_order >= 0),
  due_offset_days integer check (due_offset_days is null or due_offset_days >= 0),
  item_type text not null default 'task' check (item_type in ('task', 'milestone')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint project_template_tasks_id_org_unique unique (id, organization_id),
  constraint project_template_tasks_template_same_org_fkey
    foreign key (template_id, organization_id)
    references public.project_templates(id, organization_id) on delete cascade
);

alter table public.projects add column source_template_id uuid;
alter table public.projects
  add constraint projects_source_template_same_org_fkey
  foreign key (source_template_id, organization_id)
  references public.project_templates(id, organization_id)
  on delete set null (source_template_id);

create index project_templates_org_active_idx
  on public.project_templates (organization_id, is_archived, is_default);
create index project_template_tasks_template_order_idx
  on public.project_template_tasks (organization_id, template_id, sort_order);
create index projects_org_source_template_idx
  on public.projects (organization_id, source_template_id)
  where source_template_id is not null;

alter table public.project_templates enable row level security;
alter table public.project_template_tasks enable row level security;

create policy "organization members read project templates"
  on public.project_templates for select to authenticated
  using (private.is_org_member(organization_id));
create policy "agency managers create project templates"
  on public.project_templates for insert to authenticated
  with check (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    and created_by = (select auth.uid())
  );
create policy "agency managers update project templates"
  on public.project_templates for update to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  with check (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));
create policy "agency managers delete project templates"
  on public.project_templates for delete to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));

create policy "organization members read template tasks"
  on public.project_template_tasks for select to authenticated
  using (private.is_org_member(organization_id));
create policy "agency managers create template tasks"
  on public.project_template_tasks for insert to authenticated
  with check (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));
create policy "agency managers update template tasks"
  on public.project_template_tasks for update to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]))
  with check (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));
create policy "agency managers delete template tasks"
  on public.project_template_tasks for delete to authenticated
  using (private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]));

revoke all on public.project_templates, public.project_template_tasks from public, anon, authenticated;
grant select, insert, delete on public.project_templates, public.project_template_tasks to authenticated;
grant update (name, description, category, project_type, is_archived) on public.project_templates to authenticated;
grant update (title, description, priority, sort_order, due_offset_days, item_type) on public.project_template_tasks to authenticated;
grant all on public.project_templates, public.project_template_tasks to service_role;

create trigger trg_project_template_updated
  before update on public.project_templates
  for each row execute function public.set_updated_at();
create trigger trg_project_template_task_updated
  before update on public.project_template_tasks
  for each row execute function public.set_updated_at();

create trigger audit_project_templates_changes
  after insert or update or delete on public.project_templates
  for each row execute function private.capture_nexus_audit_log();
create trigger audit_project_template_tasks_changes
  after insert or update or delete on public.project_template_tasks
  for each row execute function private.capture_nexus_audit_log();

create or replace function public.create_project_from_template(
  p_template_id uuid,
  p_customer_id uuid,
  p_name text,
  p_description text default null,
  p_due_date date default null,
  p_budget numeric default 0,
  p_currency text default 'IDR',
  p_project_manager_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_organization_id uuid;
  v_project_type text;
  v_project_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select pt.organization_id, pt.project_type
    into v_organization_id, v_project_type
  from public.project_templates pt
  where pt.id = p_template_id and not pt.is_archived;

  if not found then
    raise exception 'Project template not found' using errcode = 'P0002';
  end if;

  if not private.has_org_role(
    v_organization_id,
    array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]
  ) then
    raise exception 'Insufficient permission to create a project from this template' using errcode = '42501';
  end if;

  if p_name is null or pg_catalog.length(pg_catalog.btrim(p_name)) not between 1 and 160 then
    raise exception 'Project name is required' using errcode = '23514';
  end if;

  insert into public.projects (
    organization_id, customer_id, name, description, project_type, status,
    due_date, budget, currency, project_manager_id, source_template_id, created_by
  )
  values (
    v_organization_id, p_customer_id, pg_catalog.btrim(p_name), p_description,
    v_project_type, 'planning', p_due_date, coalesce(p_budget, 0),
    coalesce(p_currency, 'IDR'), p_project_manager_id, p_template_id, auth.uid()
  )
  returning id into v_project_id;

  insert into public.tasks (
    organization_id, project_id, title, description, status, priority, due_at, created_by
  )
  select
    v_organization_id,
    v_project_id,
    t.title,
    t.description,
    'todo',
    t.priority,
    case when t.due_offset_days is null then null
      else pg_catalog.now() + pg_catalog.make_interval(days => t.due_offset_days)
    end,
    auth.uid()
  from public.project_template_tasks t
  where t.organization_id = v_organization_id
    and t.template_id = p_template_id
    and t.item_type = 'task'
  order by t.sort_order;

  insert into public.project_milestones (
    organization_id, project_id, title, description, due_date, status, created_by
  )
  select
    v_organization_id,
    v_project_id,
    t.title,
    t.description,
    case when t.due_offset_days is null then null else current_date + t.due_offset_days end,
    'pending',
    auth.uid()
  from public.project_template_tasks t
  where t.organization_id = v_organization_id
    and t.template_id = p_template_id
    and t.item_type = 'milestone'
  order by t.sort_order;

  return v_project_id;
end;
$function$;

grant execute on function public.create_project_from_template(uuid, uuid, text, text, date, numeric, text, uuid) to authenticated;



-- -----------------------------------------------------------------------------
-- Task and milestone completion hardening (live migration 20261226112706)
-- -----------------------------------------------------------------------------

-- Enforce task-field permissions and remove an unused public privileged RPC.
-- Assignees may change workflow status only; managers retain full task editing.
-- Completion timestamps are database-owned and cannot be forged by API clients.

create or replace function private.enforce_task_update_permissions()
returns trigger
language plpgsql
security invoker
set search_path to ''
as $function$
begin
  if tg_op = 'INSERT' then
    if new.status = 'done' then
      new.completed_at := pg_catalog.now();
    else
      new.completed_at := null;
    end if;
    return new;
  end if;

  if not private.has_org_role(
    old.organization_id,
    array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role]
  ) then
    if (to_jsonb(new) - array['status', 'completed_at', 'updated_at'])
      is distinct from
       (to_jsonb(old) - array['status', 'completed_at', 'updated_at']) then
      raise exception 'Only agency managers can edit task details'
        using errcode = '42501';
    end if;
  end if;

  if new.status = 'done' then
    if old.status is distinct from 'done' then
      new.completed_at := pg_catalog.now();
    else
      new.completed_at := old.completed_at;
    end if;
  else
    new.completed_at := null;
  end if;

  return new;
end;
$function$;

revoke all on function private.enforce_task_update_permissions() from public, anon, authenticated;


alter table public.tasks
  add constraint tasks_completion_timestamp_consistent
  check (
    (status = 'done' and completed_at is not null)
    or (status <> 'done' and completed_at is null)
  );

drop trigger if exists trg_enforce_task_update_permissions on public.tasks;
create trigger trg_enforce_task_update_permissions
  before insert or update on public.tasks
  for each row execute function private.enforce_task_update_permissions();

create or replace function private.enforce_milestone_completion_timestamp()
returns trigger
language plpgsql
security invoker
set search_path to ''
as $function$
begin
  if tg_op = 'INSERT' then
    if new.status = 'completed' then
      new.completed_at := pg_catalog.now();
    else
      new.completed_at := null;
    end if;
    return new;
  end if;

  if new.status = 'completed' then
    if old.status is distinct from 'completed' then
      new.completed_at := pg_catalog.now();
    else
      new.completed_at := old.completed_at;
    end if;
  else
    new.completed_at := null;
  end if;

  return new;
end;
$function$;

revoke all on function private.enforce_milestone_completion_timestamp() from public, anon, authenticated;

alter table public.project_milestones
  add constraint project_milestones_completion_timestamp_consistent
  check (
    (status = 'completed' and completed_at is not null)
    or (status <> 'completed' and completed_at is null)
  );

drop trigger if exists trg_enforce_milestone_completion_timestamp on public.project_milestones;
create trigger trg_enforce_milestone_completion_timestamp
  before insert or update on public.project_milestones
  for each row execute function private.enforce_milestone_completion_timestamp();

-- Template project creation is not exposed by the current application UI.
-- Keep the SECURITY DEFINER implementation dormant until the workflow is
-- shipped with dedicated integration tests and an explicit execute grant.
revoke execute on function public.create_project_from_template(uuid, uuid, text, text, date, numeric, text, uuid)
  from public, anon, authenticated;


-- -----------------------------------------------------------------------------
-- Project-domain foreign-key indexes (live migration 20261227002527)
-- -----------------------------------------------------------------------------

create index project_milestones_created_by_idx on public.project_milestones (created_by);
create index project_milestones_project_org_idx on public.project_milestones (project_id, organization_id);
create index project_template_tasks_template_org_idx on public.project_template_tasks (template_id, organization_id);
create index project_templates_created_by_idx on public.project_templates (created_by);
create index projects_created_by_idx on public.projects (created_by);
create index projects_customer_org_idx on public.projects (customer_id, organization_id);
create index projects_org_manager_idx on public.projects (organization_id, project_manager_id);
create index projects_source_template_org_idx on public.projects (source_template_id, organization_id);
create index task_comments_created_by_idx on public.task_comments (created_by);
create index task_comments_task_org_project_idx on public.task_comments (task_id, organization_id, project_id);
create index tasks_created_by_idx on public.tasks (created_by);
create index tasks_parent_org_project_idx on public.tasks (parent_task_id, organization_id, project_id);
create index tasks_project_org_idx on public.tasks (project_id, organization_id);
