# Production readiness checklist

**Current status: not production-ready for real customer data.** The application is deployed and the core workflows are implemented, but several Auth settings and operational checks still need manual verification.

## Completed in the current engineering pass

- [x] Multi-workspace creation and switching.
- [x] Password recovery flow and callback handling.
- [x] Invitations for new and existing Auth accounts.
- [x] Invitation acceptance RPC checks email ownership, expiry, and status.
- [x] RLS and private-schema helper hardening.
- [x] Anonymous role table privileges revoked.
- [x] 33 pgTAP assertions pass.
- [x] Cross-tenant read/write, audit, invitation, and trigger smoke tests pass in rolled-back transactions.
- [x] 18 foreign-key lookup indexes added.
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

- [ ] Configure database backups / point-in-time recovery and perform a restore drill.
- [ ] Add production error monitoring and alerting.
- [ ] Define incident response, data retention, and account offboarding procedures.
- [ ] Review rate limits and email abuse protections before public launch.

Do not mark the project production-ready until these items have been tested and the Auth warnings are resolved.


## Live security scan — 2026-12-26

The connected Supabase project is ACTIVE_HEALTHY and PostgreSQL 17.12. The live advisory scan currently reports:
- [ ] **Leaked Password Protection Disabled** — enable in Supabase Auth security settings.
- [ ] **Auth OTP long expiry** — reduce email OTP expiry to 900 seconds (or no more than 3,600 seconds).

Tracking issue: https://github.com/RezaIswandi77/nexus-business-intelligence/issues/6

The 21 live migration versions match the squashed baseline plus forward-only agency/security migrations. All 10 current public application tables have RLS enabled. Projects, milestones, tasks, and task comments now exist with RLS. Client portal and finance domains are not yet implemented.

## Latest automated and preview checks

- [x] Main branch quality workflow passed on commit `7ce3fa0`.
- [x] CodeQL analysis passed on main.
- [x] Dependabot configured for npm and GitHub Actions.
- [x] Vercel preview build reached READY for commit `7ce3fa0`.
- [x] Preview smoke checks returned HTTP 200 for `/`, `/reset-password`, and `/invite`.
- [x] Preview response contained HSTS, nosniff, frame denial, Referrer-Policy, and Permissions-Policy headers.
- [ ] Authenticated role-by-role browser tests.
- [ ] Production Supabase Auth warnings resolved.
- [ ] Production deployment of the new foundation.
