# Nexus Business Intelligence

A multi-tenant sales operations dashboard built with Next.js 15, React 19, TypeScript, Supabase Auth, and PostgreSQL.

## Implemented

- Email/password sign-up and sign-in through Supabase Auth.
- Cookie-based session refresh using `@supabase/ssr` and Next.js middleware.
- Workspace creation and automatic owner membership.
- Organization-scoped lead listing, creation, search, filtering, and status updates.
- Persistent deal creation, pipeline listing, stage changes, and probability updates.
- Database audit events for lead, deal, and customer changes.
- Pipeline and conversion summaries calculated from persisted database records.
- Row Level Security on all application tables.
- Security helper functions moved into a non-exposed `private` schema.

## Stack

- Next.js App Router + TypeScript
- Supabase Auth + PostgreSQL + RLS
- Vercel deployment
- Lucide icons and custom responsive CSS

## Local setup

1. Install Node.js 20 or newer.
2. Run `npm install`.
3. Copy `.env.example` to `.env.local`.
4. Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`.
5. Run `npm run dev` and open http://localhost:3000.

## Environment variables

| Variable | Purpose |
| --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Public publishable key |

The app accepts the legacy `NEXT_PUBLIC_SUPABASE_ANON_KEY` as a temporary fallback. Never expose a Supabase secret or service-role key in browser code or commit one to Git.

## Database

The Supabase project has organization, profile, membership, customer, lead, deal, activity, sales target, and audit log tables. RLS is enabled. New user profiles and organization owner memberships are created by database triggers.

## Roadmap

- [x] Auth and workspace onboarding
- [x] Persistent lead CRUD (create, read, update status)
- [x] Organization-scoped RLS policies and security helper isolation
- [x] Deal creation and pipeline stage updates
- [ ] Customer management
- [ ] Team invitations and role administration
- [x] Database audit event capture (admin reporting UI pending)
- [ ] Automated tests and production hardening

## Production status

This is an active portfolio project, not yet a finished commercial SaaS. Test with separate user accounts and organizations before using real customer data.