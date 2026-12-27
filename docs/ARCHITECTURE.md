# Nexus Agency — Architecture Notes

> This document describes the implemented CRM/workspace and initial project-delivery foundation. Client portal and finance domains remain planned. Verify source code, migrations, and RLS policies before treating any workflow as production-ready.

## System context

```mermaid
flowchart LR
    U[User / Browser] --> N[Next.js 15 App]
    N --> M[Middleware + SSR session refresh]
    M --> A[Supabase Auth]
    N --> DB[(PostgreSQL)]
    DB --> R[RLS policies]
    DB --> AU[Audit events]
    N --> P[Projects, tasks, milestones]
    N --> V[CRM pipeline summaries]
    N --> EF[Invite Edge Function]
    EF --> A
    EF --> DB
```

## Main responsibility boundaries

| Layer | Responsibility |
| --- | --- |
| Next.js application | UI, routing, workspace switching, and application workflows |
| Supabase Auth | Email/password identity, confirmation, recovery, and session lifecycle |
| PostgreSQL | Organizations, memberships, CRM records, projects, milestones, tasks, comments, project templates, targets, audit logs, and invitations |
| Row Level Security | Database-enforced organization boundaries and role-based writes |
| Private schema | Security-definer helpers that must not be exposed as public RPCs |
| Edge Function | Authorization and email delivery for workspace invitations |
| Audit capture | Records selected CRM and project-delivery changes |
| Summary queries | Pipeline and conversion indicators derived from persisted records |

## Authentication and request lifecycle

```mermaid
sequenceDiagram
    actor User
    participant Browser
    participant Next as Next.js app
    participant Auth as Supabase Auth
    participant DB as PostgreSQL + RLS

    User->>Browser: Sign in
    Browser->>Next: Submit credentials
    Next->>Auth: Authenticate
    Auth-->>Next: Session
    Next-->>Browser: Session cookies
    Browser->>Next: Request workspace data
    Next->>DB: Query with user session
    DB->>DB: Evaluate membership and RLS policies
    DB-->>Next: Authorized rows only
    Next-->>Browser: Render workspace
```

Password recovery uses Supabase Auth's recovery email, the shared `/auth/callback` route, and `/reset-password` to validate and update the new password.

## Multi-tenant workspace model

- A user can belong to multiple organizations through `memberships`.
- The workspace selector loads all memberships and lets the user switch organizations.
- Data queries are scoped to the active organization.
- Switching clears the previous workspace's data while the new workspace loads.
- A request sequence guard prevents an older workspace request from overwriting a newer selection.
- A user with an existing workspace can create another workspace without losing the previous membership.

The client-selected organization is not trusted as an authorization boundary. PostgreSQL membership checks and RLS remain authoritative.

## Invitation lifecycle

```mermaid
sequenceDiagram
    actor Admin
    participant App
    participant Edge as invite-workspace-member
    participant Auth as Supabase Auth
    participant DB as PostgreSQL

    Admin->>App: Invite email and role
    App->>Edge: Authenticated request
    Edge->>DB: Verify actor membership and role
    Edge->>Auth: Send invite, confirmation, or magic link
    Auth-->>User: Email link
    User->>App: Open auth callback
    App->>Auth: Verify code / token
    App->>DB: accept_workspace_invitation RPC
    DB->>DB: Verify email, expiry, status, and membership
    DB-->>App: Invitation accepted
```

New accounts are linked through the Auth confirmation flow. Existing accounts receive a magic link; the acceptance RPC verifies that the signed-in account email matches the invitation.

## Data domain

- **Identity:** profiles
- **Tenant boundary:** organizations and memberships
- **Sales records:** customers, leads, deals, activities, and sales targets
- **Project delivery:** projects, milestones, tasks, task comments, project templates, and reusable task/milestone definitions
- **Traceability:** audit logs
- **Collaboration:** workspace invitations; client portal access is not implemented yet

Composite foreign keys prevent CRM and project-delivery records from referencing related records in a different organization. The project engine also enforces same-organization project/client/assignee relationships and same-project subtask/comment relationships.

## Security model

- RLS is enabled on application tables.
- Anonymous API users have no direct privileges on application tables.
- Organization membership is the tenant boundary.
- Security-definer helpers are placed in the non-exposed `private` schema.
- Public RPC functions are reviewed individually. The template-creation SECURITY DEFINER RPC is currently unused by the UI and is scheduled to have authenticated execution revoked until its workflow is shipped.
- The timestamp trigger function is not directly executable by API roles.
- Browser code uses only publishable credentials; service-role keys remain server-side.
- Generated Supabase types in `types/database.ts` keep the client schema contract aligned with the live database.

## Database tests and migrations

- The database test suite covers anonymous access, RLS, role restrictions, same-tenant foreign keys, task update boundaries, and completion timestamp behavior.
- The live database and repository now contain the same 24 applied migration versions. The previously missing `20261226063514_agency_project_templates.sql` has been restored, and `20261226112706_harden_task_updates_and_template_rpc.sql` enforces task/milestone completion invariants and restricts the unused template RPC.
- `20261222051326_initial_nexus_schema.sql` is the squashed bootstrap baseline. Historical compatibility markers preserve earlier version numbers; later agency migrations are forward-only.
- Read [supabase/README.md](../supabase/README.md) before changing migrations.

## Remaining engineering work

1. Add browser-level end-to-end tests for each role.
2. Verify SMTP, redirect allowlists, and production Auth security settings.
3. Test a clean local Supabase reset and a real backup restore.
4. Add monitoring and incident-response procedures.
