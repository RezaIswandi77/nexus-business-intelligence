# Supabase setup and migration strategy

## Migration baseline

The live Supabase project has 19 applied migration versions. The original historical SQL deltas were not all present in the Git repository, so the migration directory has been normalized to a squashed-baseline strategy:

- `20261222051326_initial_nexus_schema.sql` contains the current schema: tables, constraints, indexes, functions, RLS, policies, triggers, and grants.
- The next 18 migration files are intentionally no-op compatibility markers. They preserve the exact version numbers already recorded by the live Supabase project.
- The baseline was applied to an isolated temporary schema inside a transaction and smoke-tested for table creation, audit triggers, invitation acceptance, and RLS membership access. The transaction was rolled back afterward.
- `schema_snapshot.sql` is a readable point-in-time reference. The executable bootstrap baseline is the migration file.

This is a squashed baseline, not a reconstruction of the original historical changes. Do not move the baseline version or turn the compatibility markers back into partial historical scripts.

## Applied version history

| Version | Name |
| --- | --- |
| 20261222051326 | initial_nexus_schema (squashed baseline) |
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

The local migration filenames now match the 19 versions applied to the live project. The later marker files intentionally execute only `select 1;` because the baseline already contains their final schema state.

## Local development

Requirements: Supabase CLI and Docker.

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

The function requires the standard Supabase environment variables and uses `APP_URL` when provided; otherwise it falls back to the production app URL. Keep service-role credentials in the local function environment only, never in browser variables or committed files.

## Database tests

Run the pgTAP suite against the local database:

```bash
supabase test db
```

The suite currently contains 33 assertions covering function grants, anonymous table access, and RLS enablement. Cross-tenant read/write isolation, audit trigger behavior, invitation acceptance, and trigger-function privilege revocation have also been smoke-tested in rolled-back transactions.

## Adding a migration

Do not edit the squashed baseline for ordinary feature work. Add a new timestamped migration after `20261226045827`, apply it to the target database, and commit the exact same SQL file. Check `supabase migration list` before pushing to confirm local and remote versions are aligned.
