# Nexus Agency — Engineering Roadmap

**Product target:** digital, web-development, and digital-marketing agencies with 2–15 internal team members.  
**Delivery strategy:** foundation → agency workflow MVP → controlled pilot → production hardening → expansion.

## Current baseline (verified from repository)
- Next.js 15, React 19, TypeScript, Supabase Auth/PostgreSQL/RLS.
- Existing entities: organizations, memberships, profiles, leads, customers, deals, activities, sales_targets, audit_logs, workspace_invitations.
- Existing main UI is concentrated in `app/page.tsx` (about 62 KB / 636 lines; one Dashboard component and 35 useState calls at audit time).
- No project, task, client portal, invoice, payment, or expense domain tables were found in the current migration baseline.
- Existing README explicitly says production use with real customer data is not yet safe.
- Migration directory uses one squashed bootstrap baseline and 18 no-op compatibility markers. Preserve this strategy; add forward-only migrations.

## Phase 0 — Repository and system audit
**Status: initial inspection completed; runtime validation remains open.**
- [x] Confirm repository, default branch, access, dependency manifest, source tree.
- [x] Inspect architecture, production checklist, Supabase migration notes, baseline schema, security tests, invitation Edge Function.
- [x] Identify current domains and large application entry point.
- [ ] Run current CI/build and inspect latest workflow result.
- [ ] Verify production Auth configuration, backup/restore, SMTP, monitoring.
- [ ] Validate clean local database reset from the committed baseline.
- [ ] Complete role-by-role and cross-tenant browser E2E tests.
- [ ] Produce final risk register based on live verification.

**Exit:** repeatable baseline and prioritized defects with evidence.

## Phase 1 — Architecture refactoring
- Extract application shell, navigation, dashboard, CRM pages, forms, tables, and dialogs into modules.
- Separate data-access functions from presentation.
- Add shared validation schemas and typed domain contracts.
- Standardize loading, empty, error, and success states.
- Establish test conventions and fixtures.
- Avoid a risky full rewrite; migrate incrementally while preserving behavior.

**Exit:** existing workflows pass regression tests and domain modules have clear boundaries.

## Phase 2 — Agency CRM
- Rename product language from sales-only workspace to agency workspace.
- Add client companies and client contacts with deduplication rules.
- Add configurable pipeline stages and deal loss reasons.
- Add lead/deal ownership and follow-up reminders.
- Implement won-deal → client/project conversion contract.
- Preserve existing leads/customers/deals data through forward migrations.

**Exit:** complete lead-to-won-client workflow with tenant and role tests.

## Phase 3 — Project and task engine
**Status: database foundation applied; user interface is under review.**
- [x] Add tenant-scoped projects linked to existing customers.
- [x] Add milestones, tasks, subtasks, and task comments.
- [x] Add RLS, composite tenant foreign keys, audit triggers, and column-level update grants.
- [x] Generate database TypeScript types from the live schema.
- [ ] Add project templates and starter workflows.
- [ ] Complete project/task UI and browser regression tests.
- Add web-development and digital-marketing starter templates.
- Support fixed-price and retainer project types.
- Add project board, list, and detail views.
- Add deadline and status calculations with documented rules.

**Exit:** PM can create, plan, assign, track, and complete a project.

## Phase 4 — Team collaboration
- Add project-manager role and granular permission matrix.
- Add notifications, reminders, and activity feed.
- Add workload overview suitable for a 2–15 person team.
- Record material changes in audit trail.

**Exit:** internal team can coordinate work without relying on a separate task tracker for the core project lifecycle.

## Phase 5 — Client portal
- Add client identity and explicit project-level access grants.
- Add client-safe project view, milestones, deliverables, feedback, revision requests, and approvals.
- Add private file storage and access checks.
- Add negative E2E tests for cross-client access and internal-note leakage.

**Exit:** client can follow and approve their own project without seeing internal agency data.

## Phase 6 — Finance and agency intelligence
- Add quotations, invoices, invoice items, payments, expenses, and project budgets.
- Derive balances and payment states from persisted records.
- Add revenue, receivables, project margin estimates, pipeline, and delivery health dashboards.
- Document metric definitions and test calculations.

**Exit:** owner can reconcile project-level billing and understand delivery/receivable status from source records.

## Phase 7 — Integrations and automation
- Add reliable email notifications and event delivery.
- Add official WhatsApp Business integration only after consent, provider, cost, and data-handling decisions.
- Add idempotent webhook handling and retry/dead-letter strategy.
- Add limited rule-based automation after core workflows stabilize.

**Exit:** external integrations are observable, retry-safe, and do not create duplicate business records.

## Phase 8 — Production readiness and pilot
- Complete security review, dependency updates, rate limits, and abuse controls.
- Add error monitoring, structured logs, alerting, and operational runbooks.
- Verify backups and restore from backup.
- Complete auth email/redirect/OTP configuration.
- Run desktop/mobile browser E2E tests.
- Onboard one real agency with 2–15 team members for 4–8 weeks.
- Measure adoption, workflow completion, support incidents, and data integrity.

**Exit:** no unresolved critical/high severity issues; successful recovery drill; pilot users complete core work consistently; explicit go/no-go review.

## Release gates
1. No phase is complete solely because code compiles.
2. Every database change is a forward-only migration and is tested against a clean reset.
3. Every tenant-owned feature includes positive and negative RLS tests.
4. Every role-sensitive workflow includes authorization tests.
5. Every user-facing workflow includes loading, empty, error, and success behavior.
6. No production-ready claim before operational and pilot gates pass.

## Immediate next actions
1. Establish CI status and clean build evidence.
2. Create a repeatable local Supabase reset/test path.
3. Extract the existing monolithic dashboard incrementally.
4. Agree the role/permission matrix and tenant/client access model.
5. Implement the first agency domain migration only after the schema design review.
