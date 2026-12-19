-- Food poll table for /Taiko-poll/food/
-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> paste -> Run.
-- Safe to re-run. Does not touch the existing `votes` table.

create table if not exists public.food_votes (
  name       text primary key,
  picks      jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.food_votes enable row level security;

grant select, insert, update on public.food_votes to anon, authenticated;

drop policy if exists "food_votes public select" on public.food_votes;
create policy "food_votes public select" on public.food_votes
  for select to anon, authenticated using (true);

drop policy if exists "food_votes public insert" on public.food_votes;
create policy "food_votes public insert" on public.food_votes
  for insert to anon, authenticated with check (true);

drop policy if exists "food_votes public update" on public.food_votes;
create policy "food_votes public update" on public.food_votes
  for update to anon, authenticated using (true) with check (true);

-- Live updates: add the table to the realtime publication (skipped if already added).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'food_votes'
  ) then
    alter publication supabase_realtime add table public.food_votes;
  end if;
end $$;
