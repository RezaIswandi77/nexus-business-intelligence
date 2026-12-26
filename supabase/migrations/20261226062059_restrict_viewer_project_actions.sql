-- Keep read-only viewer memberships read-only in project delivery workflows.

drop policy if exists "managers or assignees update tasks" on public.tasks;
create policy "managers or active assignees update tasks" on public.tasks
for update to authenticated
using (
  private.is_org_member(organization_id)
  and (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    or (
      assignee_id = (select auth.uid())
      and private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role, 'sales'::public.member_role])
    )
  )
)
with check (
  private.is_org_member(organization_id)
  and (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    or (
      assignee_id = (select auth.uid())
      and private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role, 'sales'::public.member_role])
    )
  )
);

drop policy if exists "project members add task comments" on public.task_comments;
create policy "team members add task comments" on public.task_comments
for insert to authenticated
with check (
  private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role, 'sales'::public.member_role])
  and created_by = (select auth.uid())
);

drop policy if exists "authors or managers update task comments" on public.task_comments;
create policy "authors or managers update task comments" on public.task_comments
for update to authenticated
using (
  private.is_org_member(organization_id)
  and (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    or (
      created_by = (select auth.uid())
      and private.has_org_role(organization_id, array['sales'::public.member_role])
    )
  )
)
with check (
  private.is_org_member(organization_id)
  and (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    or (
      created_by = (select auth.uid())
      and private.has_org_role(organization_id, array['sales'::public.member_role])
    )
  )
);

drop policy if exists "authors or managers delete task comments" on public.task_comments;
create policy "authors or managers delete task comments" on public.task_comments
for delete to authenticated
using (
  private.is_org_member(organization_id)
  and (
    private.has_org_role(organization_id, array['owner'::public.member_role, 'admin'::public.member_role, 'manager'::public.member_role])
    or (
      created_by = (select auth.uid())
      and private.has_org_role(organization_id, array['sales'::public.member_role])
    )
  )
);
