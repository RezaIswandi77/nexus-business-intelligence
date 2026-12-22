# Nexus Business Intelligence

A sales operations dashboard built with Next.js, React, TypeScript, and Supabase.

## Current milestone

The first UI milestone includes a responsive dashboard, revenue and pipeline visualizations, lead search and stage filtering, and an interactive add-lead form. The visible metrics and leads are demo data held in browser memory. They are not yet persisted to Supabase.

## Stack

- Next.js App Router
- React 19 and TypeScript
- Supabase Auth and PostgreSQL (integration in progress)
- Vercel deployment

## Local setup

1. Install Node.js 20 or newer.
2. Run `npm install`.
3. Copy `.env.example` to `.env.local` and configure the Supabase URL and publishable key.
4. Run `npm run dev`.
5. Visit http://localhost:3000.

## Environment variables

| Variable | Purpose |
| --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Supabase publishable/anon key |

Never commit service-role keys or other secrets.

## Roadmap

- [x] Responsive dashboard shell and lead interaction prototype
- [ ] Supabase authentication and workspace onboarding
- [ ] Organization-scoped lead, customer, and deal CRUD
- [ ] Role-based team management and audit trail
- [ ] Persisted analytics and reporting
- [ ] Automated tests, accessibility review, and production hardening

## Security

The associated Supabase project has an initial organization-scoped schema and Row Level Security policies. The application must be connected to those policies and tested with multiple users and organizations before production use.