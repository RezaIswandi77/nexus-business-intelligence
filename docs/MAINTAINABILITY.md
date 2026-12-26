# Maintainability standards

## Architecture boundaries
- app/ owns routes, layouts, loading/error boundaries, and composition.
- modules/<domain>/ owns domain UI, hooks, and domain-specific workflows.
- lib/ owns shared infrastructure and pure utilities.
- services/ owns server-side orchestration and integrations.
- types/ owns shared domain contracts and generated database types.
- supabase/migrations/ is the source of truth for forward database changes.

## Engineering rules
1. Prefer small domain modules over one large client component.
2. Keep components focused on rendering and interaction.
3. Keep database access in typed repositories/services rather than duplicating queries.
4. Validate inputs at boundaries and enforce invariants in reusable services or database constraints.
5. Use explicit return types for exported services and shared domain types.
6. Avoid any, unsafe casts, and duplicated role strings.
7. Every async screen has loading, empty, error, and success states.
8. Every mutation handles errors, duplicate submission, and predictable refresh.
9. Use stable IDs for mutable business records.
10. Test pure rules, database policies, and user-critical workflows.

## Change workflow
1. Write acceptance criteria and identify affected domains.
2. Inspect schema and RLS before changing data access.
3. Add forward-only migrations; never rewrite an applied migration.
4. Add positive and negative tests, including unauthorized access.
5. Implement the smallest coherent vertical slice.
6. Run lint, typecheck, build, database tests, and affected E2E tests.
7. Review accessibility, responsive layout, and error states.
8. Update product, architecture, security, and operations documentation.

## Known debt
app/page.tsx is a large client component with mixed responsibilities. Refactor incrementally by extracting navigation, pure utilities, domain components, hooks, and data services. Preserve existing CRM behavior with regression tests; avoid a full rewrite.
