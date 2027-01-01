create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, life_stage text, focus_areas text[] not null default '{}',
 available_time text, main_challenge text, preferred_approach text, intention text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.goals (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null check(char_length(title) between 1 and 180),
 category text not null default 'Personal growth', description text, target_date date,
 status text not null default 'active' check(status in ('active','completed','paused')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.habits (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null check(char_length(title) between 1 and 120), frequency text not null default 'daily', created_at timestamptz not null default now()
);
create table if not exists public.habit_checkins (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 habit_id uuid not null references public.habits(id) on delete cascade, completed_on date not null default current_date,
 created_at timestamptz not null default now(), unique(habit_id,completed_on)
);
create table if not exists public.journal_entries (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text, body text not null, mood text, entry_date date not null default current_date,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.learning_progress (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 course_slug text not null, lesson_slug text not null, status text not null default 'started' check(status in ('started','completed')),
 completed_at timestamptz, created_at timestamptz not null default now(), unique(user_id,course_slug,lesson_slug)
);
create table if not exists public.transactions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null, amount numeric(14,2) not null check(amount>=0),
 transaction_type text not null check(transaction_type in ('income','expense','saving')), category text,
 transaction_date date not null default current_date, created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.goals enable row level security;
alter table public.habits enable row level security;
alter table public.habit_checkins enable row level security;
alter table public.journal_entries enable row level security;
alter table public.learning_progress enable row level security;
alter table public.transactions enable row level security;
create policy "profile_own_select" on public.profiles for select using(auth.uid()=id);
create policy "profile_own_insert" on public.profiles for insert with check(auth.uid()=id);
create policy "profile_own_update" on public.profiles for update using(auth.uid()=id) with check(auth.uid()=id);
create policy "goals_own" on public.goals for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "habits_own" on public.habits for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "checkins_own" on public.habit_checkins for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "journals_own" on public.journal_entries for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "learning_own" on public.learning_progress for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "transactions_own" on public.transactions for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name','')); return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
