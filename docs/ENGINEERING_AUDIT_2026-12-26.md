# Engineering audit and remediation log — 26 December 2026

This is a point-in-time record of the repository and connected Supabase project. It distinguishes confirmed live state, committed code, and changes that are still pending verification.

## Environment inspected

- Repository: `RezaIswandi77/nexus-business-intelligence`
- Product: Nexus Agency
- Branch under review: `feat/nexus-agency-task-workspace`
- Supabase project ref: `dbvnoanvupmgqkolffqt`
- Supabase status: `ACTIVE_HEALTHY`
- Database engine: PostgreSQL 17.12
- Live migration history: 23 applied versions at initial inspection; 24 after the remediation migration was applied.

## Confirmed findings

| Area | Finding | Risk |
| --- | --- | --- |
| Migration source control | Live migration `20261226063514_agency_project_templates` was applied but its SQL file was missing from Git. | Clean local resets could not reproduce the live schema. |
| Generated types | `types/database.ts` did not include the live project-template tables or source-template relationship. | TypeScript contract diverged from the database. |
| Task authorization | The assignee RLS policy allowed row updates, while column grants permitted edits to task details as well as status. | A direct API request could exceed the intended UI capability. |
| Completion metadata | Clients could supply `completed_at` during task and milestone updates/inserts. | Completion timestamps were not fully database-owned. |
| Workspace reads | Project/task workspace reads did not paginate. | Large workspaces could be truncated by the PostgREST row limit. |
| Task comments | Project details selected the oldest 150 comments. | Recent discussion could be omitted from the UI. |
| Workspace switching | The cross-project task overview did not guard against out-of-order requests. | A stale response could repopulate the view after a workspace change. |
| CRM summaries | Leads, deals, customers, and memberships were fetched with fixed limits. | CRM summary calculations could be based on partial data. |
| Template RPC | A SECURITY DEFINER project-template RPC was executable by authenticated users although the current UI did not call it. | Unnecessary exposed privileged API surface. |
| Auth configuration | Supabase advisors report leaked-password protection disabled and email OTP expiry above the recommended threshold. | Account-security hardening remains incomplete. |
| Documentation | README, architecture, roadmap, and migration notes described project delivery and migration history inaccurately. | Developers could make changes based on a false system model. |

## Changes committed to this branch

- Added pagination helpers for CRM and project/task workspace reads (500 rows per page).
- Changed task comment retrieval to the latest 150 comments, presented in chronological order.
- Added request sequencing and stale-state clearing to the task overview.
- Cleared project workspace state while a new workspace load is in progress.
- Regenerated `types/database.ts` from the connected live Supabase schema.
- Restored `20261226063514_agency_project_templates.sql` to Git so the migration chain can reproduce the live template schema.
- Added and applied `20261226112706_harden_task_updates_and_template_rpc.sql` to restrict assignee updates to status changes, make task/milestone completion timestamps database-owned, and revoke the unused template RPC grant.
- Added pgTAP regression assertions for task-field restrictions, database-owned task/milestone completion timestamps, and template RPC exposure.
- Renamed the npm package identity and lockfile root to `nexus-agency`.
- Updated the README, architecture notes, roadmap, production checklist, Supabase migration notes, and schema reference snapshot.

## Verification still pending

- [x] GitHub Actions web quality job passed for final audited commit `415f235` (npm install, npm audit, ESLint, TypeScript, production build).
- [x] GitHub Actions local Supabase migration reset and pgTAP job passed for final audited commit `415f235`.
- [x] CodeQL security analysis passed for final audited commit `415f235`.
- [x] Vercel preview reached READY for commit `415f235`; `/`, `/reset-password`, and `/invite` returned HTTP 200 with expected security headers.
- [x] The task-hardening migration was applied to the connected database as version `20261226112706`; constraints, triggers, and RPC grants were verified.
- [ ] Supabase security advisors are re-run after database hardening.
- [ ] Auth dashboard settings are manually updated and verified.
- [ ] Authenticated browser tests cover owner, admin, manager, sales, and viewer.
- [ ] Workspace switching is tested with two organizations and slow/out-of-order requests.
- [ ] Physical mobile and desktop visual QA is completed.

## Explicit non-goals of this pass

- No production deployment or PR merge.
- No destructive table/column renames.
- No client portal, invoicing, payments, or advanced analytics implementation.
- No claim that the product is production-ready.
