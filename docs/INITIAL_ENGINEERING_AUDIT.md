# Nexus Agency — Initial Engineering Audit

**Audit date:** 2026-12-26  
**Repository:** `RezaIswandi77/nexus-business-intelligence`  
**Branch:** `main`  
**Audited commit:** `e4477ff443a01636771eabd242959b663957d1be`  
**Scope:** GitHub repository metadata, recursive source tree, package manifest, README, architecture notes, production checklist, Supabase setup notes, initial schema, security test file, application entry point, CI workflow, invitation Edge Function.

## 1. Executive assessment

The repository contains a deployed, active CRM foundation with multi-workspace identity, sales records, team membership, invitations, audit events, and organization-scoped database security. It is not yet an agency management platform.

The current state is suitable as a starting point for an incremental product evolution. A rewrite or technology migration is not justified by this inspection alone.

## 2. Verified technical baseline

| Area | Observed state |
| --- | --- |
| Framework | Next.js 15.5.31, React 19.1.1 |
| Language | TypeScript 5.9.2 |
| Data/auth | Supabase JS 2.114.0, Supabase SSR 0.12.7 |
| Runtime target | Node.js 22.x |
| Deployment | Vercel URL documented in README |
| CI | npm ci, npm audit, ESLint, tsc, production build |
| Database | PostgreSQL with RLS, Supabase Auth |
| Main UI | app/page.tsx, approximately 62,395 characters / 636 lines |
| Main UI complexity | One Dashboard component, 35 useState calls, 17 async functions |
| Existing database tables | activities, audit_logs, customers, deals, leads, memberships, organizations, profiles, sales_targets, workspace_invitations |
| Existing project domains | CRM/sales, workspace governance, identity, audit |
| Not found in baseline | projects, tasks, milestones, project templates, client portal access, approvals, invoices, payments, expenses |

## 3. Existing strengths documented in repository

- Multi-workspace membership and switching.
- Email/password auth, callback, and password recovery.
- Leads, customers, deals, activities, and sales targets.
- Team role management and invitations.
- Organization-scoped RLS and private-schema security helpers.
- Audit capture for selected lead, deal, and customer changes.
- 33 pgTAP assertions documented in architecture and README.
- CI includes dependency audit, lint, TypeScript, and production build.
- Explicit documentation of production gaps and migration strategy.

These are repository-documented capabilities. This audit did not independently execute the tests or authenticate into the production app.

## 4. Important caveats and risks

### R1 — Production readiness is not established
The production checklist still marks leaked-password protection, OTP expiry, SMTP, redirect allowlists, role-by-role E2E, backup/restore, monitoring, and incident response as incomplete. Do not store real client data until these are verified.

### R2 — Migration history is intentionally squashed
The initial migration is the executable bootstrap baseline. The following 18 migration files are no-op compatibility markers matching versions already applied to the live project. This is documented and must not be misrepresented as reconstructed historical migration deltas. Preserve the baseline and add forward-only migrations.

### R3 — Application UI is highly concentrated
The current dashboard is a single large client component with 35 state hooks and 17 async functions. This increases coupling and makes adding project, client portal, and finance workflows risky. Refactor incrementally with regression coverage.

### R4 — Product model is sales-centric
Current schema has leads, customers, deals, activities, and sales targets. Agency operations require project/task/milestone/client access/billing domains that do not currently exist in the baseline.

### R5 — Client identity and authorization require separate design
Existing membership roles (owner, admin, manager, sales, viewer) are internal workspace roles. Do not simply add a client role to this enum and grant workspace membership. Client portal authorization must be scoped to explicit client/project grants and tested against cross-client leakage.

### R6 — Invitation function uses a fixed product URL fallback
The Edge Function contains the current Vercel URL as a fallback and allowed origin. Production environment configuration should be reviewed before introducing client portal links or a custom domain.

### R7 — Build/test status not independently re-run in this audit
The workflow definition is present, but no new build, database reset, or browser E2E execution was performed in this inspection. Current green status must be verified from Actions before release decisions.

## 5. Architecture recommendation

- Keep Next.js, TypeScript, Supabase, and PostgreSQL for now.
- Retain organization-based tenancy and existing CRM data.
- Create domain modules incrementally; do not rewrite the entire dashboard at once.
- Introduce project/task/client portal/finance schemas through new timestamped forward migrations.
- Treat client portal access as a distinct authorization boundary.
- Add server-side authorization and RLS tests for every new domain.
- Keep finance explicitly operational rather than claiming accounting compliance.

## 6. Priority risk register

