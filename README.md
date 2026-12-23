# ◈ Nexus Business Intelligence

<p align="center">
  <strong>Turn scattered sales activity into a clear operating picture.</strong><br/>
  A multi-tenant workspace for leads, deals, pipeline visibility, and auditable sales operations.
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

Nexus Business Intelligence is an evolving sales-operations product built around a simple idea: teams should be able to understand what is happening across their customer pipeline without losing the operational details behind the numbers.

The application brings together organization-scoped customer and lead data, deal progression, pipeline summaries, and database-level audit events in one workspace.

> **Project status:** active portfolio project. It is not presented as a production-ready commercial SaaS.

## ✦ Capabilities

| Area | Current implementation |
| --- | --- |
| Identity | Email/password sign-up and sign-in with Supabase Auth |
| Workspace | Organization creation and automatic owner membership |
| Leads | Organization-scoped listing, creation, search, filtering, and status updates |
| Deals | Persistent deal creation, pipeline listing, stage changes, and probability updates |
| Insights | Pipeline and conversion summaries calculated from persisted records |
| Auditability | Database audit events for lead, deal, and customer changes |
| Access control | Row Level Security across application tables |

### What the product is designed to support

- **A clearer pipeline:** follow deals as they move through stages.
- **Operational continuity:** keep leads and deals in persistent, organization-scoped records.
- **Account boundaries:** separate workspace data through database-enforced access policies.
- **Traceability:** retain audit events for important data changes.

## ⌘ Architecture & security

**Application**
- Next.js 15 App Router
- React 19
- TypeScript

**Data and identity**
- Supabase Auth
- PostgreSQL
- Row Level Security (RLS)
- `@supabase/ssr` for cookie-based session handling

**Interface and delivery**
- Responsive custom CSS
- Lucide icons
- Vercel deployment

Security-related implementation choices:
- RLS is enabled on application tables.
- Security helper functions are isolated in a non-exposed `private` schema.
- Session refresh is handled through the SSR integration and Next.js middleware.
- The browser uses a publishable key; secret and service-role keys must never be exposed client-side.

## 🚀 Run locally

### Requirements
- Node.js 20+
- A Supabase project

### Setup

```bash
git clone https://github.com/RezaIswandi77/nexus-business-intelligence-.git
cd nexus-business-intelligence-
npm install
cp .env.example .env.local
```

Set the following values in `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_project_url
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
```

The application temporarily accepts `NEXT_PUBLIC_SUPABASE_ANON_KEY` as a legacy fallback. Prefer the publishable-key variable for new setups.

Start the development server:

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

## ◉ Data model

The Supabase project includes tables for:

- Organizations, profiles, and memberships
- Customers and leads
- Deals and activities
- Sales targets
- Audit logs

New user profiles and organization-owner memberships are created by database triggers. Review the SQL migrations and RLS policies in the repository before adapting the schema.

## 🧭 Roadmap

- [x] Authentication and workspace onboarding
- [x] Persistent lead workflows
- [x] Organization-scoped RLS and private security helpers
- [x] Deal creation and pipeline-stage updates
- [x] Database audit-event capture
- [ ] Customer-management interface
- [ ] Team invitations and role administration
- [ ] Audit reporting interface
- [ ] Automated test coverage and production hardening

## ⚠️ Production considerations

This project is still under active development. Before using real customer data:

1. Test access boundaries with separate users and organizations.
2. Review every RLS policy and database function.
3. Add automated tests for authentication, authorization, and core workflows.
4. Complete operational monitoring, backup, and recovery procedures.
5. Perform a security review and production-readiness assessment.

## About the build

Nexus is an exploration of practical business software engineering: multi-tenant data modeling, authentication, database-enforced authorization, and turning operational records into useful summaries.

Built by **Reza Iswandi**.

<p align="center">
  <sub>Designed to make business operations easier to inspect, understand, and improve.</sub>
</p>

## 📚 Project documentation

- [Architecture overview](docs/ARCHITECTURE.md)
- [Contributing guidelines](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
