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

drop trigger if exists trg_enforce_task_update_permissions on public.tasks;
create trigger trg_enforce_task_update_permissions
  before update on public.tasks
  for each row execute function private.enforce_task_update_permissions();

-- Template project creation is not exposed by the current application UI.
-- Keep the SECURITY DEFINER implementation dormant until the workflow is
-- shipped with dedicated integration tests and an explicit execute grant.
revoke execute on function public.create_project_from_template(uuid, uuid, text, text, date, numeric, text, uuid)
  from public, anon, authenticated;
