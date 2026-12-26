# Nexus Agency — Product Specification

**Status:** Product direction approved; implementation is in progress.  
**Version:** 1.0  
**Target segment:** Digital agencies, web-development agencies, and digital-marketing agencies with 2–15 internal team members.

## 1. Product definition

Nexus Agency is a multi-tenant agency operations platform that connects client acquisition, project delivery, team collaboration, client communication, and basic project finance.

**Product promise:** one shared operating system for the agency owner, project manager, delivery team, and client.

Nexus is not intended to be a general ERP, accounting system, HRIS, or generic project-management product.

## 2. Target customer and users

### Ideal customer profile
- Agency has 2–15 internal users.
- Delivers websites, software, digital marketing, design, or related digital services.
- Manages multiple active client engagements.
- Currently coordinates work across spreadsheets, chat, email, and separate task tools.
- Needs visibility into delivery status, ownership, deadlines, client approvals, and project cash collection.

### Personas
| Persona | Primary needs |
| --- | --- |
| Owner | Revenue, pipeline, delivery health, receivables, profitability |
| Admin | Workspace setup, people, access, configuration |
| Project Manager | Projects, milestones, tasks, deadlines, client approvals |
| Team Member | Assigned work, due dates, files, comments, clear priorities |
| Client Contact | Project status, deliverables, feedback, approvals, invoices |

Clients are external identities. They must not be treated as ordinary internal workspace members.

## 3. Product principles

1. **One lifecycle:** lead → deal → client → project → delivery → invoice → retention.
2. **Tenant isolation by default:** every business record is scoped to an organization and authorized server-side.
3. **Client-safe by design:** internal notes, costs, team workload, and other clients' data never leak into the client portal.
4. **Configurable, not infinitely customizable:** support reusable project templates and agency workflows without building a generic workflow engine prematurely.
5. **Traceable operations:** important changes, approvals, and payment events have an attributable history.
6. **Responsive web first:** owner and team workflows must work on desktop and mobile browsers.
7. **No false accounting claims:** finance is operational project billing and cash tracking, not statutory accounting or tax reporting.

## 4. MVP scope

### 4.1 Workspace and identity
- Multi-tenant organizations/workspaces.
- Internal membership and invitations.
- Roles: owner, admin, project_manager, member.
- Separate client identity and project-scoped client access.
- Organization profile and basic settings.

### 4.2 CRM and acquisition
- Leads, contacts, companies/clients.
- Configurable sales pipeline stages within sensible limits.
- Deals with value, expected close date, owner, status, and loss reason.
- Follow-up activities and reminders.
- Proposal status tracking and notes.
- Convert a won deal into a client and optionally create a project, preserving relationships and avoiding duplicate records.

### 4.3 Project delivery
- Projects linked to a client and optionally to a won deal.
- Project types: fixed-price, retainer, and service/hourly.
- Project status, start/end dates, owner, project manager, budget, and visibility.
- Reusable templates for web development and digital marketing.
- Tasks, subtasks, assignees, due dates, priority, status, and comments.
- Milestones and completion tracking.
- Attachments and deliverables with explicit client visibility.
- Internal-only notes separated from client-visible updates.

### 4.4 Team collaboration
- Internal roles and permissions.
- Task assignment and workload overview.
- Notifications and reminders.
- Activity timeline and audit trail for material actions.
- Basic team directory.

### 4.5 Client portal
- Client sign-in and invitation.
- Explicit project-level access grants.
- Client-visible project overview, milestones, updates, and deliverables.
- Feedback, revision requests, and approval records.
- Client-visible invoices and payment status only.
- No access to internal notes, costs, profit, staff workload, or unrelated projects.

### 4.6 Operational finance
- Quotations/proposals (status and value tracking).
- Invoices with line items, due dates, and status.
- Payment records and partial payments.
- Project expenses and budget tracking.
- Basic project gross margin estimate with documented calculation.
- Currency stored explicitly; initial default may be IDR but schema must not assume every future tenant uses it.
- No general ledger, tax filing, payroll, bank reconciliation, or statutory accounting in MVP.

### 4.7 Agency overview
- Active clients and projects.
- Pipeline value and won deals.
- Overdue tasks and at-risk projects.
- Invoices due and overdue.
- Revenue collected versus invoiced.
- Project budget and estimated margin where source data is complete.
- Metrics must have documented definitions and traceable source records.

## 5. Explicitly deferred

- WhatsApp Business API integration.
- Advanced workflow automation builder.
- Public developer API and marketplace.
- Advanced resource capacity planning and timesheets.
- Recurring subscription billing for Nexus itself.
- Full accounting, payroll, HR, inventory, and ERP modules.
- Native mobile applications.
- AI-generated reports or autonomous agents.

## 6. Domain model (target)

Core entities:
- organizations, profiles, memberships, invitations
- clients, client_contacts
- leads, pipelines, pipeline_stages, deals, activities
- projects, project_members, project_templates, project_template_tasks
- tasks, task_comments, milestones, attachments
- client_access, client_feedback, client_approvals
- quotations, quotation_items, invoices, invoice_items, payments, project_expenses
- notifications, audit_logs, integrations

All tenant-owned entities must carry organization scope or derive it through a validated parent relationship. Use composite foreign keys where needed to prevent cross-tenant references. Client access must be separately constrained to explicit projects and client identities.

This is a target model, not a statement that these tables already exist.

## 7. Key workflows and acceptance criteria

### Won deal to project
- A user with permission marks a deal Won.
- User can create a project from that deal.
- Client, contact, deal value, and relevant notes are linked, not duplicated blindly.
- Duplicate conversion is prevented or safely idempotent.
- Audit history records the conversion.

### Project delivery
- PM creates project from a template or blank.
- Tasks and milestones can be assigned to internal members.
- Status and due-date changes update project progress consistently.
- Overdue work is visible to authorized team members.
- Internal-only content is never exposed through client queries.

### Client approval
- PM publishes a deliverable explicitly as client-visible.
- Authorized client contact can comment, request revision, or approve.
- Approval records actor, timestamp, version/reference, and decision.
- Client cannot approve another client's or an ungranted project's deliverable.

### Invoice and payment
- Authorized user creates an invoice linked to a client and optionally a project.
- Payment can be recorded as partial or full.
- Outstanding balance is derived from invoice total minus valid payments.
- Payment state cannot be forged by a client-facing browser request.
- Audit history records invoice and payment changes.

## 8. Security and quality requirements

- RLS enabled and tested for all tenant-owned tables.
- Server-side authorization for privileged operations; UI hiding is not authorization.
- Client portal tests include cross-client and cross-project negative cases.
- Validate inputs at trust boundaries.
- Protect file access with private storage and signed/authorized access.
- Audit sensitive actions and permission changes.
- Automated unit, integration, database, and browser E2E tests.
- Accessibility and responsive behavior for core workflows.
- Backup and restore drill, monitoring, incident response, and documented offboarding before production use.

## 9. Product success measures

Pilot metrics:
- Weekly active internal users / invited internal users.
- Percentage of active projects with tasks, owners, and due dates recorded.
- Percentage of client approvals completed in the portal.
- Overdue task rate and overdue invoice rate.
- Time required to answer: "What is happening with each active client/project?"
- Number of workflows still maintained in external spreadsheets.
- User-reported friction and reasons for abandonment.

Do not optimize vanity metrics such as number of screens or number of features shipped.
