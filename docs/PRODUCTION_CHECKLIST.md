# Production readiness checklist

**Current status: not production-ready for real customer data.** The application is deployed and the core workflows are implemented, but several Auth settings and operational checks still need manual verification.

## Completed in the current engineering pass

- [x] Multi-workspace creation and switching.
- [x] Password recovery flow and callback handling.
- [x] Invitations for new and existing Auth accounts.
- [x] Invitation acceptance RPC checks email ownership, expiry, and status.
- [x] RLS and private-schema helper hardening.
- [x] Anonymous role table privileges revoked.
- [x] Current project-delivery pgTAP regression suite passes on the updated migration chain (CI verified on PR head `d1171847`; re-run after subsequent application-code changes).
- [x] Cross-tenant read/write, audit, invitation, and trigger smoke tests pass in rolled-back transactions.
- [x] 18 CRM foreign-key lookup indexes added in the initial database hardening pass.
- [x] Added 13 project-domain foreign-key indexes in migration `20261227002527_index_project_domain_foreign_keys`; the live Supabase performance linter no longer reports unindexed foreign keys.
- [x] Generated Supabase TypeScript types wired into browser, server, and middleware clients.
- [x] Dependency audit is enforced in CI; current audit reports zero vulnerabilities.
- [x] CI runs `npm ci`, audit, ESLint, TypeScript, and production build.
- [x] Production deployment is available at https://nexus-business-intelligence-weld.vercel.app.

## Manual Supabase Auth configuration

In Supabase Dashboard → Authentication → Security / URL Configuration:

- [ ] Enable leaked-password protection.
- [ ] Set OTP expiry to 3,600 seconds or less; 900 seconds is the target.
- [ ] Configure a production SMTP provider and verify delivery to new and existing accounts.
- [ ] Confirm the redirect allowlist includes:
  - `http://localhost:3000/**`
  - `https://nexus-business-intelligence-weld.vercel.app/**`
- [ ] Confirm the production Site URL is the deployed app URL.
- [ ] Confirm the Edge Function `APP_URL` secret, if set, matches the production app URL.

The current Supabase security advisor still reports the leaked-password protection and long OTP-expiry settings. These cannot be changed through the connected database migration path.

## End-to-end validation still required

- [ ] Test owner, admin, manager, sales, and viewer permissions through the UI.
- [ ] Test two unrelated organizations with separate accounts.
- [ ] Test sign-up confirmation, login, logout, password recovery, and expired links.
- [ ] Test invitations for a brand-new email and an already-registered account.
- [ ] Test workspace switching and creation with users belonging to several organizations.
- [ ] Test CSV exports and all CRUD flows on mobile and desktop.

## Operations still required

Operational procedures are documented in [docs/OPERATIONS_RUNBOOK.md](OPERATIONS_RUNBOOK.md). The runbook is a procedure, not evidence that backup retention, PITR, restore, or alert delivery have been configured and tested.

- [ ] Configure database backups / point-in-time recovery and perform a restore drill.
- [ ] Add production error monitoring and alerting.
- [ ] Define incident response, data retention, and account offboarding procedures.
- [ ] Review rate limits and email abuse protections before public launch.

Do not mark the project production-ready until these items have been tested and the Auth warnings are resolved.


## Live security and performance scan — 2026-12-27

The connected Supabase project is ACTIVE_HEALTHY and PostgreSQL 17.12. The organization is on the Free plan. Supabase documents automatic daily backups for Pro/Team/Enterprise only, and PITR as a paid add-on for those plans; on Free, an off-site CLI export and separate Storage object backup are required. Leaked-password protection is also Pro-plan-and-above. The live advisory scan currently reports:
- [ ] **Leaked Password Protection Disabled** — enable in Supabase Auth security settings.
- [ ] **Auth OTP long expiry** — reduce email OTP expiry to 900 seconds (or no more than 3,600 seconds).
- [x] **Public template RPC security-definer warning** — authenticated and anonymous execution has been revoked because the current UI does not call this RPC.

Tracking issue: https://github.com/RezaIswandi77/nexus-business-intelligence/issues/6

The live database currently has 25 applied migration versions. Repository migration files include the matching SQL for each applied version, including `20261227002527_index_project_domain_foreign_keys`. The previously missing `20261226063514_agency_project_templates` migration has been restored. `20261226112706_harden_task_updates_and_template_rpc` is applied: task-field authorization is enforced, task/milestone completion timestamps are database-owned, and the unused template RPC is no longer executable by API roles. RLS is enabled on the project, milestone, task, comment, and template tables. Client portal and finance domains are not implemented.

## Latest automated and preview checks

- [x] GitHub Actions includes dependency audit, ESLint, TypeScript, production build, local Supabase migration reset, and pgTAP tests.
- [x] CodeQL and Dependabot workflows are configured.
- [x] GitHub Actions passed on PR head `d1171847`: dependency audit, ESLint, TypeScript, production build, clean Supabase migration reset, and pgTAP.
- [x] GitHub Actions dependency audit, lint, TypeScript, production build, clean migration reset, and pgTAP passed on PR head `0806f60` (before the latest database-index migration commit); CI must pass again on the current head before merge.
- [x] CodeQL security analysis passed on commit `415f235`.
- [x] Vercel preview reached READY; `/`, `/reset-password`, and `/invite` returned HTTP 200 with HSTS, nosniff, frame denial, Referrer-Policy, and Permissions-Policy headers.
- [ ] Verify the updated preview with authenticated owner, manager, sales, and viewer accounts.
- [ ] Authenticated role-by-role browser tests.
- [ ] Production Supabase Auth warnings resolved.
- [ ] Production deployment of the new foundation.


## Live database index follow-up — 2026-12-27

- [x] Investigated all public foreign keys against actual index definitions instead of relying only on the linter count.
- [x] Added 13 child-side indexes for project, milestone, template, task, and task-comment foreign keys. Existing organization-first indexes were retained because they serve different application query patterns.
- [x] Re-ran the Supabase performance checks: no remaining `unindexed_foreign_keys` findings. Informational `unused_index` findings remain; these are not treated as deletion candidates because the project tables have low/limited traffic and several indexes are required for referential integrity.
- [ ] Verify the new migration from a clean local Supabase reset and pgTAP in GitHub Actions on the latest PR head.

The Auth warnings, production SMTP/redirect verification, backup/restore drill, monitoring/alerting, authenticated role-based E2E, and operational incident procedures remain open. No production deployment was performed during this pass.
