# Client Portal Security Model — Draft

**Status:** design proposal only. Not approved for implementation.
**Scope:** external client access to selected Nexus Agency projects. This document does not authorize client portal routes, tables, invitations, or storage policies to be shipped.

## 1. Security objectives

1. An external client is not an organization member and must never receive an internal membership role.
2. Access is granted per project, not implicitly to every project belonging to a customer or organization.
3. A client can only read projects for which an active, explicit grant exists.
4. Client-visible communication and files are separate from internal task comments, audit data, and team discussions.
5. Revocation takes effect at the database authorization layer, including file access.
6. Every tenant-owned relation carries `organization_id`; cross-tenant references are rejected by composite foreign keys.

## 2. Identity and relationship model

- **Auth identity:** Supabase Auth remains the identity provider. A client signs in with their own Auth account.
- **Internal identity:** `memberships` remains reserved for internal agency members. Client accounts are not inserted into it.
- **Client identity:** introduce an organization-scoped `client_users` record linked to the Auth user. One Auth user may have separate client identities for different organizations; this avoids treating a global email as an authorization grant.
- **Project grant:** introduce `client_project_access`, linking one client identity to one project in the same organization. A grant has an explicit status (pending, active, revoked), timestamps, and the actor who created/revoked it.
- **Customer relationship:** a client identity may optionally reference an existing CRM customer record, but a customer record or matching email alone never grants access.

Proposed logical relations:

```mermaid
erDiagram
  ORGANIZATIONS ||--o{ CLIENT_USERS : owns
  AUTH_USERS ||--o{ CLIENT_USERS : authenticates
  CUSTOMERS o|--o{ CLIENT_USERS : represents
  ORGANIZATIONS ||--o{ PROJECTS : owns
  PROJECTS ||--o{ CLIENT_PROJECT_ACCESS : grants
  CLIENT_USERS ||--o{ CLIENT_PROJECT_ACCESS : receives
  PROJECTS ||--o{ CLIENT_UPDATES : contains
  CLIENT_USERS ||--o{ CLIENT_UPDATES : authors
  PROJECTS ||--o{ CLIENT_APPROVALS : requests
  CLIENT_USERS ||--o{ CLIENT_APPROVALS : decides
```

This is a logical model, not executable migration SQL. Every relation between tenant-owned records must be protected by composite keys such as `(project_id, organization_id)` and `(client_user_id, organization_id)`.

## 3. Permission boundaries

| Capability | Owner / Admin | Manager | Sales | Viewer | External client |
| --- | --- | --- | --- | --- | --- |
| Internal CRM and team data | Existing role policy | Existing role policy | Existing role policy | Existing role policy | No |
| Internal project/task data | Existing role policy | Existing role policy | Existing role policy | Existing role policy | No |
| View a granted client-facing project summary | Yes | Yes | Only if current policy permits | Only if current policy permits | Yes, active grant only |
| Read internal task comments / audit log | Existing role policy | Existing role policy | Existing role policy | Existing role policy | No |
| Post client-facing message | Yes | Yes | Policy decision required | No | Yes, active grant only |
| Approve a client approval request | Yes | Yes | No by default | No | Only own active grant |
| Manage client access grants | Yes | Yes, scoped to assigned project | No | No | No |

The final internal role matrix must be reconciled with the actual PostgreSQL enum and current RLS policies before migration. This draft does not add a new internal `project_manager` or `member` enum value.

## 4. Content separation

Do not add a visibility flag to the existing internal `task_comments` table and rely on frontend filtering. That would make accidental disclosure too easy.

Use separate client-facing records:
- `client_updates`: approved project status updates and announcements.
- `client_messages`: client/agency communication with explicit project and author identity.
- `client_approvals`: approval requests and immutable decision history.
- `client_documents`: metadata for objects in a private storage bucket.

Internal task comments, team-only notes, audit logs, billing records, and staff assignments remain inaccessible to client identities.

## 5. RLS and storage requirements

Every client-facing table must have RLS enabled and have no broad authenticated read policy. A client read policy must require all of the following:
- `auth.uid()` resolves to an active `client_users` row for the same organization;
- an active `client_project_access` grant exists for the requested project;
- the target row's `organization_id` and `project_id` match that grant.

Write policies must be narrower than read policies. Clients may create messages and respond to approval requests only for projects with active grants; they cannot change project ownership, internal task state, membership, customer records, or access grants.

Storage must use a private bucket. Object metadata must include organization, project, and uploader identity. Storage policies must re-check the active project grant; unguessable object paths are not authorization. Signed URLs must be short-lived and issued only after an authorized database lookup.

## 6. Invitation and revocation lifecycle

Client invitations must use a separate workflow from `invite-workspace-member`. The workflow must:
1. require an authorized internal actor and a project-specific grant;
2. normalize and verify the invited email;
3. issue a single-use, expiring invitation token;
4. bind acceptance to the authenticated email and intended client identity;
5. create or activate only the explicit project grant;
6. record who invited and accepted the client.

Revoking a grant must immediately deny new database and storage requests. Existing signed URLs should have a short expiry; if immediate file revocation is a strict requirement, proxy downloads through an authorization check rather than issuing long-lived signed URLs.

## 7. Required database tests before implementation

Positive cases:
- active client can read the summary and client-facing updates of a granted project;
- client can post a message and respond to an approval request for that project;
- internal authorized roles can manage grants within their scope.

Negative cases:
- client cannot read a different project of the same customer;
- client cannot read another client's project, even within the same organization;
- client cannot read another organization's project or content;
- revoked, pending, expired, or mismatched-email grants deny access;
- client cannot query internal task comments, audit logs, CRM records, team memberships, or billing data;
- client cannot write tasks, assign staff, change project status, or grant access;
- storage reads and writes fail after grant revocation;
- composite foreign keys reject cross-organization and cross-project references.

## 8. Decisions required before migrations

- Confirm whether one client login may represent multiple contacts at the same customer.
- Confirm whether a client may have multiple users on one project and whether each user can see the others' messages.
- Confirm which project fields, milestones, and progress metrics are client-visible.
- Confirm whether clients may upload files and which file types/size limits are permitted.
- Confirm whether approvals are legally/operationally binding and require immutable audit history.
- Confirm the internal role matrix and who may issue/revoke project grants.

**Implementation gate:** do not create client-facing tables, routes, invitations, or storage policies until these decisions are reviewed and this model is approved.
