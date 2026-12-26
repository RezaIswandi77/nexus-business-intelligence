# Projects module

The project delivery feature is isolated under modules/projects.

## Boundaries

- types.ts: database-backed row types and narrow domain unions.
- service.ts: Supabase data access and mutations. All requests use the authenticated browser client; RLS remains the authorization boundary.
- format.ts: presentation-only formatting and safe error text.
- ProjectsPanel.tsx: UI composition, view state, loading state, and event handlers.

## Rules

1. Do not put SQL/RLS-equivalent authorization in the UI. UI role checks only improve affordances; database policies remain authoritative.
2. Do not use a service-role key in browser code.
3. Keep tenant IDs in every query and mutation even when RLS is enabled; this makes intent explicit and reduces accidental broad scans.
4. Never allow client-supplied updates to change organization_id, project_id, task_id, or created_by. Column-level grants and composite foreign keys enforce this at the database layer.
5. Keep network/data logic in service.ts, not inside JSX components.
6. Return typed records from service functions and throw Supabase errors; the UI converts them into user-facing error messages.
7. Add or update pgTAP tests whenever a new role, policy, foreign key, or mutation is introduced.

## Current capability

- Create projects linked to an existing client.
- Assign a project manager and team members to tasks.
- Track project status, milestones, task priority, deadlines, and completion.
- Add internal task comments.
- Read access for workspace members; viewer role remains read-only.
