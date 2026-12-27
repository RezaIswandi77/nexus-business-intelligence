# ◈ Nexus Agency

<p align="center">
  A work in progress: an operations platform for small digital, web-development, and marketing agencies.
</p>

Nexus started with the CRM side of agency work: keeping track of leads, customers, deals, follow-ups, and team access. The longer-term plan is to connect those workflows with project delivery and agency operations, but those parts are not all implemented yet.

<p align="center">
  <a href="https://nexus-business-intelligence-weld.vercel.app">Live app</a> ·
  <a href="https://github.com/RezaIswandi77/nexus-business-intelligence/actions/workflows/quality.yml">CI checks</a> ·
  <a href="docs/ARCHITECTURE.md">Architecture</a> ·
  <a href="docs/PRODUCTION_CHECKLIST.md">Production checklist</a>
</p>

<p align="center">
  <img src="https://github.com/RezaIswandi77/nexus-business-intelligence/actions/workflows/quality.yml/badge.svg?branch=main" alt="Quality checks" />
  <img src="https://img.shields.io/badge/Next.js-15-000000?style=for-the-badge&logo=next.js" alt="Next.js 15" />
  <img src="https://img.shields.io/badge/React-19-149eca?style=for-the-badge&logo=react" alt="React 19" />
  <img src="https://img.shields.io/badge/TypeScript-Strict-3178c6?style=for-the-badge&logo=typescript" alt="TypeScript" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ecf8e?style=for-the-badge&logo=supabase" alt="Supabase and PostgreSQL" />
</p>

---

## ◈ Product direction

Nexus Agency is being developed as an agency operations platform for digital agencies, web-development studios, and digital-marketing teams with 2–15 internal members.

The product direction connects the agency lifecycle: lead acquisition → client management → project delivery → team collaboration → client approvals → operational billing and agency reporting.

> **Implementation status:** the repository contains the CRM/workspace foundation and an initial project-delivery workspace: projects, milestones, tasks, task comments, cross-project task overview, and database-backed project templates. Template-driven creation is not yet integrated into the UI. Client portal, finance/billing, and advanced agency analytics are not implemented. Production readiness is not established; do not use the deployed app for real client data until the production checklist is verified.

Read the [Product Specification](docs/PRODUCT_SPEC.md), [Engineering Roadmap](docs/ENGINEERING_ROADMAP.md), [Initial Engineering Audit](docs/INITIAL_ENGINEERING_AUDIT.md), [Latest Engineering Audit](docs/ENGINEERING_AUDIT_2026-12-26.md), [Security Baseline](docs/SECURITY_BASELINE.md), [Maintainability Standards](docs/MAINTAINABILITY.md), and [Production Checklist](docs/PRODUCTION_CHECKLIST.md).

## ✦ Capabilities

| Area | Current implementation |
| --- | --- |
| Identity | Email/password sign-up and sign-in, confirmation callback, password reset, session refresh |
| Workspaces | Create multiple organizations, switch between memberships, owner membership bootstrap |
| Leads | Create, edit, delete, search, filter, and update lead status |
| Customers | Customer directory, create/edit, status changes, search, and CSV export |
| Deals | Create/edit, stage progression, probability, won/lost values, and CSV export |
| Activities | CRM calls, meetings, email follow-ups, due dates, completion, and deletion |
| Team | Member list, role changes, access removal, and invitations for new or existing accounts |
| Analytics | Initial CRM pipeline, conversion summary, won revenue, and monthly target summaries |
| Project delivery | Project records, milestones, tasks, task comments, task status workspace, and project templates in the database |
| Auditability | Database audit events for selected CRM and project changes |
| Access control | Organization-scoped RLS, role checks, private-schema helpers, and revoked anonymous table access |

## ⌘ Architecture & security

**Application**
- Next.js 15 App Router
- React 19
- TypeScript
- Supabase SSR session handling
- Generated database types in `types/database.ts`

**Data and identity**
- Supabase Auth
- PostgreSQL
- Row Level Security (RLS)
- Organization membership and role-based policies
- Private-schema security helper functions
- Workspace invitations and audit events

**Delivery and quality**
- Vercel deployment
- GitHub Actions: `npm ci`, dependency audit, ESLint, TypeScript, and production build
- npm lockfile for reproducible dependency installation
- pgTAP security, RLS, and project-delivery regression tests (run in CI)

Security-related implementation choices:
- Application tables have RLS enabled.
- Organization access is checked in PostgreSQL, not trusted from a client-supplied organization ID.
- Privileged database helpers live in the non-exposed `private` schema.
- Public RPC functions are reviewed individually; privileged functions that are not used by the UI remain disabled until their workflow is shipped.
- Anonymous API users have no direct privileges on application tables.
- The browser uses a publishable key; service-role and secret keys must never be exposed client-side.

See [Architecture notes](docs/ARCHITECTURE.md), [Security policy](SECURITY.md), and the [Supabase setup notes](supabase/README.md).

## 🚀 Run locally

### Requirements
- Node.js 22.x
- npm
- Supabase CLI
- Docker Desktop or a compatible Docker runtime

### Setup

```bash
git clone https://github.com/RezaIswandi77/nexus-business-intelligence.git
cd nexus-business-intelligence
npm ci
cp .env.example .env.local
supabase start
supabase db reset
```

Get the local Supabase URL and publishable/anon key from `supabase status`, then set them in `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=your-local-publishable-key
```

The application accepts `NEXT_PUBLIC_SUPABASE_ANON_KEY` as a legacy fallback. Use a publishable key for new projects.

Start the application:

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

For the invitation Edge Function and database migration strategy, read [supabase/README.md](supabase/README.md).

## ◉ Data model

The database contains:
- Organizations, profiles, and memberships
- Customers, leads, deals, activities, and sales targets
- Projects, milestones, tasks, and task comments
- Project templates and template task/milestone definitions
- Audit logs and workspace invitations

Composite foreign keys keep related customer, lead, deal, and activity records inside the same organization. The [schema snapshot](supabase/schema_snapshot.sql) is provided for inspection; the executable bootstrap baseline lives in `supabase/migrations`.

## 🧭 Roadmap

- [x] Existing CRM foundation and multi-workspace access
- [x] Initial Nexus Agency product specification and engineering roadmap
- [x] Initial repository/system audit
- [ ] Incremental architecture refactoring
- [ ] Agency CRM and client lifecycle
- [x] Project, task, milestone, and task-comment foundation
- [x] Project template database foundation; UI integration remains pending
- [ ] Team collaboration and client portal
- [ ] Operational billing and agency intelligence
- [ ] Integrations and automation
- [ ] Production hardening and real-agency pilot

Track the detailed acceptance criteria in [docs/ENGINEERING_ROADMAP.md](docs/ENGINEERING_ROADMAP.md).

## ⚠️ Production considerations

Nexus is deployed, but it is not yet production-ready. Before using real customer data:
1. Complete the manual Supabase Auth settings in [the production checklist](docs/PRODUCTION_CHECKLIST.md).
2. Verify email delivery and redirect allowlists with real test accounts.
3. Run end-to-end tests for every role and cross-organization access.
4. Test a clean local Supabase reset and a restore from backup.
5. Add production monitoring and incident-response procedures.

## About the build

I am building Nexus to work through the engineering problems behind a multi-tenant business application: data separation between organizations, authentication, database-level access control, team roles, and useful summaries from operational data.

Built by **Reza Iswandi**.
