-- ==========================
-- 0) EXTENSIONS
-- ==========================
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ==========================
-- 1) TABLES
-- ==========================

-- users (profile)
create table if not exists public.users (
  id uuid primary key default uuid_generate_v4(),
  email text not null unique,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  last_login_at timestamptz,
  is_email_verified boolean not null default false,
  preferences jsonb default '{}'::jsonb
);

-- quiz_categories
create table if not exists public.quiz_categories (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  description text,
  icon_name text,
  color text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- quizzes
create table if not exists public.quizzes (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,
  title text not null,
  description text,
  category_id uuid references public.quiz_categories(id) on delete set null,
  difficulty text not null check (difficulty in ('Easy','Medium','Hard')),
  is_public boolean not null default false,
  tags text[] default '{}',
  thumbnail_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  question_count integer not null default 0,
  average_score decimal(5,2),
  attempt_count integer not null default 0
);

-- questions
create table if not exists public.questions (
  id uuid primary key default uuid_generate_v4(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  question_text text not null,
  option_a text not null,
  option_b text not null,
  option_c text not null,
  option_d text not null,
  correct_answer text not null check (correct_answer in ('A','B','C','D')),
  explanation text,
  image_url text,
  "order" integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- user_progress
create table if not exists public.user_progress (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  score integer not null default 0,
  total_questions integer not null default 0,
  percentage decimal(5,2) not null default 0.00,
  time_spent_seconds integer not null default 0,
  completed_at timestamptz not null default now(),
  answers jsonb default '[]'::jsonb,
  is_completed boolean not null default true
);

-- user_settings
create table if not exists public.user_settings (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null unique references public.users(id) on delete cascade,
  theme text not null default 'light' check (theme in ('light','dark','system')),
  language text not null default 'en',
  notifications_enabled boolean not null default true,
  sound_enabled boolean not null default true,
  auto_save_progress boolean not null default true,
  show_hints boolean not null default true,
  time_limit_per_question integer default null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- sync_status
create table if not exists public.sync_status (
  id uuid primary key default uuid_generate_v4(),
  entity_type text not null,
  entity_id text not null,
  sync_status text not null check (sync_status in ('pending','synced','failed')),
  last_sync_attempt timestamptz,
  error_message text,
  retry_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- search_history
create table if not exists public.search_history (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,
  search_query text not null,
  result_count integer not null default 0,
  searched_at timestamptz not null default now(),
  category text
);

-- quiz_favorites
create table if not exists public.quiz_favorites (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, quiz_id)
);

-- quiz_shares
create table if not exists public.quiz_shares (
  id uuid primary key default uuid_generate_v4(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  shared_by_user_id uuid not null references public.users(id) on delete cascade,
  shared_with_email text,
  share_token text unique,
  expires_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- quiz_sessions
create table if not exists public.quiz_sessions (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  last_updated_at timestamptz not null default now(),
  score integer,
  total_questions integer not null,
  percentage decimal(5,2),
  time_spent_seconds integer default 0,
  current_question_index integer not null default 0,
  user_answers jsonb default '{}'::jsonb,
  is_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes tối thiểu
create index if not exists idx_users_email on public.users(email);
create index if not exists idx_quiz_categories_is_active on public.quiz_categories(is_active);
create index if not exists idx_quizzes_user_id on public.quizzes(user_id);
create index if not exists idx_quizzes_is_public on public.quizzes(is_public);
create index if not exists idx_quizzes_created_at on public.quizzes(created_at);
create index if not exists idx_quizzes_tags on public.quizzes using gin (tags);
create index if not exists idx_questions_quiz_id on public.questions(quiz_id);
create index if not exists idx_questions_order on public.questions(quiz_id, "order");
create index if not exists idx_user_progress_user_quiz on public.user_progress(user_id, quiz_id);
create index if not exists idx_quiz_sessions_user_quiz on public.quiz_sessions(user_id, quiz_id);
create index if not exists idx_quiz_sessions_active on public.quiz_sessions(user_id, quiz_id, is_completed) where is_completed = false;

-- ==========================
-- 2) FUNCTIONS & TRIGGERS
-- ==========================

-- updated_at helper
create or replace function public.update_updated_at_column()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- quizzes statistics updater (đếm câu hỏi, tính trung bình)
create or replace function public.update_quiz_statistics()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.quizzes
  set question_count = (select count(*) from public.questions where quiz_id = new.quiz_id)
  where id = new.quiz_id;

  update public.quizzes
  set
    average_score = (
      select avg(percentage) from public.user_progress
      where quiz_id = new.quiz_id and is_completed = true
    ),
    attempt_count = (
      select count(*) from public.user_progress where quiz_id = new.quiz_id
    )
  where id = new.quiz_id;

  return new;
end;
$$;

-- quiz_sessions timestamp updater
create or replace function public.update_quiz_sessions_updated_at()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.updated_at = now();
  new.last_updated_at = now();
  return new;
end;
$$;

-- Triggers updated_at
drop trigger if exists update_users_updated_at on public.users;
create trigger update_users_updated_at before update on public.users
for each row execute function public.update_updated_at_column();

drop trigger if exists update_quiz_categories_updated_at on public.quiz_categories;
create trigger update_quiz_categories_updated_at before update on public.quiz_categories
for each row execute function public.update_updated_at_column();

drop trigger if exists update_quizzes_updated_at on public.quizzes;
create trigger update_quizzes_updated_at before update on public.quizzes
for each row execute function public.update_updated_at_column();

drop trigger if exists update_questions_updated_at on public.questions;
create trigger update_questions_updated_at before update on public.questions
for each row execute function public.update_updated_at_column();

drop trigger if exists update_user_settings_updated_at on public.user_settings;
create trigger update_user_settings_updated_at before update on public.user_settings
for each row execute function public.update_updated_at_column();

drop trigger if exists update_sync_status_updated_at on public.sync_status;
create trigger update_sync_status_updated_at before update on public.sync_status
for each row execute function public.update_updated_at_column();

-- Triggers thống kê quiz
drop trigger if exists update_quiz_stats_on_question_change on public.questions;
create trigger update_quiz_stats_on_question_change
after insert or delete on public.questions
for each row execute function public.update_quiz_statistics();

drop trigger if exists update_quiz_stats_on_progress_change on public.user_progress;
create trigger update_quiz_stats_on_progress_change
after insert or update on public.user_progress
for each row execute function public.update_quiz_statistics();

-- Triggers cho quiz_sessions
drop trigger if exists update_quiz_sessions_timestamp on public.quiz_sessions;
create trigger update_quiz_sessions_timestamp
before update on public.quiz_sessions
for each row execute function public.update_quiz_sessions_updated_at();

-- ==========================
-- 3) RLS & POLICIES
-- ==========================

alter table public.users enable row level security;
alter table public.quiz_categories enable row level security;
alter table public.quizzes enable row level security;
alter table public.questions enable row level security;
alter table public.user_progress enable row level security;
alter table public.user_settings enable row level security;
alter table public.sync_status enable row level security;
alter table public.search_history enable row level security;
alter table public.quiz_favorites enable row level security;
alter table public.quiz_shares enable row level security;
alter table public.quiz_sessions enable row level security;

-- users
drop policy if exists "Users can view own profile" on public.users;
create policy "Users can view own profile" on public.users for select using (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.users;
create policy "Users can update own profile" on public.users for update using (auth.uid() = id);

-- quiz_categories (public read)
drop policy if exists "Quiz categories are viewable by everyone" on public.quiz_categories;
create policy "Quiz categories are viewable by everyone" on public.quiz_categories for select using (true);

-- quizzes
drop policy if exists "Users can view public quizzes or own quizzes" on public.quizzes;
create policy "Users can view public quizzes or own quizzes" on public.quizzes for select using (is_public = true or auth.uid() = user_id);
drop policy if exists "Users can create own quizzes" on public.quizzes;
create policy "Users can create own quizzes" on public.quizzes for insert with check (auth.uid() = user_id);
drop policy if exists "Users can update own quizzes" on public.quizzes;
create policy "Users can update own quizzes" on public.quizzes for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users can delete own quizzes" on public.quizzes;
create policy "Users can delete own quizzes" on public.quizzes for delete using (auth.uid() = user_id);

-- questions
drop policy if exists "Users can view questions of accessible quizzes" on public.questions;
create policy "Users can view questions of accessible quizzes" on public.questions
for select using (
  exists (
    select 1 from public.quizzes
    where quizzes.id = questions.quiz_id
      and (quizzes.is_public = true or quizzes.user_id = auth.uid())
  )
);
drop policy if exists "Users can manage questions of own quizzes" on public.questions;
create policy "Users can manage questions of own quizzes" on public.questions
for all using (
  exists (
    select 1 from public.quizzes
    where quizzes.id = questions.quiz_id
      and quizzes.user_id = auth.uid()
  )
) with check (
  exists (
    select 1 from public.quizzes
    where quizzes.id = questions.quiz_id
      and quizzes.user_id = auth.uid()
  )
);

-- user_progress
drop policy if exists "Users can view own progress" on public.user_progress;
create policy "Users can view own progress" on public.user_progress for select using (auth.uid() = user_id);
drop policy if exists "Users can create own progress" on public.user_progress;
create policy "Users can create own progress" on public.user_progress for insert with check (auth.uid() = user_id);
drop policy if exists "Users can update own progress" on public.user_progress;
create policy "Users can update own progress" on public.user_progress for update using (auth.uid() = user_id);

-- user_settings
drop policy if exists "Users can manage own settings" on public.user_settings;
create policy "Users can manage own settings" on public.user_settings for all using (auth.uid() = user_id);

-- search_history
drop policy if exists "Users can manage own search history" on public.search_history;
create policy "Users can manage own search history" on public.search_history for all using (auth.uid() = user_id);

-- quiz_favorites
drop policy if exists "Users can manage own favorites" on public.quiz_favorites;
create policy "Users can manage own favorites" on public.quiz_favorites for all using (auth.uid() = user_id);

-- quiz_shares
drop policy if exists "Users can manage own shares" on public.quiz_shares;
create policy "Users can manage own shares" on public.quiz_shares for all using (auth.uid() = shared_by_user_id);

-- sync_status
drop policy if exists "Users can view own sync status" on public.sync_status;
create policy "Users can view own sync status" on public.sync_status for select using (
  entity_id::uuid = auth.uid() or (entity_type = 'user' and entity_id::uuid = auth.uid())
);
drop policy if exists "Users can create own sync status" on public.sync_status;
create policy "Users can create own sync status" on public.sync_status for insert with check (
  entity_id::uuid = auth.uid() or (entity_type = 'user' and entity_id::uuid = auth.uid())
);
drop policy if exists "Users can update own sync status" on public.sync_status;
create policy "Users can update own sync status" on public.sync_status for update using (
  entity_id::uuid = auth.uid() or (entity_type = 'user' and entity_id::uuid = auth.uid())
);
drop policy if exists "Users can delete own sync status" on public.sync_status;
create policy "Users can delete own sync status" on public.sync_status for delete using (
  entity_id::uuid = auth.uid() or (entity_type = 'user' and entity_id::uuid = auth.uid())
);

-- ==========================
-- 4) TRIGGERS ĐỒNG BỘ AUTH → PUBLIC.USERS
-- ==========================

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email, display_name, is_email_verified, created_at, updated_at)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'display_name', null),
    (new.email_confirmed_at is not null),
    now(),
    now()
  )
  on conflict (id) do nothing;

  insert into public.user_settings (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

create or replace function public.handle_auth_user_updated()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.users
  set
    is_email_verified = (new.email_confirmed_at is not null),
    last_login_at = coalesce(new.last_sign_in_at, current_timestamp),
    updated_at = now()
  where id = new.id;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

drop trigger if exists on_auth_user_updated on auth.users;
create trigger on_auth_user_updated
after update on auth.users
for each row execute function public.handle_auth_user_updated();

-- Backfill user đang có trong auth
insert into public.users (id, email, display_name, is_email_verified, created_at, updated_at)
select
  u.id,
  u.email,
  coalesce(u.raw_user_meta_data->>'display_name', null),
  (u.email_confirmed_at is not null),
  now(),
  now()
from auth.users u
on conflict (id) do nothing;

-- ==========================
-- 5) SEED DỮ LIỆU TỐI THIỂU
-- ==========================
insert into public.quiz_categories (name, description, icon_name, color) values
('General Knowledge', 'Test your general knowledge across various topics', 'book', '#3B82F6'),
('Science', 'Physics, chemistry, biology', 'flask', '#10B981'),
('History', 'Historical events and figures', 'clock', '#F59E0B'),
('Technology', 'Programming, computers, and technology', 'computer', '#8B5CF6')
on conflict do nothing;