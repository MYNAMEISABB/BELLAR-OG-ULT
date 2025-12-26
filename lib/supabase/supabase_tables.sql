-- Supabase schema for Bento Board app
-- This schema is derived from the Dart models in lib/models/

-- Enable required extension for UUID generation
create extension if not exists pgcrypto;

-- USERS TABLE
create table if not exists public.users (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  role text not null,
  avatar text not null,
  level integer not null default 0,
  badge text not null default '',
  wallet_balance integer not null default 0,
  followers_count integer not null default 0,
  -- Mozambique phone number in E.164 format, e.g. +25884XXXXXXX
  phone text null,
  email text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Link app user to Supabase Auth user. We keep the same id by convention.
  constraint fk_users_auth foreign key (id) references auth.users(id) on delete cascade
);

-- Indexes for common access patterns
create index if not exists idx_users_name on public.users using btree (name);
-- Unique phone when present
create unique index if not exists idx_users_phone_unique on public.users (phone) where phone is not null;
-- Validate Mozambique carriers: 82/83 (mCel), 84/85 (Vodacom), 86/87 (Movitel)
do $$ begin
  if not exists (
    select 1 from pg_constraint where conname = 'chk_users_phone_mz_valid'
  ) then
    alter table public.users
      add constraint chk_users_phone_mz_valid
      check (phone is null or phone ~ '^\+258(82|83|84|85|86|87)\d{7}$');
  end if;
end $$;

-- VENUES TABLE
create table if not exists public.venues (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  type text not null,
  image text not null,
  active_sessions integer not null default 0,
  location text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_venues_name on public.venues using btree (name);

-- GAMES TABLE
create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null,
  format text not null,
  location text not null,
  date_time timestamptz not null,
  price integer not null default 0,
  is_free boolean not null default false,
  current_players integer not null default 0,
  max_players integer not null,
  organizer_id uuid not null,
  organizer_name text not null,
  organizer_avatar text not null,
  description text not null,
  venue_image text not null,
  is_public boolean not null default true,
  player_ids text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint fk_games_organizer foreign key (organizer_id) references public.users(id) on delete cascade
);

create index if not exists idx_games_date_time on public.games using btree (date_time);
create index if not exists idx_games_location on public.games using btree (location);
create index if not exists idx_games_player_ids on public.games using gin (player_ids);
