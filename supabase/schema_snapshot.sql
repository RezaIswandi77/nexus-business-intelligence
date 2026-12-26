-- Nexus Business Intelligence — live schema snapshot

-- Generated from the connected Supabase project on 2026-12-26.

-- Reference snapshot only: this is not a replacement for the full historical migration chain.

-- Apply only to a new Supabase project after reviewing the Supabase platform prerequisites.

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

alter table public.activities add constraint activities_check CHECK ((num_nonnulls(deal_id, lead_id, customer_id) <= 1));

alter table public.activities add constraint activities_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.activities add constraint activities_customer_same_org_fkey FOREIGN KEY (customer_id, organization_id) REFERENCES customers(id, organization_id);

alter table public.activities add constraint activities_deal_same_org_fkey FOREIGN KEY (deal_id, organization_id) REFERENCES deals(id, organization_id);

alter table public.activities add constraint activities_lead_same_org_fkey FOREIGN KEY (lead_id, organization_id) REFERENCES leads(id, organization_id);

alter table public.activities add constraint activities_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.activities add constraint activities_pkey PRIMARY KEY (id);

alter table public.activities add constraint activities_type_check CHECK ((type = ANY (ARRAY['call'::text, 'email'::text, 'meeting'::text, 'note'::text, 'task'::text])));

alter table public.audit_logs add constraint audit_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.audit_logs add constraint audit_logs_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.audit_logs add constraint audit_logs_pkey PRIMARY KEY (id);

alter table public.customers add constraint customers_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.customers add constraint customers_id_org_unique UNIQUE (id, organization_id);

alter table public.customers add constraint customers_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.customers add constraint customers_pkey PRIMARY KEY (id);

alter table public.customers add constraint customers_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text, 'prospect'::text])));

alter table public.deals add constraint deals_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.deals add constraint deals_customer_same_org_fkey FOREIGN KEY (customer_id, organization_id) REFERENCES customers(id, organization_id);

alter table public.deals add constraint deals_id_org_unique UNIQUE (id, organization_id);

alter table public.deals add constraint deals_lead_same_org_fkey FOREIGN KEY (lead_id, organization_id) REFERENCES leads(id, organization_id);

alter table public.deals add constraint deals_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.deals add constraint deals_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.deals add constraint deals_pkey PRIMARY KEY (id);

alter table public.deals add constraint deals_probability_check CHECK (((probability >= 0) AND (probability <= 100)));

alter table public.deals add constraint deals_stage_check CHECK ((stage = ANY (ARRAY['qualification'::text, 'proposal'::text, 'negotiation'::text, 'won'::text, 'lost'::text])));

alter table public.deals add constraint deals_value_check CHECK ((value >= (0)::numeric));

alter table public.leads add constraint leads_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.leads add constraint leads_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.leads add constraint leads_customer_same_org_fkey FOREIGN KEY (customer_id, organization_id) REFERENCES customers(id, organization_id);

alter table public.leads add constraint leads_estimated_value_check CHECK ((estimated_value >= (0)::numeric));

alter table public.leads add constraint leads_id_org_unique UNIQUE (id, organization_id);

alter table public.leads add constraint leads_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.leads add constraint leads_pkey PRIMARY KEY (id);

alter table public.leads add constraint leads_status_check CHECK ((status = ANY (ARRAY['new'::text, 'contacted'::text, 'qualified'::text, 'unqualified'::text, 'converted'::text])));

alter table public.memberships add constraint memberships_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.memberships add constraint memberships_organization_id_user_id_key UNIQUE (organization_id, user_id);

alter table public.memberships add constraint memberships_pkey PRIMARY KEY (id);

alter table public.memberships add constraint memberships_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.organizations add constraint organizations_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);

alter table public.organizations add constraint organizations_pkey PRIMARY KEY (id);

alter table public.organizations add constraint organizations_slug_key UNIQUE (slug);

alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id);

alter table public.sales_targets add constraint sales_targets_check CHECK ((period_end >= period_start));

alter table public.sales_targets add constraint sales_targets_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.sales_targets add constraint sales_targets_pkey PRIMARY KEY (id);

alter table public.sales_targets add constraint sales_targets_target_amount_check CHECK ((target_amount >= (0)::numeric));

alter table public.sales_targets add constraint sales_targets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.workspace_invitations add constraint workspace_invitations_auth_user_id_fkey FOREIGN KEY (auth_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.workspace_invitations add constraint workspace_invitations_email_lower CHECK ((email = lower(email)));

alter table public.workspace_invitations add constraint workspace_invitations_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES auth.users(id) ON DELETE RESTRICT;

alter table public.workspace_invitations add constraint workspace_invitations_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.workspace_invitations add constraint workspace_invitations_pkey PRIMARY KEY (id);

alter table public.workspace_invitations add constraint workspace_invitations_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'accepted'::text, 'revoked'::text, 'expired'::text])));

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
$function$;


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
$function$;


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
$function$;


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
$function$;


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
$function$;


CREATE OR REPLACE FUNCTION public.accept_workspace_invitation(p_invitation_id uuid)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  select private.accept_workspace_invitation(p_invitation_id);
$function$;


CREATE OR REPLACE FUNCTION public.bootstrap_organization_owner()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin insert into public.memberships(organization_id,user_id,role) values(new.id,new.created_by,'owner'); return new; end; $function$;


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
$function$;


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
$function$;


CREATE OR REPLACE FUNCTION public.manage_workspace_member(p_membership_id uuid, p_action text, p_role member_role DEFAULT NULL::member_role)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  select private.manage_workspace_member(p_membership_id, p_action, p_role);
$function$;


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
$function$;


CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  new.updated_at = now();
  return new;
end;
$function$;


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

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.activities to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.activities to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.activities to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.audit_logs to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.audit_logs to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.audit_logs to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.customers to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.customers to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.customers to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.deals to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.deals to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.deals to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.leads to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.leads to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.leads to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.memberships to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.memberships to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.memberships to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.organizations to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.organizations to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.organizations to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.profiles to anon;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.profiles to authenticated;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.profiles to service_role;

grant DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on table public.sales_targets to anon;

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

grant execute on function public.set_updated_at() to PUBLIC;

grant execute on function public.set_updated_at() to anon;

grant execute on function public.set_updated_at() to authenticated;

grant execute on function public.set_updated_at() to service_role;

-- Defense-in-depth: application tables are not directly available to anonymous API users.
revoke all privileges on all tables in schema public from anon;
revoke all privileges on all sequences in schema public from anon;
revoke execute on function public.set_updated_at() from PUBLIC, anon, authenticated, service_role;