| Priority | Risk | Required action |
| --- | --- | --- |
| P0 | Production auth/operations incomplete | Verify settings, SMTP, monitoring, backup/restore |
| P0 | No complete role-based E2E suite | Add owner/admin/PM/member/client negative and positive tests |
| P0 | Large coupled dashboard | Incremental modularization with regression tests |
| P1 | Agency domain absent | Design project/task/client portal schema |
| P1 | Client access boundary absent | Separate client identities and project grants |
| P1 | Migration reset unverified | Clean Supabase reset and migration rehearsal |
| P2 | Integrations not implemented | Defer until core workflows and data model stabilize |

## 7. Audit conclusion

**Status: foundation exists; agency product not yet implemented; production readiness unverified and explicitly incomplete.**

The correct next step is not to add every agency feature immediately. First establish reproducible build/database tests and refactor the existing application enough to support new domains safely. Then implement agency CRM → project delivery → team collaboration → client portal → operational finance.


## 8. Live platform verification — 2026-12-26

The connected Supabase project was inspected after the repository changes:

- Project status: ACTIVE_HEALTHY.
- PostgreSQL: 17.12, region ap-southeast-1.
- Live migration history: 22 versions; matches the squashed baseline plus forward-only agency/security migrations.
- Current public application tables: 14; RLS is enabled on all 14.
- The live schema now includes projects, project_milestones, tasks, and task_comments. Client portal, invoices, payments, and expenses are not yet implemented.
- Existing membership enum remains owner, admin, manager, sales, viewer. The agency-specific role mapping must preserve existing memberships and should not add a client role to internal workspace membership.
- Supabase security checks report two unresolved Auth warnings: leaked-password protection is disabled and email OTP expiry exceeds the recommended one-hour threshold.
- No warning-level performance or database health issue was returned in the same advisory scan.
- These Auth settings are project configuration, not SQL migration work.

## 9. Latest application validation

- Main-branch quality workflow passed on commit `743363a`.
- Pull request #4 changes passed ESLint, TypeScript, dependency audit, and production build before merge.
- Pull request #5 added Dependabot and CodeQL; both PR workflows passed before merge.
- Main-branch quality workflow passed on commit `7ce3fa0`.
- Main-branch CodeQL analysis completed successfully.
- Vercel preview deployment for `7ce3fa0` reached READY.
- HTTP smoke checks returned 200 for `/`, `/reset-password`, and `/invite`; the expected Indonesian document language, noindex metadata, and configured security headers were present.
- These smoke checks do not authenticate a user or validate protected data workflows.
- The preview was not promoted to production. The current production deployment remains on an earlier commit until a deliberate production release is approved.

## 10. Updated conclusion

The application foundation has improved and the preview deployment is healthy, but Nexus Agency is not workplace-ready. The two live Auth warnings, lack of agency project domains, missing client portal, lack of role-based browser E2E, and incomplete operational recovery remain release blockers.


## 11. Agency project schema — 2026-12-26

Migrations `20261226060807_agency_project_engine`, `20261226061831_align_function_execute_grants`, and `20261226062059_restrict_viewer_project_actions` were applied to the connected Supabase project and matching files are tracked in the feature branch.

New tables:
- `projects` linked to existing customers with same-organization composite foreign keys.
- `project_milestones` linked to projects.
- `tasks` with same-organization assignee constraints and same-project subtask constraints.
- `task_comments` linked to a task, project, and organization.

All four tables have RLS enabled. Anonymous table access is revoked. Authenticated users receive only the required table privileges and narrow column-level UPDATE grants; organization and parent relationship columns cannot be updated through ordinary table UPDATE requests. Project, milestone, and task changes are captured by the existing audit trigger.

A rollback-only SQL integration exercise created temporary test identities and two organizations, then verified:
- An organization owner sees only the organization's project rows.
- An assigned member can update the assigned task.
- An unassigned member cannot update that task.
- A non-manager cannot create a project.
- Organization and project relationship columns do not have UPDATE privileges.
- A member can add a task comment.

All test fixtures were rolled back. This is an ad hoc database verification, not yet a committed repeatable CI integration test. A 42-assertion pgTAP metadata/security test and an 8-assertion tenant/assignment RLS integration test are tracked in the feature branch. The legacy function privilege suite has been expanded to 51 assertions.


## 12. Migration parity correction — 2026-12-26

A clean local Supabase reset exposed five failures in the legacy 33-assertion security suite. The squashed bootstrap baseline had not reproduced several function EXECUTE grants that existed in the live database; two later migration files were no-op compatibility markers. A forward-only migration, `20261226061831_align_function_execute_grants.sql`, now explicitly restores the intended RPC/RLS-helper grants and revokes direct API-role execution from trigger functions. The legacy security suite passes against the live database after this migration. The new clean-reset CI run must confirm parity before merge.


The viewer role is explicitly read-only in project delivery: viewers can read project/task data but cannot update tasks even if incorrectly assigned, and cannot create, edit, or delete task comments. This is enforced in RLS, not only hidden in the UI.
