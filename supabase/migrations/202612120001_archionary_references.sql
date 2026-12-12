create table if not exists public.archionary_references (
 id uuid primary key default gen_random_uuid(),
 content_type text not null check(content_type in ('doc','dictionary','honour')),
 content_id uuid not null,
 label text not null,
 url text not null check(url ~* '^https?://'),
 created_at timestamptz not null default now()
);
create index if not exists archionary_references_content_idx on public.archionary_references(content_type,content_id);
alter table public.archionary_references enable row level security;
drop policy if exists "public read references for published content" on public.archionary_references;
create policy "public read references for published content" on public.archionary_references for select to anon,authenticated using (
 (content_type='doc' and exists(select 1 from public.archionary_docs d where d.id=content_id and d.published=true))
 or (content_type='dictionary' and exists(select 1 from public.archionary_dictionary_entries d where d.id=content_id and d.published=true))
 or (content_type='honour' and exists(select 1 from public.archionary_honours h where h.id=content_id and h.published=true))
 or private.is_archionary_admin()
);
drop policy if exists "admins manage references" on public.archionary_references;
create policy "admins manage references" on public.archionary_references for all to authenticated using(private.is_archionary_admin()) with check(private.is_archionary_admin());
grant select on public.archionary_references to anon,authenticated;
grant insert,update,delete on public.archionary_references to authenticated;
