-- Migration: init_tenancy
-- Creates the multi-tenant skeleton: organizations -> products -> memberships
-- + api_keys (per-org). RLS policies enforce that every read/write is scoped by
-- the requesting user's membership.
--
-- The NestJS API (APP-4) uses the service role JWT for elevated operations
-- and the user's anon-key JWT for tenancy-scoped requests; the policies
-- below are the source of truth for "you can only see what you're a member of".

create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ============================================================================
-- organizations
-- ============================================================================
create table public.organizations (
  id          uuid primary key default uuid_generate_v4(),
  slug        text not null unique,
  name        text not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index organizations_slug_idx on public.organizations (slug);

-- ============================================================================
-- products (belong to exactly one organization)
-- ============================================================================
create table public.products (
  id              uuid primary key default uuid_generate_v4(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  slug            text not null,
  name            text not null,
  github_repo     text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (organization_id, slug)
);

create index products_org_idx on public.products (organization_id);

-- ============================================================================
-- memberships (which auth.users belong to which org and at what role)
-- ============================================================================
create type public.org_role as enum ('owner', 'admin', 'editor', 'viewer');

create table public.memberships (
  id              uuid primary key default uuid_generate_v4(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  user_id         uuid not null references auth.users (id) on delete cascade,
  role            public.org_role not null default 'editor',
  created_at      timestamptz not null default now(),
  unique (organization_id, user_id)
);

create index memberships_user_idx on public.memberships (user_id);
create index memberships_org_idx  on public.memberships (organization_id);

-- ============================================================================
-- api_keys (per-org, used by MCP server + GitHub webhook receivers)
-- ============================================================================
create table public.api_keys (
  id              uuid primary key default uuid_generate_v4(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  name            text not null,
  -- Store only SHA-256 of the key; the plaintext is shown once at creation.
  key_hash        text not null unique,
  prefix          text not null,
  last_used_at    timestamptz,
  created_by      uuid references auth.users (id) on delete set null,
  created_at      timestamptz not null default now(),
  revoked_at      timestamptz
);

create index api_keys_org_idx on public.api_keys (organization_id);

-- ============================================================================
-- updated_at trigger
-- ============================================================================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger organizations_set_updated_at
  before update on public.organizations
  for each row execute function public.set_updated_at();

create trigger products_set_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();

-- ============================================================================
-- Helper: does the current auth user have a membership in this org?
-- ============================================================================
create or replace function public.is_org_member(p_organization_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.memberships m
    where m.organization_id = p_organization_id
      and m.user_id         = auth.uid()
  );
$$;

create or replace function public.has_org_role(p_organization_id uuid, p_min_role public.org_role)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  -- Ordered ranks: viewer < editor < admin < owner
  with role_rank(role, rank) as (
    values ('viewer'::public.org_role, 1),
           ('editor'::public.org_role, 2),
           ('admin'::public.org_role, 3),
           ('owner'::public.org_role, 4)
  ),
  required as (select rank from role_rank where role = p_min_role)
  select exists (
    select 1
    from public.memberships m
    join role_rank r on r.role = m.role
    where m.organization_id = p_organization_id
      and m.user_id         = auth.uid()
      and r.rank >= (select rank from required)
  );
$$;

-- ============================================================================
-- Row-Level Security
-- ============================================================================
alter table public.organizations enable row level security;
alter table public.products      enable row level security;
alter table public.memberships   enable row level security;
alter table public.api_keys      enable row level security;

-- organizations: members can read; only owners/admins can update; only owners can delete.
create policy organizations_select_member
  on public.organizations
  for select
  using (public.is_org_member(id));

create policy organizations_update_admin
  on public.organizations
  for update
  using (public.has_org_role(id, 'admin'))
  with check (public.has_org_role(id, 'admin'));

create policy organizations_delete_owner
  on public.organizations
  for delete
  using (public.has_org_role(id, 'owner'));

-- (org INSERT is performed via service role at signup; no public policy.)

-- products: scoped to org membership.
create policy products_select_member
  on public.products
  for select
  using (public.is_org_member(organization_id));

create policy products_insert_admin
  on public.products
  for insert
  with check (public.has_org_role(organization_id, 'admin'));

create policy products_update_editor
  on public.products
  for update
  using (public.has_org_role(organization_id, 'editor'))
  with check (public.has_org_role(organization_id, 'editor'));

create policy products_delete_admin
  on public.products
  for delete
  using (public.has_org_role(organization_id, 'admin'));

-- memberships: a user sees only memberships in orgs they themselves belong to.
create policy memberships_select_member
  on public.memberships
  for select
  using (public.is_org_member(organization_id));

create policy memberships_insert_admin
  on public.memberships
  for insert
  with check (public.has_org_role(organization_id, 'admin'));

create policy memberships_update_admin
  on public.memberships
  for update
  using (public.has_org_role(organization_id, 'admin'))
  with check (public.has_org_role(organization_id, 'admin'));

create policy memberships_delete_admin
  on public.memberships
  for delete
  using (public.has_org_role(organization_id, 'admin'));

-- api_keys: admin-only.
create policy api_keys_select_admin
  on public.api_keys
  for select
  using (public.has_org_role(organization_id, 'admin'));

create policy api_keys_insert_admin
  on public.api_keys
  for insert
  with check (public.has_org_role(organization_id, 'admin'));

create policy api_keys_update_admin
  on public.api_keys
  for update
  using (public.has_org_role(organization_id, 'admin'))
  with check (public.has_org_role(organization_id, 'admin'));

create policy api_keys_delete_admin
  on public.api_keys
  for delete
  using (public.has_org_role(organization_id, 'admin'));
