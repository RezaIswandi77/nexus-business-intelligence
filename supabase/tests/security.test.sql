begin;

select extensions.plan(18);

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

select * from extensions.finish();
rollback;
