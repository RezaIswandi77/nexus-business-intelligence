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

**Verified plan at 2026-12-27:** the Supabase organization is on the Free plan. Supabase documentation states that automatic daily database backups are provided for Pro, Team, and Enterprise projects; Free projects should regularly export data with the Supabase CLI and keep off-site copies. PITR is a paid add-on for Pro, Team, and Enterprise, so it is not currently an available recovery control for this project.

For the current Free plan:

1. Generate a logical database export using the official [Supabase backup and restore guide](https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore). The documented workflow exports roles, schema, and data separately using `supabase db dump`.
2. Use the documented commands and the project's database connection string. Do not paste the connection string or database password into GitHub, chat, or this repository.
3. Store encrypted exports in a private off-site location with access restricted to the project owner. Do not commit exports: data dumps can contain customer records, Auth password hashes, MFA secrets, and refresh tokens.
4. Back up Storage object bytes separately. Database dumps do not include Storage object contents; metadata alone is not a file backup.
5. Record the export date, destination, checksum, and responsible operator in a private operations log.
6. Repeat the export on a schedule appropriate to the RPO. Until automation is configured, a weekly export is the minimum proposed operational cadence, with a fresh export before each production schema release.

If the project is upgraded to Pro or above, confirm the scheduled backup retention in **Database → Backups** and separately evaluate PITR cost. Do not enable PITR without reviewing its recurring cost.

Do not assume that a database export includes Storage objects, Auth provider configuration, Edge Function secrets, Vercel environment variables, or DNS settings.

## 3. Restore drill (non-production target only)

On the current Free plan there is no scheduled-backup restore point to drill against by default. First create the logical export described above, then restore it into a separate, disposable Supabase project or isolated PostgreSQL/Supabase environment. Never test restoration against the live project. A separate recovery project may incur charges; check its quoted cost before creating it.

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

Current baseline check performed on 2026-12-27: Vercel reported no runtime error clusters for the production project during the preceding 7 days. This is an observation, not proof that alerting is configured. The Supabase organization is on the Free plan; do not assume paid log-drain or monitoring features are available.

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
| 2026-12-27 | Supabase organization plan verified as Free; automatic daily backups and PITR are not included in the current plan. | Verified limitation |
| Pending | Encrypted CLI logical export and separate Storage object export completed off-site. | Not performed |
| Pending | Isolated restore drill completed from the Free-plan logical export, including Storage and Auth configuration. | Not performed |
| Pending | Production alert delivery tested end-to-end. | Not verified |
