-- Padel Stand: eenmalig uitvoeren in Supabase > SQL Editor

create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  active boolean not null default true,
  n int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  date date not null,
  fmt text not null check (fmt in ('mini','set')),
  a1 uuid not null references public.players(id),
  a2 uuid not null references public.players(id),
  b1 uuid not null references public.players(id),
  b2 uuid not null references public.players(id),
  ga int not null check (ga between 0 and 7),
  gb int not null check (gb between 0 and 7),
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);

alter table public.players enable row level security;
alter table public.matches enable row level security;

grant select, insert, update on public.players to authenticated;
grant select, insert, delete on public.matches to authenticated;

-- Alleen ingelogde spelers mogen lezen en schrijven
create policy "spelers lezen"      on public.players for select to authenticated using (true);
create policy "spelers toevoegen"  on public.players for insert to authenticated with check (true);
create policy "spelers wijzigen"   on public.players for update to authenticated using (true) with check (true);
create policy "potjes lezen"       on public.matches for select to authenticated using (true);
create policy "potjes toevoegen"   on public.matches for insert to authenticated with check (true);
create policy "potjes wissen"      on public.matches for delete to authenticated using (true);

-- Live bijwerken op alle telefoons
alter publication supabase_realtime add table public.players, public.matches;
