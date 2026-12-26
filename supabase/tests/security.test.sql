begin;

select extensions.plan(51);

select extensions.ok(
  not has_function_privilege('anon', 'public.manage_workspace_member(uuid,text,public.member_role)', 'EXECUTE'),
  'anon cannot execute the workspace member RPC'
);
select extensions.ok(
  has_function_privilege('authenticated', 'public.manage_workspace_member(uuid,text,public.member_role)', 'EXECUTE'),
  'authenticated users can execute the workspace member RPC'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.accept_workspace_invitation(uuid)', 'EXECUTE'),
  'anon cannot accept workspace invitations'
);
select extensions.ok(
  has_function_privilege('authenticated', 'public.accept_workspace_invitation(uuid)', 'EXECUTE'),
  'authenticated users can accept workspace invitations'
);
select extensions.ok(
  not has_function_privilege('anon', 'private.capture_nexus_audit_log()', 'EXECUTE'),
  'anon cannot execute the private audit trigger function'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'private.capture_nexus_audit_log()', 'EXECUTE'),
  'authenticated users cannot execute the private audit trigger function directly'
);
select extensions.ok(
  not has_function_privilege('anon', 'private.manage_workspace_member(uuid,text,public.member_role)', 'EXECUTE'),
  'anon cannot execute the private member-management function'
);
select extensions.ok(
  has_function_privilege('authenticated', 'private.manage_workspace_member(uuid,text,public.member_role)', 'EXECUTE'),
  'authenticated users can reach the private function only through its guarded wrapper'
);

select extensions.ok(
  not has_function_privilege('anon', 'private.accept_workspace_invitation(uuid)', 'EXECUTE'),
  'anon cannot execute the private invitation acceptance function'
);
select extensions.ok(
  has_function_privilege('authenticated', 'private.accept_workspace_invitation(uuid)', 'EXECUTE'),
  'authenticated users can execute the guarded private invitation function'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.bootstrap_organization_owner()', 'EXECUTE'),
  'anon cannot execute the organization bootstrap trigger function'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.bootstrap_organization_owner()', 'EXECUTE'),
  'authenticated users cannot execute the organization bootstrap trigger function directly'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.capture_org_audit_event()', 'EXECUTE'),
  'anon cannot execute the organization audit trigger function'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.capture_org_audit_event()', 'EXECUTE'),
  'authenticated users cannot execute the organization audit trigger function directly'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.handle_new_user_profile()', 'EXECUTE'),
  'anon cannot execute the profile bootstrap trigger function'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.handle_new_user_profile()', 'EXECUTE'),
  'authenticated users cannot execute the profile bootstrap trigger function directly'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.mark_workspace_invitation_accepted()', 'EXECUTE'),
  'anon cannot execute the invitation trigger function'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.mark_workspace_invitation_accepted()', 'EXECUTE'),
  'authenticated users cannot execute the invitation trigger function directly'
);
select extensions.ok(
  not has_function_privilege('service_role', 'private.capture_nexus_audit_log()', 'EXECUTE'),
  'service_role cannot execute the audit trigger function directly'
);
select extensions.ok(
  not has_function_privilege('service_role', 'public.set_updated_at()', 'EXECUTE'),
  'service_role cannot execute the timestamp trigger function directly'
);
select extensions.ok(
  has_function_privilege('service_role', 'public.accept_workspace_invitation(uuid)', 'EXECUTE'),
  'service_role retains invitation RPC access'
);
select extensions.ok(
  has_function_privilege('service_role', 'public.manage_workspace_member(uuid,text,public.member_role)', 'EXECUTE'),
  'service_role retains member-management RPC access'
);
select extensions.ok(
  not has_function_privilege('anon', 'private.has_org_role(uuid,public.member_role[])', 'EXECUTE'),
  'anon cannot execute the private role helper'
);
select extensions.ok(
  has_function_privilege('authenticated', 'private.has_org_role(uuid,public.member_role[])', 'EXECUTE'),
  'authenticated users can execute the private role helper used by RLS'
);
select extensions.ok(
  not has_function_privilege('anon', 'private.is_org_member(uuid)', 'EXECUTE'),
  'anon cannot execute the private organization membership helper'
);
select extensions.ok(
  has_function_privilege('authenticated', 'private.is_org_member(uuid)', 'EXECUTE'),
  'authenticated users can execute the private membership helper used by RLS'
);

select extensions.ok((select relrowsecurity from pg_class where oid = 'public.organizations'::regclass), 'organizations has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.profiles'::regclass), 'profiles has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.memberships'::regclass), 'memberships has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.customers'::regclass), 'customers has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.leads'::regclass), 'leads has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.deals'::regclass), 'deals has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.activities'::regclass), 'activities has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.sales_targets'::regclass), 'sales_targets has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.audit_logs'::regclass), 'audit_logs has RLS enabled');
select extensions.ok((select relrowsecurity from pg_class where oid = 'public.workspace_invitations'::regclass), 'workspace_invitations has RLS enabled');

select extensions.ok(not has_table_privilege('anon', 'public.organizations', 'SELECT'), 'anon cannot read organizations');
select extensions.ok(not has_table_privilege('anon', 'public.profiles', 'SELECT'), 'anon cannot read profiles');
select extensions.ok(not has_table_privilege('anon', 'public.memberships', 'SELECT'), 'anon cannot read memberships');
select extensions.ok(not has_table_privilege('anon', 'public.customers', 'SELECT'), 'anon cannot read customers');
select extensions.ok(not has_table_privilege('anon', 'public.leads', 'SELECT'), 'anon cannot read leads');
select extensions.ok(not has_table_privilege('anon', 'public.deals', 'SELECT'), 'anon cannot read deals');
select extensions.ok(not has_table_privilege('anon', 'public.activities', 'SELECT'), 'anon cannot read activities');
select extensions.ok(not has_table_privilege('anon', 'public.sales_targets', 'SELECT'), 'anon cannot read sales targets');
select extensions.ok(not has_table_privilege('anon', 'public.audit_logs', 'SELECT'), 'anon cannot read audit logs');
select extensions.ok(not has_table_privilege('anon', 'public.workspace_invitations', 'SELECT'), 'anon cannot read workspace invitations');
select extensions.ok(not has_function_privilege('anon', 'public.set_updated_at()', 'EXECUTE'), 'anon cannot execute the timestamp trigger function');
select extensions.ok(not has_function_privilege('authenticated', 'public.set_updated_at()', 'EXECUTE'), 'authenticated users cannot execute the timestamp trigger function directly');
select extensions.ok(not exists (
  select 1
  from pg_proc as p
  join pg_namespace as n on n.oid = p.pronamespace
  cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) as acl
  where n.nspname = 'public'
    and p.proname = 'set_updated_at'
    and acl.grantee = 0
    and acl.privilege_type = 'EXECUTE'
), 'timestamp trigger function is not executable by PUBLIC');
select extensions.ok(has_table_privilege('authenticated', 'public.leads', 'SELECT'), 'authenticated users retain lead access');
select extensions.ok(has_table_privilege('service_role', 'public.leads', 'INSERT'), 'service_role retains lead write access');

select * from extensions.finish();
rollback;
