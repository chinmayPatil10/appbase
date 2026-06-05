-- Local-dev seed data. Not run in CI / dev / prod environments.
-- Populates one demo org + product for local Angular work.

-- Demo org + product, idempotent.
insert into public.organizations (id, slug, name)
values ('00000000-0000-0000-0000-000000000001', 'demo', 'Demo Org')
on conflict (id) do nothing;

insert into public.products (id, organization_id, slug, name)
values ('00000000-0000-0000-0000-000000000010', '00000000-0000-0000-0000-000000000001', 'web', 'Demo Web Product')
on conflict (id) do nothing;
