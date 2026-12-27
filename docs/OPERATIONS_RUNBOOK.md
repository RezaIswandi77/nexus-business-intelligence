# Nexus Agency — Production Operations Runbook

**Status:** operational procedure draft. This document does not mean backups, alerts, or restore drills are already configured.

## 1. Recovery objectives

Initial targets for a small agency deployment (confirm before production launch):

- **RPO:** no more than 24 hours of database changes lost.
- **RTO:** restore core application access within 4 hours.
- Use point-in-time recovery (PITR) where the active Supabase plan supports it and the retention window is sufficient.
- Keep a separate backup/export of Supabase Storage objects. A PostgreSQL database backup is not a substitute for backing up object contents.
- Record Auth settings, redirect allowlist, Edge Function configuration/secrets, Vercel environment-variable names, and DNS configuration in a secure operational inventory. Never put secret values in this repository.

## 2. Backup configuration checklist

Before production data is accepted:

1. In Supabase Dashboard, open the project's **Database → Backups** page.
2. Confirm the active plan's automatic backup frequency and retention period.
3. Enable PITR if it is available and its retention meets the approved RPO.
4. Export or otherwise back up Storage objects separately; verify that object metadata and actual object bytes can both be recovered.
5. Keep recovery credentials and exports outside the application repository, encrypted and access-restricted.
6. Record the backup timestamp, retention, storage location, and responsible operator in the private operations log.
7. Re-check backup status after plan changes, project transfers, and major schema releases.

Do not assume that a successful database backup includes Storage files, Auth provider configuration, Edge Function secrets, or Vercel environment variables.

## 3. Restore drill (non-production target only)

Never run a restore drill against the live production project.

1. Create or select an isolated Supabase recovery project.
2. Restore the selected backup/PITR point into that isolated project using the Supabase Dashboard's documented restore workflow.
3. Verify the restored PostgreSQL version, extensions, schemas, tables, constraints, indexes, functions, triggers, grants, and RLS policies.
4. Restore Storage objects and verify object counts plus representative downloads/checksums.
5. Reapply or verify Auth provider settings, redirect URLs, SMTP, Edge Function deployments/secrets, and Vercel environment variables using the secure operational inventory.
6. Point a non-production Vercel preview at the recovery project; never point production traffic at it during the drill.
7. Run authentication, workspace isolation, CRM CRUD, invitation, and project/task smoke tests.
8. Record the selected restore point, elapsed restore time, missing components, test results, and corrective actions.
9. Delete the isolated recovery project only after evidence has been retained and the owner approves cleanup.

A restore drill is complete only when the application works against the recovered database and required non-database services have also been restored.

## 4. Monitoring and alerting

Current baseline check performed on 2026-12-27: Vercel reported no runtime error clusters for the production project during the preceding 7 days. This is an observation, not proof that alerting is configured.

Configure and verify alerts for:

- Vercel production runtime exceptions and elevated 5xx rates.
- Supabase project health, database availability, CPU/memory/storage pressure, and connection saturation.
- Auth sign-in, invite, password recovery, and email delivery failures.
- Repeated rate-limit/security events and abnormal request volume.

Route alerts to an actively monitored owner channel. Define a primary responder and backup responder. Test an alert end-to-end before launch.

## 5. Incident response

1. **Triage:** record start time, affected routes/workspaces, severity, and customer impact.
2. **Contain:** disable a faulty feature, revoke compromised credentials, or block abusive traffic as appropriate.
3. **Preserve evidence:** retain relevant Vercel request IDs/logs, Supabase logs, deployment SHA, and timestamps. Do not copy secrets or customer records into public issues.
4. **Recover:** roll back the application deployment or restore into an isolated project first. Production data restoration requires explicit owner approval.
5. **Validate:** test authentication, tenant isolation, read/write operations, and key business workflows.
6. **Communicate:** notify affected customers with factual impact and recovery status.
7. **Learn:** document root cause, timeline, data loss (if any), and preventive actions.

## 6. Release and database migration safety

- Every schema change must have a versioned SQL migration committed before merge.
- The live migration history and repository migration filenames must match.
- Run clean local Supabase startup, `supabase db reset`, and pgTAP in CI.
- Review DDL for locks, table rewrites, data loss, and rollback limitations before applying to production.
- Apply production migrations before deploying application code that depends on them, unless a backwards-compatible expand/contract rollout is used.
- Do not treat a green build as proof of tenant isolation or production readiness.

## 7. Evidence log

| Date | Evidence | Status |
|---|---|---|
| 2026-12-27 | Supabase project reports ACTIVE_HEALTHY; 25 migration versions listed. | Verified |
| 2026-12-27 | Supabase performance checks report no unindexed foreign keys after migration `20261227002527`. | Verified |
| 2026-12-27 | Vercel production runtime error query for the preceding 7 days returned no error clusters. | Verified observation |
| Pending | Backup retention/PITR configuration confirmed in Supabase Dashboard. | Not verified |
| Pending | Isolated restore drill completed, including Storage and Auth configuration. | Not performed |
| Pending | Production alert delivery tested end-to-end. | Not verified |
