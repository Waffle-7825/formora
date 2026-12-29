-- Run in Supabase SQL Editor. Supabase Auth owns the auth.users table.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_name text not null,
  project_type text not null default 'mockup',
  thumbnail_url text,
  project_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.assets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  file_url text not null,
  file_type text,
  file_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.favourites (
  user_id uuid not null references auth.users(id) on delete cascade,
  template_id text not null,
  created_at timestamptz not null default now(),
  primary key(user_id, template_id)
);

create table if not exists public.ai_generations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  prompt text not null,
  result_url text,
  generation_status text not null default 'queued',
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.assets enable row level security;
alter table public.favourites enable row level security;
alter table public.ai_generations enable row level security;

create policy "profiles read own" on public.profiles for select using (auth.uid() = id);
create policy "profiles insert own" on public.profiles for insert with check (auth.uid() = id);
create policy "profiles update own" on public.profiles for update using (auth.uid() = id);

create policy "projects own all" on public.projects for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "assets own all" on public.assets for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "favourites own all" on public.favourites for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "generations own all" on public.ai_generations for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();
