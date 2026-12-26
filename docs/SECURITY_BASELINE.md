# Security baseline

This document records repository controls and release requirements. It does not replace a threat model or penetration test.

## Current controls
- Browser, server, and middleware clients use only the Supabase publishable/anon key.
- Service-role credentials must never use a NEXT_PUBLIC_* variable.
- PostgreSQL RLS and tenant-scoped relationships are the authoritative data boundary.
- Middleware refreshes Supabase sessions and validates claims.
- Default browser security headers are configured in next.config.ts.
- CSV export escapes cells and prefixes formula-like string values.
- Auth callback rejects external and protocol-relative redirect destinations.
- The app is not intended for search-engine indexing.

## Rules for new agency modules
1. Every tenant-owned record must have a verified organization relationship; prefer composite foreign keys.
2. Every Supabase API table must have RLS and least-privilege grants.
3. Never trust organization IDs, user IDs, roles, prices, invoice totals, or payment states from the browser.
4. Client portal identities are separate from internal workspace memberships; access is explicit per client/project.
5. Internal notes, costs, margin, staff workload, and other clients' records are never exposed to portal queries.
6. Storage is private by default and authorization follows the parent project and client grant.
7. Sensitive actions are attributable and audited.
8. Validate inputs at trust boundaries and enforce invariants in PostgreSQL.
9. Keep secrets in server-side environment variables or Supabase secrets.
10. Webhook and payment events require idempotent processing.

## Headers
The Next.js config adds HSTS, nosniff, frame denial, a strict referrer policy, and a restrictive permissions policy.

A strict CSP is deferred until script/style/image/connect sources are inventoried and auth flows are tested. The current UI uses inline styling and Supabase browser connections; do not ship a CSP that breaks login or relies on broad wildcards.

## Release blockers
- [ ] Role matrix for owner, admin, project manager, member, and client.
- [ ] Cross-tenant read/write denial with independent organizations.
- [ ] Cross-client and cross-project portal denial.
- [ ] Private storage and authorized file downloads.
- [ ] Auth confirmation, recovery, invitation, and redirect allowlists.
- [ ] Leaked-password protection and short OTP lifetime in production.
- [ ] SMTP, delivery, throttling, and abuse protections.
- [ ] Monitoring and alerting without secrets or sensitive payloads.
- [ ] Backup retention and a successful restore drill.
- [ ] Data retention, export, deletion, and account offboarding.

Do not claim production readiness while critical gates remain unverified.
