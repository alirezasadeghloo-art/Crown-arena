-- DOMINEX player profiles
-- Run this file in Supabase SQL Editor for your project.

create table if not exists public.player_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null check (char_length(full_name) between 2 and 100),
  nickname text not null check (char_length(nickname) between 2 and 32),
  pubg_id text not null unique check (pubg_id ~ '^[0-9]{6,20}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists player_profiles_nickname_idx
  on public.player_profiles (lower(nickname));

alter table public.player_profiles enable row level security;

-- Public player directory: only game-facing profile fields are stored here.
drop policy if exists "Player profiles are publicly readable" on public.player_profiles;
create policy "Player profiles are publicly readable"
  on public.player_profiles for select
  using (true);

drop policy if exists "Players can create their own profile" on public.player_profiles;
create policy "Players can create their own profile"
  on public.player_profiles for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Players can update their own profile" on public.player_profiles;
create policy "Players can update their own profile"
  on public.player_profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

create or replace function public.set_player_profile_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_player_profile_updated_at on public.player_profiles;
create trigger set_player_profile_updated_at
before update on public.player_profiles
for each row execute function public.set_player_profile_updated_at();

grant select on public.player_profiles to anon, authenticated;
grant insert, update on public.player_profiles to authenticated;
