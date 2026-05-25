-- ============================================================
-- HIDDEN MVP 3 — Supabase schema
-- Apply once via SQL Editor → New query → Run
-- ============================================================

-- ===== ПРОФИЛЬ =====
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text,
  name text,
  avatar_url text,
  is_pro boolean default false,
  pro_until timestamptz,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.profiles enable row level security;

create policy "Users read own profile" on public.profiles
  for select using (auth.uid() = id);
create policy "Users update own profile" on public.profiles
  for update using (auth.uid() = id);
create policy "Users insert own profile" on public.profiles
  for insert with check (auth.uid() = id);

-- ===== ОНБОРДИНГ / PREFS =====
create table public.user_prefs (
  user_id uuid references auth.users on delete cascade primary key,
  goal text,
  frequency text,
  comfort_distance text,
  preferred_time text,
  district text,
  onboarding_completed boolean default false,
  onboarding_completed_at timestamptz,
  updated_at timestamptz default now()
);
alter table public.user_prefs enable row level security;

create policy "Users manage own prefs" on public.user_prefs
  for all using (auth.uid() = user_id);

-- ===== ИСТОРИЯ ПРОБЕЖЕК =====
create table public.runs (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade not null,
  route_id text not null,
  route_title text,
  route_distance text,
  route_duration text,
  pre_mood text,
  pre_intent text,
  post_mood text,
  note text,
  ai_generated boolean default false,
  started_at timestamptz,
  completed_at timestamptz default now()
);
alter table public.runs enable row level security;

create policy "Users manage own runs" on public.runs
  for all using (auth.uid() = user_id);

create index runs_user_id_idx on public.runs(user_id);
create index runs_completed_at_idx on public.runs(completed_at desc);

-- ===== СОХРАНЁННЫЕ AI-МАРШРУТЫ =====
create table public.saved_routes (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade not null,
  title text,
  vibe text,
  distance text,
  duration text,
  path jsonb,
  center jsonb,
  ai_generated boolean default true,
  created_at timestamptz default now()
);
alter table public.saved_routes enable row level security;

create policy "Users manage own saved routes" on public.saved_routes
  for all using (auth.uid() = user_id);

-- ===== СОБЫТИЯ АНАЛИТИКИ =====
create table public.events (
  id bigserial primary key,
  user_id uuid references auth.users on delete set null,
  guest_id text,
  event_name text not null,
  properties jsonb,
  created_at timestamptz default now()
);
alter table public.events enable row level security;

create policy "Anyone can insert events" on public.events
  for insert with check (true);
create policy "Users read own events" on public.events
  for select using (auth.uid() = user_id);

create index events_user_id_idx on public.events(user_id);
create index events_event_name_idx on public.events(event_name);
create index events_created_at_idx on public.events(created_at desc);

-- ===== ТРИГГЕР: создание профиля при регистрации =====
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, name, avatar_url)
  values (
    new.id,
    new.email,
    coalesce(
      new.raw_user_meta_data->>'full_name',
      new.raw_user_meta_data->>'name',
      split_part(new.email, '@', 1)
    ),
    new.raw_user_meta_data->>'avatar_url'
  );
  insert into public.user_prefs (user_id) values (new.id);
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
