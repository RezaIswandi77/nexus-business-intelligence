# ◈ Nexus Business Intelligence

<p align="center">
  <strong>Turn scattered sales activity into a clear operating picture.</strong><br/>
  A multi-tenant workspace for leads, customers, deals, team activity, and sales visibility.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Active%20Development-2563eb?style=for-the-badge" alt="Active development" />
  <img src="https://img.shields.io/badge/Next.js-15-000000?style=for-the-badge&logo=next.js" alt="Next.js 15" />
  <img src="https://img.shields.io/badge/React-19-149eca?style=for-the-badge&logo=react" alt="React 19" />
  <img src="https://img.shields.io/badge/TypeScript-Strict-3178c6?style=for-the-badge&logo=typescript" alt="TypeScript" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ecf8e?style=for-the-badge&logo=supabase" alt="Supabase and PostgreSQL" />
</p>

<p align="center">
  <a href="#-product-overview">Overview</a> ·
  <a href="#-capabilities">Capabilities</a> ·
  <a href="#-architecture--security">Architecture</a> ·
  <a href="#-run-locally">Run locally</a> ·
  <a href="#-roadmap">Roadmap</a>
</p>

---

## ◈ Product overview

Nexus Business Intelligence is a sales-operations workspace for small teams that need one place to track prospects, customers, deals, follow-ups, and the activity behind their pipeline.

The current app includes email/password authentication, workspace onboarding, organization-scoped records, team roles, invitation handling, audit events, and sales summaries.

> **Project status:** active portfolio project. Core workflows are implemented, but full end-to-end QA, operational recovery, and production hardening are still in progress. Do not use it as a production CRM for real customer data yet.

## ✦ Capabilities

| Area | Current implementation |
| --- | --- |
| Identity | Supabase email/password sign-up, sign-in, session refresh, and confirmation callback |
| Workspaces | Organization creation and owner membership bootstrap |
| Leads | Create, edit, delete, search, filter, and update lead status |
| Customers | Customer directory, create/edit, status changes, search, and CSV export |
| Deals | Create/edit, stage progression, probability, won/lost values, and CSV export |
| Activities | Tasks, calls, meetings, email follow-ups, due dates, completion, and deletion |
| Team | Workspace member list, invitations, role changes, and access removal |
| Analytics | Pipeline distribution, conversion summary, won revenue, and monthly sales target |
| Auditability | Database audit events for lead, deal, and customer changes |
| Access control | Row Level Security and role checks at the database boundary |

## ⌘ Architecture & security

**Application**
- Next.js 15 App Router
- React 19
- TypeScript
- Supabase SSR session handling

**Data and identity**
- Supabase Auth
- PostgreSQL
- Row Level Security (RLS)
- Organization membership and role-based policies
- Private-schema security helper functions

**Interface and delivery**
- Responsive custom CSS
- Lucide icons
- Vercel deployment
- GitHub Actions quality workflow

Security-related implementation choices:
- Application tables have RLS enabled.
- Organization access is checked in PostgreSQL, not trusted from a client-supplied organization ID.
- Privileged database helpers live in the non-exposed `private` schema.
- Public RPC functions are invoker-only wrappers with explicit grants.
- The browser uses a publishable key; service-role and secret keys must never be exposed client-side.

See [Architecture notes](docs/ARCHITECTURE.md) and [Security policy](SECURITY.md).

## 🚀 Run locally

### Requirements
- Node.js 22+
- A Supabase project with the Nexus schema and migrations applied

### Setup

```bash
git clone https://github.com/RezaIswandi77/nexus-business-intelligence.git
cd nexus-business-intelligence
npm install
cp .env.example .env.local
```

Set these values in `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=sb_publishable_your_key
```

The application accepts `NEXT_PUBLIC_SUPABASE_ANON_KEY` as a legacy fallback. Use a publishable key for new projects.

Start the development server:

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

## ◉ Data model

The live Supabase project contains:
- Organizations, profiles, and memberships
- Customers and leads
- Deals and activities
- Sales targets
- Audit logs
- Workspace invitations

The database uses composite foreign keys to keep related customer, lead, deal, and activity records inside the same organization. Review the SQL migrations and RLS policies before adapting the schema.

## 🧭 Roadmap

- [x] Authentication and workspace onboarding
- [x] Leads, customers, and deal workflows
- [x] Activities and monthly sales targets
- [x] Team role administration and invitation flow
- [x] Audit-event capture and owner/admin audit view
- [x] Organization-scoped RLS and private security helpers
- [x] Harden public database function execution
- [ ] Reconcile the full live database migration history with the repository
- [ ] Add automated RLS and application integration tests
- [ ] Complete multi-workspace switching and end-to-end QA
- [ ] Production observability, backup/recovery, and security review

## ⚠️ Production considerations

Nexus is not yet production-ready. Before using real customer data:
1. Verify signup, confirmation, login, logout, and session recovery with real test accounts.
2. Test organization isolation with users in separate workspaces.
3. Test each role against every read/write/delete operation.
4. Verify invitations for both new accounts and existing accounts.
5. Add automated integration tests and complete a security review.
6. Document backups, recovery, monitoring, and incident response.

## About the build

Nexus is an exploration of practical business software engineering: multi-tenant data modeling, authentication, database-enforced authorization, team governance, and turning operational records into useful summaries.

Built by **Reza Iswandi**.
