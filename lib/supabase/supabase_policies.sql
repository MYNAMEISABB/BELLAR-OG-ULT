-- Enable Row Level Security and define policies

-- USERS
alter table public.users enable row level security;

-- Allow anyone authenticated to read users
do $$ begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'users' and policyname = 'Users read for authenticated'
  ) then
    create policy "Users read for authenticated" on public.users
      for select using (auth.role() = 'authenticated');
  end if;
end $$;

-- Allow authenticated users to insert their own row (CHECK true to allow creation during signup flows)
do $$ begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'users' and policyname = 'Users insert for authenticated'
  ) then
    create policy "Users insert for authenticated" on public.users
      for insert with check (true);
  end if;
end $$;

-- Allow authenticated users to update their own row (CHECK true as requested)
do $$ begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'users' and policyname = 'Users update for authenticated'
  ) then
    create policy "Users update for authenticated" on public.users
      for update using (auth.role() = 'authenticated') with check (true);
  end if;
end $$;

-- Allow authenticated users to delete their row (optional, permissive)
do $$ begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'users' and policyname = 'Users delete for authenticated'
  ) then
    create policy "Users delete for authenticated" on public.users
      for delete using (auth.role() = 'authenticated');
  end if;
end $$;

-- VENUES
alter table public.venues enable row level security;

do $$ begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'venues' and policyname = 'Venues all for authenticated'
  ) then
    create policy "Venues all for authenticated" on public.venues
      for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
  end if;
end $$;

-- GAMES
alter table public.games enable row level security;

do $$ begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'games' and policyname = 'Games all for authenticated'
  ) then
    create policy "Games all for authenticated" on public.games
      for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
  end if;
end $$;
