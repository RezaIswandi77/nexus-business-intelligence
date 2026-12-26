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
