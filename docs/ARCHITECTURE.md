# Nexus Business Intelligence — Architecture Notes

> This document describes the current high-level design from the implemented project capabilities. It is not a substitute for reviewing the source code, SQL migrations, or RLS policies.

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
```

## Main responsibility boundaries

| Layer | Responsibility |
| --- | --- |
| Next.js application | UI, routing, and application workflows |
| Supabase Auth | Email/password identity and session lifecycle |
| PostgreSQL | Persistent organizations, memberships, leads, deals, and related records |
| Row Level Security | Database-enforced organization data boundaries |
| Audit event capture | Records selected data-change events |
| Summary queries | Derives pipeline and conversion indicators from persisted records |

## Authentication and request lifecycle

```mermaid
sequenceDiagram
    actor User
    participant Browser
    participant Next as Next.js middleware / app
    participant Auth as Supabase Auth
    participant DB as PostgreSQL + RLS

    User->>Browser: Sign in
    Browser->>Next: Submit credentials
    Next->>Auth: Authenticate
    Auth-->>Next: Session
    Next-->>Browser: Authenticated response / cookies
    Browser->>Next: Request workspace data
    Next->>DB: Query using user session context
    DB->>DB: Evaluate RLS policies
    DB-->>Next: Authorized rows only
    Next-->>Browser: Render workspace data
```

The exact behavior of individual routes and server/client boundaries should be confirmed in the corresponding source files before extending the flow.

## Data domain

The current database domain includes:

- **Identity:** profiles
- **Tenant boundary:** organizations and memberships
- **Sales records:** customers, leads, deals, activities, and sales targets
- **Traceability:** audit logs

Conceptual relationship map:

```mermaid
erDiagram
    ORGANIZATIONS ||--o{ MEMBERSHIPS : has
    PROFILES ||--o{ MEMBERSHIPS : joins
    ORGANIZATIONS ||--o{ CUSTOMERS : owns
    ORGANIZATIONS ||--o{ LEADS : scopes
    ORGANIZATIONS ||--o{ DEALS : scopes
    ORGANIZATIONS ||--o{ ACTIVITIES : scopes
    ORGANIZATIONS ||--o{ SALES_TARGETS : defines
    ORGANIZATIONS ||--o{ AUDIT_LOGS : records
    CUSTOMERS o|--o{ DEALS : associated_with
    LEADS o|--o{ DEALS : converted_into
```

This is a domain-level overview, not a generated schema diagram. Verify actual foreign keys and nullability in the SQL migrations.

## Security model

- RLS is enabled on application tables.
- Organization membership is used as the tenant boundary.
- Security helper functions are placed in a non-exposed `private` schema.
- Browser code must use only public/publishable credentials.
- Never commit service-role keys, database passwords, or other secrets.
- Test authorization with at least two independent users and organizations; a successful UI flow alone does not prove tenant isolation.

## Engineering constraints and next steps

1. Add automated tests for authentication and cross-organization access.
2. Add integration tests for lead and deal lifecycle transitions.
3. Verify audit-event coverage and retention expectations.
4. Document database migrations and recovery procedures.
5. Add production observability and error reporting before real customer workloads.

## Source of truth

The implementation and SQL migrations are authoritative. If this document and the code disagree, update this document after verifying the behavior in source.
