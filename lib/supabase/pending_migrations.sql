-- Pending migrations for Supabase schema
--
-- This file is intentionally minimal. Your **authoritative** schema and
-- security configuration now live in:
--   - lib/supabase/supabase_tables.sql   (tables, columns, indexes)
--   - lib/supabase/supabase_policies.sql (RLS + policies)
--
-- Use this file **only** for incremental changes that need to be
-- re-applied on top of the base schema (for example, adding a new
-- column, index, or tweaking a policy after the initial deploy).
--
-- Add phone column to users with validation and unique index
alter table public.users
  add column if not exists phone text;

create unique index if not exists idx_users_phone_unique on public.users (phone) where phone is not null;

do $$ begin
  if not exists (
    select 1 from pg_constraint where conname = 'chk_users_phone_mz_valid'
  ) then
    alter table public.users
      add constraint chk_users_phone_mz_valid
      check (phone is null or phone ~ '^\+258(82|83|84|85|86|87)\d{7}$');
  end if;
end $$;

