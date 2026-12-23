# ADR 0001: Database-Backed Audit Trail and Workspace Governance

- **Status:** Accepted (implementation present; automated security coverage remains pending)
- **Date:** 2026-12-24
- **Scope:** Nexus Business Intelligence
- **Decision owners:** Project maintainer

## Context

Nexus is a workspace-oriented sales application. Changes to important CRM records need a traceable history, while membership and invitation operations must be restricted to authorized workspace roles.

A UI-only permission check is insufficient: requests can bypass the interface. The database and privileged server-side operations therefore form important enforcement boundaries.

## Decision

### 1. Capture selected CRM changes in PostgreSQL

A PostgreSQL trigger function, `public.capture_nexus_audit_log()`, records INSERT, UPDATE, and DELETE operations on:

- `leads`
- `deals`
- `customers`

Each audit row stores the organization, authenticated actor when available, operation, table/entity identity, and before/after row snapshots. The trigger function is `SECURITY DEFINER`, fixes its search path to `public, pg_temp`, and has execution revoked from `PUBLIC`.

Audit-log reads are restricted by an RLS SELECT policy to authenticated workspace owners and admins through `private.has_org_role(...)`.

### 2. Centralize sensitive membership changes

The `public.manage_workspace_member(...)` database function performs role changes and member removal. It checks that the caller is authenticated, belongs to the target organization, and has an owner/admin role. It also prevents changing/removing the owner, prevents self-removal/self-role changes, and limits what admins can do to other admins.

The function is `SECURITY DEFINER`, uses a fixed search path, revokes execution from `PUBLIC`, and grants execution to `authenticated`.

### 3. Separate invitation initiation from membership activation

The `invite-workspace-member` Edge Function validates the caller's session with `auth.getUser()`, checks the caller's workspace role, validates the requested role and email, and uses the service-role client for the privileged invitation workflow.

The invitation is stored with a seven-day expiry. A database trigger processes email confirmation and grants the invited user membership only when a matching pending, unexpired invitation is found. The invitation is then marked accepted; an expired matching invitation is marked expired.

## Consequences

### Benefits

- Audit capture occurs in the database for the selected entities, rather than depending on each UI path remembering to write a log.
- Audit-log visibility is role-gated by a database policy.
- Membership mutations are consolidated into a single database function with explicit authorization checks.
- Invitation acceptance is tied to confirmed email and a pending, unexpired invitation record.
- The Edge Function checks the caller before using its privileged service-role client.

### Trade-offs and limitations

- Row snapshots can contain sensitive fields. Retention, redaction, and access policy need a deliberate review before production use.
- Audit coverage is currently limited to leads, deals, and customers; it is not a complete event-sourcing system and does not capture every application action.
- A database function marked `SECURITY DEFINER` is security-sensitive. Its owner, grants, search path, and behavior must be reviewed whenever it changes.
- The invitation Edge Function currently configures permissive CORS. CORS is not authorization, but the allowed-origin policy should be tightened for the deployed application.
- The invitation and membership flow needs automated tests for role escalation, cross-workspace access, duplicate invitations, expired invitations, and failure/retry behavior.
- This ADR documents implementation visible in the repository; it does not claim that the controls have passed an independent security review.

## Verification required

Before treating this design as production-hardened, add automated database/Edge Function tests covering at least:

1. A user from workspace A cannot read workspace B audit rows.
2. A regular member cannot change or remove workspace memberships.
3. An admin cannot promote another member to admin or manage another admin.
4. An owner can perform only the documented allowed membership actions.
5. An invitation does not grant membership before email confirmation.
6. Expired, revoked, duplicate, and mismatched-email invitations do not grant membership.
7. Failure after invitation creation does not leave a usable orphaned invitation.

## Source references

- `supabase/migrations/202612220001_audit_triggers.sql`
- `supabase/migrations/202612220002_audit_log_read_policy.sql`
- `supabase/migrations/202612220003_workspace_member_management.sql`
- `supabase/migrations/202612220004_workspace_email_invitations.sql`
- `supabase/migrations/202612220005_grant_workspace_access_after_invite_confirmation.sql`
- `supabase/functions/invite-workspace-member/index.ts`
