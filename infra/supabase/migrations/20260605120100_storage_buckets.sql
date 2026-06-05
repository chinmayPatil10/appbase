-- Migration: storage_buckets
-- Per-org image storage for Help Center articles and Changelog covers.
-- One bucket holds images for all orgs; objects are namespaced by
-- "<organization_id>/<product_id>/..." and RLS enforces tenant scoping.

insert into storage.buckets (id, name, public)
values
  ('article-images', 'article-images', true),
  ('changelog-images', 'changelog-images', true)
on conflict (id) do nothing;

-- Helper: derive organization_id from the first path segment.
create or replace function public.storage_path_org_id(p_path text)
returns uuid
language sql
immutable
as $$
  select case
    when p_path ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/'
      then (split_part(p_path, '/', 1))::uuid
    else null
  end;
$$;

-- Public read on objects in both buckets (these power public-facing pages).
create policy article_images_public_read
  on storage.objects
  for select
  using (bucket_id = 'article-images');

create policy changelog_images_public_read
  on storage.objects
  for select
  using (bucket_id = 'changelog-images');

-- Writes restricted to org members (editor+).
create policy article_images_member_write
  on storage.objects
  for insert
  with check (
    bucket_id = 'article-images'
    and public.has_org_role(public.storage_path_org_id(name), 'editor')
  );

create policy article_images_member_update
  on storage.objects
  for update
  using (
    bucket_id = 'article-images'
    and public.has_org_role(public.storage_path_org_id(name), 'editor')
  );

create policy article_images_member_delete
  on storage.objects
  for delete
  using (
    bucket_id = 'article-images'
    and public.has_org_role(public.storage_path_org_id(name), 'editor')
  );

create policy changelog_images_member_write
  on storage.objects
  for insert
  with check (
    bucket_id = 'changelog-images'
    and public.has_org_role(public.storage_path_org_id(name), 'editor')
  );

create policy changelog_images_member_update
  on storage.objects
  for update
  using (
    bucket_id = 'changelog-images'
    and public.has_org_role(public.storage_path_org_id(name), 'editor')
  );

create policy changelog_images_member_delete
  on storage.objects
  for delete
  using (
    bucket_id = 'changelog-images'
    and public.has_org_role(public.storage_path_org_id(name), 'editor')
  );
