# Supabase

Multi-tenant schema scaffolding for AppBase. Owns: auth (Supabase), schema, RLS, storage buckets.

## Local dev

```bash
# Install the Supabase CLI: https://supabase.com/docs/guides/cli
supabase start              # spins up Postgres + Studio + Auth on localhost
supabase db reset           # applies all migrations + seed.sql
open http://localhost:54323 # Studio
```

## Linking a remote project

A Supabase project per env is created manually (see `infra/README.md`). Once you have the project ref:

```bash
supabase link --project-ref <ref> --password "$SUPABASE_DB_PASSWORD"
supabase db push            # applies pending migrations against the linked project
```

CI runs `supabase db push` against the dev project on every merge to `main`, and against prod after manual approval.

## Multi-tenancy model

- Every business table has an `organization_id` (and usually `product_id`) FK.
- RLS policies use `public.is_org_member` / `public.has_org_role` to gate reads and writes by the current `auth.uid()` membership.
- The NestJS API uses the **anon key** with the user's JWT for tenant-scoped requests, and the **service role key** for system operations (org creation, GitHub webhook ingestion, MCP).
- Storage objects are namespaced as `<organization_id>/<product_id>/<filename>` so RLS can derive the owning org from the path.

Subsequent migrations (Help Center articles, Changelog entries, Feedback items, etc.) extend this skeleton — they live in subsequent files under `migrations/`.
