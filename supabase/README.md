# Supabase setup and migration strategy

## Connected project

- Supabase project ref: `dbvnoanvupmgqkolffqt`
- Internal project name: `nexus-business-intelligence` (kept unchanged to avoid renaming the linked cloud project)
- Region: `ap-southeast-1`
- Database: PostgreSQL 17.12
- Last inspected state: `ACTIVE_HEALTHY`

The product name is Nexus Agency. The Supabase project ref and local CLI project slug are infrastructure identifiers, not user-facing product names.

## Migration state and source of truth

The connected database has **24 applied migration versions**. The repository contains the same 24 SQL migration files.

- `20261222051326_initial_nexus_schema.sql` is the squashed bootstrap baseline.
- The next 18 historical compatibility files preserve version numbers from the original database history; most are no-op markers by design.
- The later agency/security migrations are forward-only SQL.
- The live database already contained `20261226063514_agency_project_templates`, but its SQL file was missing from Git. The migration file has been reconstructed from the live schema and restored to the repository so clean resets can create the same tables, constraints, policies, grants, triggers, and template RPC.
- `20261226112706_harden_task_updates_and_template_rpc.sql` has been applied to the connected project. It restricts assignee task edits, makes task/milestone completion timestamps database-owned, and revokes authenticated execution of the unused privileged template RPC.

Do not edit the squashed baseline for ordinary feature work. Do not rewrite applied migration history. Every future schema change must be forward-only, reviewed, tested on a clean local reset, and committed as the exact SQL applied to the target database.

## Applied live migration versions

| Version | Name |
| --- | --- |
| 20261222051326 | initial_nexus_schema |
| 20261222051335 | nexus_rls_and_triggers |
| 20261222054635 | harden_auth_helpers_and_profile_bootstrap |
| 20261222054750 | move_rls_helpers_to_private_schema |
| 20261222054829 | tighten_tenant_relationships_and_membership_writes |
| 20261222054836 | optimize_rls_policy_evaluation |
| 20261222054907 | add_organization_audit_trail |
| 20261222100650 | audit_log_owner_admin_read_policy |
| 20261222100752 | remove_duplicate_audit_read_policy |
| 20261222102249 | workspace_member_management |
| 20261222102320 | harden_member_management_authorization |
| 20261222103426 | workspace_email_invitations |
| 20261222103446 | mark_workspace_invitation_accepted |
| 20261222104822 | grant_workspace_access_after_invite_confirmation |
| 20261226043808 | harden_exposed_security_definer_functions |
| 20261226044016 | accept_existing_workspace_invitations |
| 20261226044229 | enable_pgtap_database_tests |
| 20261226044255 | index_foreign_key_columns |
| 20261226045827 | revoke_anon_table_and_trigger_function_access |
| 20261226060807 | agency_project_engine |
| 20261226061831 | align_function_execute_grants |
| 20261226062059 | restrict_viewer_project_actions |
| 20261226063514 | agency_project_templates |
| 20261226112706 | harden_task_updates_and_template_rpc |

`20261226112706_harden_task_updates_and_template_rpc` is now applied remotely and committed locally. Check the connected migration history before applying or merging any further database change.

## Local development

Requirements: Node.js 22, npm, Supabase CLI, and Docker.

```bash
supabase start
supabase db reset
supabase status
```

Copy the local API URL and publishable/anon key from `supabase status` into the root `.env.local`.

Run the invitation Edge Function locally when testing email delivery:

```bash
supabase functions serve invite-workspace-member --env-file supabase/.env.local
```

Keep service-role credentials in the local function environment only, never in browser variables or committed files.

## Database tests

Run the full pgTAP suite against the local database:

```bash
supabase test db
```

GitHub Actions also starts a local Supabase stack, applies the committed migration chain, and runs pgTAP tests. The task-hardening migration adds regression coverage for:
- assignees changing task status but not task details;
- database-owned `completed_at` values;
- viewer read-only behavior;
- the unused project-template SECURITY DEFINER RPC not being callable by authenticated users.

## Adding a migration

1. Check the live migration list before creating a new migration.
2. Create the timestamped migration with `supabase migration new <descriptive_name>`.
3. Apply and test it against a clean local database reset.
4. Run `supabase test db` and the full web quality workflow.
5. Apply the reviewed SQL to the intended remote project only after verification.
6. Commit the exact SQL file and confirm local and remote migration histories are aligned.

Never use a local schema reset against the production project. Never paste service-role keys or database passwords into source control or chat.
