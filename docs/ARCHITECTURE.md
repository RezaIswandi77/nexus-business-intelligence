# Nexus Agency — Architecture Notes

> This document describes the currently implemented CRM/workspace foundation. Agency project delivery, client portal, and finance domains are still planned and must not be treated as implemented. It is not a substitute for reviewing source code, SQL migrations, or RLS policies.

## System context

```mermaid
flowchart LR
    U[User / Browser] --> N[Next.js 15 App]
    N --> M[Middleware + SSR session refresh]
    M --> A[Supabase Auth]
    N --> DB[(PostgreSQL)]
    DB --> R[RLS policies]
    DB --> AU[Audit events]
    N --> V[Pipeline and conversion summaries]
    N --> EF[Invite Edge Function]
    EF --> A
    EF --> DB
```

## Main responsibility boundaries

| Layer | Responsibility |
| --- | --- |
| Next.js application | UI, routing, workspace switching, and application workflows |
| Supabase Auth | Email/password identity, confirmation, recovery, and session lifecycle |
| PostgreSQL | Organizations, memberships, leads, deals, customers, activities, targets, and invitations |
| Row Level Security | Database-enforced organization boundaries and role-based writes |
| Private schema | Security-definer helpers that must not be exposed as public RPCs |
| Edge Function | Authorization and email delivery for workspace invitations |
| Audit capture | Records selected lead, deal, and customer changes |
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
- **Traceability:** audit logs
- **Collaboration:** workspace invitations

Composite foreign keys prevent a lead, deal, or activity from referencing a customer or related record in a different organization.

## Security model

- RLS is enabled on application tables.
- Anonymous API users have no direct privileges on application tables.
- Organization membership is the tenant boundary.
- Security-definer helpers are placed in the non-exposed `private` schema.
- Public RPC functions are invoker-only wrappers with explicit grants.
- The timestamp trigger function is not directly executable by API roles.
- Browser code uses only publishable credentials; service-role keys remain server-side.
- Generated Supabase types in `types/database.ts` keep the client schema contract aligned with the live database.

## Database tests and migrations

- `supabase/tests/security.test.sql` contains 33 pgTAP assertions for function grants, anonymous access, and RLS enablement.
- Transactional smoke tests also verified cross-tenant read/write isolation, audit triggers, invitation acceptance, and the timestamp trigger after grant revocation.
- `20261222051326_initial_nexus_schema.sql` is the squashed bootstrap baseline.
- Later migration files are no-op compatibility markers that preserve the 19 version numbers already applied to the live Supabase project. They are not the original historical deltas.
- Read [supabase/README.md](../supabase/README.md) before changing migrations.

## Remaining engineering work

1. Add browser-level end-to-end tests for each role.
2. Verify SMTP, redirect allowlists, and production Auth security settings.
3. Test a clean local Supabase reset and a real backup restore.
4. Add monitoring and incident-response procedures.
