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
