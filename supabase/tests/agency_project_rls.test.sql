begin;
select extensions.plan(13);

insert into auth.users (id, email) values
('00000000-0000-4000-8000-000000000101','nexus-rls-owner-a@example.invalid'),
('00000000-0000-4000-8000-000000000102','nexus-rls-assignee-a@example.invalid'),
('00000000-0000-4000-8000-000000000103','nexus-rls-owner-b@example.invalid'),
('00000000-0000-4000-8000-000000000104','nexus-rls-member-a@example.invalid'),
('00000000-0000-4000-8000-000000000105','nexus-rls-viewer-a@example.invalid');

insert into public.organizations (id,name,slug,created_by) values
('00000000-0000-4000-8000-000000000201','RLS Test A','nexus-rls-test-a','00000000-0000-4000-8000-000000000101'),
('00000000-0000-4000-8000-000000000202','RLS Test B','nexus-rls-test-b','00000000-0000-4000-8000-000000000103');

insert into public.memberships (organization_id,user_id,role) values
('00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000102','sales'),
('00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000104','sales'),
('00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000105','viewer');

insert into public.customers (id,organization_id,name,created_by) values
('00000000-0000-4000-8000-000000000301','00000000-0000-4000-8000-000000000201','Client A','00000000-0000-4000-8000-000000000101'),
('00000000-0000-4000-8000-000000000302','00000000-0000-4000-8000-000000000202','Client B','00000000-0000-4000-8000-000000000103');

insert into public.projects (id,organization_id,customer_id,name,created_by) values
('00000000-0000-4000-8000-000000000401','00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000301','Project A','00000000-0000-4000-8000-000000000101'),
('00000000-0000-4000-8000-000000000402','00000000-0000-4000-8000-000000000202','00000000-0000-4000-8000-000000000302','Project B','00000000-0000-4000-8000-000000000103');

insert into public.tasks (id,organization_id,project_id,title,assignee_id,created_by) values
('00000000-0000-4000-8000-000000000501','00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000401','Assigned task','00000000-0000-4000-8000-000000000102','00000000-0000-4000-8000-000000000101'),
('00000000-0000-4000-8000-000000000502','00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000401','Viewer assigned task','00000000-0000-4000-8000-000000000105','00000000-0000-4000-8000-000000000101');

create temporary table rls_results (key text primary key, value integer);
grant insert on table pg_temp.rls_results to authenticated;

set local role authenticated;

select set_config('request.jwt.claims','{"sub":"00000000-0000-4000-8000-000000000101","role":"authenticated"}',true);
with inserted as (
  insert into public.tasks (organization_id, project_id, title, status, completed_at)
  values ('00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000401','Completed at insert','done','2000-01-01T00:00:00Z')
  returning completed_at
)
insert into pg_temp.rls_results
select 'task_insert_timestamp_owned', count(*)::integer from inserted
where completed_at > '2020-01-01T00:00:00Z'::timestamptz;

with inserted as (
  insert into public.project_milestones (organization_id, project_id, title, status, completed_at)
  values ('00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000401','Completed milestone at insert','completed','2000-01-01T00:00:00Z')
  returning completed_at
)
insert into pg_temp.rls_results
select 'milestone_insert_timestamp_owned', count(*)::integer from inserted
where completed_at > '2020-01-01T00:00:00Z'::timestamptz;

insert into pg_temp.rls_results
select 'owner_project_visibility', count(*)::integer from public.projects;

select set_config('request.jwt.claims','{"sub":"00000000-0000-4000-8000-000000000102","role":"authenticated"}',true);
with changed as (
  update public.tasks set status='in_progress'
  where id='00000000-0000-4000-8000-000000000501'
  returning 1
)
insert into pg_temp.rls_results select 'assigned_task_update', count(*)::integer from changed;

