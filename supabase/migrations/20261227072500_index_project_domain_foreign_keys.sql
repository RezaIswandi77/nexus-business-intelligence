-- Add child-side indexes for project-domain foreign keys.
-- Existing indexes use organization_id-first order for application queries;
-- these indexes cover the FK column order used by PostgreSQL referential checks.

create index if not exists project_milestones_created_by_idx
  on public.project_milestones (created_by);

create index if not exists project_milestones_project_org_idx
  on public.project_milestones (project_id, organization_id);

create index if not exists project_template_tasks_template_org_idx
  on public.project_template_tasks (template_id, organization_id);

create index if not exists project_templates_created_by_idx
  on public.project_templates (created_by);

create index if not exists projects_created_by_idx
  on public.projects (created_by);

create index if not exists projects_customer_org_idx
  on public.projects (customer_id, organization_id);

create index if not exists projects_org_manager_idx
  on public.projects (organization_id, project_manager_id);

create index if not exists projects_source_template_org_idx
  on public.projects (source_template_id, organization_id);

create index if not exists task_comments_created_by_idx
  on public.task_comments (created_by);

create index if not exists task_comments_task_org_project_idx
  on public.task_comments (task_id, organization_id, project_id);

create index if not exists tasks_created_by_idx
  on public.tasks (created_by);

create index if not exists tasks_parent_org_project_idx
  on public.tasks (parent_task_id, organization_id, project_id);

create index if not exists tasks_project_org_idx
  on public.tasks (project_id, organization_id);
