-- Record inserts, updates and deletes for core CRM entities.
create or replace function public.capture_nexus_audit_log()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_org_id uuid;
  v_entity_id uuid;
  v_before jsonb;
  v_after jsonb;
begin
  if tg_op = 'DELETE' then
    v_org_id := old.organization_id;
    v_entity_id := old.id;
    v_before := to_jsonb(old);
    v_after := null;
  elsif tg_op = 'INSERT' then
    v_org_id := new.organization_id;
    v_entity_id := new.id;
    v_before := null;
    v_after := to_jsonb(new);
  else
    v_org_id := new.organization_id;
    v_entity_id := new.id;
    v_before := to_jsonb(old);
    v_after := to_jsonb(new);
  end if;

  insert into public.audit_logs (organization_id, actor_id, action, entity_type, entity_id, before_data, after_data)
  values (v_org_id, auth.uid(), lower(tg_op), tg_table_name, v_entity_id, v_before, v_after);

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;

revoke all on function public.capture_nexus_audit_log() from public;

drop trigger if exists audit_leads_changes on public.leads;
create trigger audit_leads_changes after insert or update or delete on public.leads
for each row execute function public.capture_nexus_audit_log();

drop trigger if exists audit_deals_changes on public.deals;
create trigger audit_deals_changes after insert or update or delete on public.deals
for each row execute function public.capture_nexus_audit_log();

drop trigger if exists audit_customers_changes on public.customers;
create trigger audit_customers_changes after insert or update or delete on public.customers
for each row execute function public.capture_nexus_audit_log();
