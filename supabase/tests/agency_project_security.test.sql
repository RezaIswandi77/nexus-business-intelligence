begin;
select plan(47);

select ok((select relrowsecurity from pg_class where oid='public.projects'::regclass), 'projects has RLS enabled');
select ok((select relrowsecurity from pg_class where oid='public.project_milestones'::regclass), 'project milestones has RLS enabled');
select ok((select relrowsecurity from pg_class where oid='public.tasks'::regclass), 'tasks has RLS enabled');
select ok((select relrowsecurity from pg_class where oid='public.task_comments'::regclass), 'task comments has RLS enabled');

select ok(not has_table_privilege('anon','public.projects','SELECT'), 'anon cannot read projects');
select ok(not has_table_privilege('anon','public.project_milestones','SELECT'), 'anon cannot read milestones');
select ok(not has_table_privilege('anon','public.tasks','SELECT'), 'anon cannot read tasks');
select ok(not has_table_privilege('anon','public.task_comments','SELECT'), 'anon cannot read task comments');

select ok(not has_column_privilege('authenticated','public.projects','organization_id','UPDATE'), 'project organization scope is immutable through table update');
select ok(not has_column_privilege('authenticated','public.tasks','organization_id','UPDATE'), 'task organization scope is immutable through table update');
select ok(not has_column_privilege('authenticated','public.tasks','project_id','UPDATE'), 'task project relationship is immutable through table update');
select ok(not has_column_privilege('authenticated','public.task_comments','task_id','UPDATE'), 'comment task relationship is immutable through table update');
select ok(not has_table_privilege('authenticated','public.projects','UPDATE'), 'projects has no broad table-level update grant');
select ok(not has_table_privilege('authenticated','public.tasks','UPDATE'), 'tasks has no broad table-level update grant');

select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='projects' and policyname='project members read projects'), 'project read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='projects' and policyname='agency managers create projects'), 'project insert is manager-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='projects' and policyname='agency managers update projects'), 'project update is manager-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='projects' and policyname='agency managers delete projects'), 'project delete is manager-gated');

select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='project_milestones' and policyname='project members read milestones'), 'milestone read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='project_milestones' and policyname='agency managers create milestones'), 'milestone insert is manager-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='project_milestones' and policyname='agency managers update milestones'), 'milestone update is manager-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='project_milestones' and policyname='agency managers delete milestones'), 'milestone delete is manager-gated');

select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='tasks' and policyname='project members read tasks'), 'task read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='tasks' and policyname='agency managers create tasks'), 'task creation is manager-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='tasks' and policyname='managers or active assignees update tasks'), 'task updates are manager or assignee-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='tasks' and policyname='agency managers delete tasks'), 'task deletion is manager-gated');

select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='task_comments' and policyname='project members read task comments'), 'comment read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='task_comments' and policyname='team members add task comments'), 'comment insert is member-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='task_comments' and policyname='authors or managers update task comments'), 'comment update is author or manager-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='task_comments' and policyname='authors or managers delete task comments'), 'comment deletion is author or manager-gated');

select ok(exists(select 1 from pg_constraint where conname='projects_customer_same_org_fkey' and contype='f'), 'project client must belong to the same organization');
select ok(exists(select 1 from pg_constraint where conname='projects_manager_same_org_fkey' and contype='f'), 'project manager must belong to the same organization');
select ok(exists(select 1 from pg_constraint where conname='project_milestones_project_same_org_fkey' and contype='f'), 'milestone must belong to a project in the same organization');
select ok(exists(select 1 from pg_constraint where conname='tasks_project_same_org_fkey' and contype='f'), 'task must belong to a project in the same organization');
select ok(exists(select 1 from pg_constraint where conname='tasks_assignee_same_org_fkey' and contype='f'), 'task assignee must belong to the same organization');
select ok(exists(select 1 from pg_constraint where conname='tasks_parent_same_project_fkey' and contype='f'), 'subtask parent must belong to the same project');
select ok(exists(select 1 from pg_constraint where conname='task_comments_task_same_project_fkey' and contype='f'), 'comment must belong to the same project and task');

select ok(exists (
  select 1 from pg_trigger
  where tgrelid = 'public.tasks'::regclass
    and tgname = 'trg_enforce_task_update_permissions'
    and not tgisinternal
), 'task update permission guard trigger exists');
select ok(not has_function_privilege(
  'authenticated',
  'public.create_project_from_template(uuid, uuid, text, text, date, numeric, text, uuid)',
  'EXECUTE'
), 'unused privileged template RPC is not exposed to authenticated users');
select ok(exists(select 1 from pg_constraint where conname='tasks_completion_timestamp_consistent'), 'task completion timestamp invariant exists');
select ok(exists(select 1 from pg_constraint where conname='project_milestones_completion_timestamp_consistent'), 'milestone completion timestamp invariant exists');
select ok(exists(select 1 from pg_trigger where tgrelid='public.project_milestones'::regclass and tgname='trg_enforce_milestone_completion_timestamp' and not tgisinternal), 'milestone completion timestamp trigger exists');

select ok(to_regclass('public.projects_org_status_created_idx') is not null, 'project list index exists');
select ok(to_regclass('public.project_milestones_org_project_due_idx') is not null, 'milestone due date index exists');
select ok(to_regclass('public.tasks_org_project_status_idx') is not null, 'task board index exists');
select ok(to_regclass('public.tasks_org_assignee_due_idx') is not null, 'task assignment index exists');
select ok(to_regclass('public.task_comments_org_task_created_idx') is not null, 'task comment timeline index exists');

select * from finish();
rollback;