with changed as (
  update public.tasks set status='done'
  where id='00000000-0000-4000-8000-000000000501'
  returning completed_at
)
insert into pg_temp.rls_results
select 'completion_timestamp_set', count(*)::integer from changed where completed_at is not null;

with changed as (
  update public.tasks set status='todo'
  where id='00000000-0000-4000-8000-000000000501'
  returning completed_at
)
insert into pg_temp.rls_results
select 'completion_timestamp_cleared', count(*)::integer from changed where completed_at is null;

select extensions.throws_ok(
  'update public.tasks set title = ''Unauthorized task rename'' where id = ''00000000-0000-4000-8000-000000000501''',
  '42501',
  null,
  'assignee cannot edit task details'
);

select set_config('request.jwt.claims','{"sub":"00000000-0000-4000-8000-000000000104","role":"authenticated"}',true);
with changed as (
  update public.tasks set status='done'
  where id='00000000-0000-4000-8000-000000000501'
  returning 1
)
insert into pg_temp.rls_results select 'unassigned_task_update', count(*)::integer from changed;

with inserted as (
  insert into public.task_comments (organization_id,project_id,task_id,body)
  values ('00000000-0000-4000-8000-000000000201','00000000-0000-4000-8000-000000000401','00000000-0000-4000-8000-000000000501','RLS comment test')
  returning 1
)
insert into pg_temp.rls_results select 'member_comment_insert', count(*)::integer from inserted;

insert into pg_temp.rls_results
select 'project_scope_immutable', (not has_column_privilege('authenticated','public.projects','organization_id','UPDATE'))::integer;
insert into pg_temp.rls_results
select 'task_project_immutable', (not has_column_privilege('authenticated','public.tasks','project_id','UPDATE'))::integer;

select set_config('request.jwt.claims','{"sub":"00000000-0000-4000-8000-000000000105","role":"authenticated"}',true);
with changed as (
  update public.tasks set status='done'
  where id='00000000-0000-4000-8000-000000000502'
  returning 1
)
insert into pg_temp.rls_results select 'viewer_task_update', count(*)::integer from changed;

select extensions.throws_ok(
  'insert into public.task_comments (organization_id,project_id,task_id,body) values (''00000000-0000-4000-8000-000000000201'', ''00000000-0000-4000-8000-000000000401'', ''00000000-0000-4000-8000-000000000502'', ''Viewer should not comment'')',
  '42501',
  null,
  'viewer cannot insert task comments'
);

reset role;

select extensions.ok((select value=1 from pg_temp.rls_results where key='owner_project_visibility'), 'owner sees only projects from their organization');
select extensions.ok((select value=1 from pg_temp.rls_results where key='assigned_task_update'), 'assigned member can update their task');
select extensions.ok((select value=0 from pg_temp.rls_results where key='unassigned_task_update'), 'unassigned member cannot update another member task');
select extensions.ok((select value=1 from pg_temp.rls_results where key='member_comment_insert'), 'organization member can comment on a task');
select extensions.ok((select value=1 from pg_temp.rls_results where key='project_scope_immutable'), 'project organization scope cannot be changed');
select extensions.ok((select value=1 from pg_temp.rls_results where key='task_project_immutable'), 'task project scope cannot be changed');
select extensions.ok((select value=0 from pg_temp.rls_results where key='viewer_task_update'), 'viewer cannot update a task even when assigned');
select extensions.ok((select value=1 from pg_temp.rls_results where key='completion_timestamp_set'), 'database sets completed_at when a task becomes done');
select extensions.ok((select value=1 from pg_temp.rls_results where key='completion_timestamp_cleared'), 'database clears completed_at when a task is reopened');
select extensions.ok((select value=1 from pg_temp.rls_results where key='task_insert_timestamp_owned'), 'database owns task completion timestamps on insert');
select extensions.ok((select value=1 from pg_temp.rls_results where key='milestone_insert_timestamp_owned'), 'database owns milestone completion timestamps on insert');

select * from extensions.finish();
rollback;
