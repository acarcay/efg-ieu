-- =============================================================================
-- IUE Tech Club — Supabase PostgreSQL Schema & Initial Seed Data
-- Project: iue-tech-club (umkuedurwrjdqmcakltv) | Region: eu-central-1
-- =============================================================================

-- 1. PROFILES TABLE (Linked to auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text not null,
  avatar_url text,
  title text default 'Yazılım Takımı · Takım Yöneticisi',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "profiles_select_authenticated"
  on public.profiles for select
  to authenticated, anon
  using ( true );

create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check ( (select auth.uid()) = id );

create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using ( (select auth.uid()) = id )
  with check ( (select auth.uid()) = id );

-- 2. TEAMS & TEAM MEMBERS
create table if not exists public.teams (
  id text primary key,
  name text not null,
  category text not null default 'software',
  member_count integer not null default 1,
  progress_percent integer not null default 0,
  description text not null default '',
  created_at timestamptz not null default now()
);

alter table public.teams enable row level security;

create policy "teams_select_all"
  on public.teams for select
  to authenticated, anon
  using ( true );

create policy "teams_insert_all"
  on public.teams for insert
  to authenticated, anon
  with check ( true );

create policy "teams_update_all"
  on public.teams for update
  to authenticated, anon
  using ( true )
  with check ( true );

create table if not exists public.team_members (
  id text primary key,
  team_id text not null references public.teams(id) on delete cascade,
  full_name text not null,
  role_title text not null default 'Üye',
  is_lead boolean not null default false,
  email text not null default '',
  avatar_url text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_team_members_team_id on public.team_members(team_id);

alter table public.team_members enable row level security;

create policy "team_members_select_all"
  on public.team_members for select
  to authenticated, anon
  using ( true );

create policy "team_members_insert_all"
  on public.team_members for insert
  to authenticated, anon
  with check ( true );

-- 3. TASKS, SUBTASKS & ATTACHMENTS
create table if not exists public.tasks (
  id text primary key,
  title text not null,
  team text not null default 'software',
  priority text not null default 'medium',
  due_date timestamptz not null,
  status text not null default 'inProgress',
  description text not null default '',
  assignee_name text not null default 'Acar Acay',
  assignee_avatar_url text,
  created_at timestamptz not null default now()
);

create index if not exists idx_tasks_due_date on public.tasks(due_date);
create index if not exists idx_tasks_status on public.tasks(status);

alter table public.tasks enable row level security;

create policy "tasks_select_all"
  on public.tasks for select
  to authenticated, anon
  using ( true );

create policy "tasks_insert_all"
  on public.tasks for insert
  to authenticated, anon
  with check ( true );

create policy "tasks_update_all"
  on public.tasks for update
  to authenticated, anon
  using ( true )
  with check ( true );

create policy "tasks_delete_all"
  on public.tasks for delete
  to authenticated, anon
  using ( true );

create table if not exists public.task_subtasks (
  id text primary key,
  task_id text not null references public.tasks(id) on delete cascade,
  title text not null,
  is_completed boolean not null default false,
  sort_order integer not null default 0
);

create index if not exists idx_task_subtasks_task_id on public.task_subtasks(task_id);

alter table public.task_subtasks enable row level security;

create policy "task_subtasks_select_all"
  on public.task_subtasks for select
  to authenticated, anon
  using ( true );

create policy "task_subtasks_insert_all"
  on public.task_subtasks for insert
  to authenticated, anon
  with check ( true );

create policy "task_subtasks_update_all"
  on public.task_subtasks for update
  to authenticated, anon
  using ( true )
  with check ( true );

create policy "task_subtasks_delete_all"
  on public.task_subtasks for delete
  to authenticated, anon
  using ( true );

create table if not exists public.task_attachments (
  id text primary key,
  task_id text not null references public.tasks(id) on delete cascade,
  file_name text not null,
  file_size_label text not null,
  file_url text
);

create index if not exists idx_task_attachments_task_id on public.task_attachments(task_id);

alter table public.task_attachments enable row level security;

create policy "task_attachments_select_all"
  on public.task_attachments for select
  to authenticated, anon
  using ( true );

create policy "task_attachments_insert_all"
  on public.task_attachments for insert
  to authenticated, anon
  with check ( true );

-- 4. ANNOUNCEMENTS
create table if not exists public.announcements (
  id text primary key,
  title text not null,
  content text not null,
  date_label text not null,
  author_department text not null default 'Yönetim',
  category text not null default 'general',
  is_important boolean not null default false,
  likes_count integer not null default 0,
  comments_count integer not null default 0,
  is_liked boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.announcements enable row level security;

create policy "announcements_select_all"
  on public.announcements for select
  to authenticated, anon
  using ( true );

create policy "announcements_insert_all"
  on public.announcements for insert
  to authenticated, anon
  with check ( true );

create policy "announcements_update_all"
  on public.announcements for update
  to authenticated, anon
  using ( true )
  with check ( true );

-- 5. CALENDAR EVENTS
create table if not exists public.calendar_events (
  id text primary key,
  title text not null,
  event_date timestamptz not null,
  time_label text not null default 'Tüm gün',
  subtitle text not null default '',
  accent text not null default 'orange',
  created_at timestamptz not null default now()
);

create index if not exists idx_calendar_events_date on public.calendar_events(event_date);

alter table public.calendar_events enable row level security;

create policy "calendar_events_select_all"
  on public.calendar_events for select
  to authenticated, anon
  using ( true );

create policy "calendar_events_insert_all"
  on public.calendar_events for insert
  to authenticated, anon
  with check ( true );

-- 6. NOTIFICATIONS
create table if not exists public.notifications (
  id text primary key,
  title text not null,
  description text not null default '',
  timestamp_label text not null default 'Şimdi',
  type text not null default 'system',
  time_group text not null default 'today',
  is_unread boolean not null default true,
  target_task_id text,
  opens_announcements boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;

create policy "notifications_select_all"
  on public.notifications for select
  to authenticated, anon
  using ( true );

create policy "notifications_update_all"
  on public.notifications for update
  to authenticated, anon
  using ( true )
  with check ( true );

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to anon, authenticated;
