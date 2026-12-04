-- =============================================================================
-- IEU Engineering for Good — Persistent Announcement Comments
-- =============================================================================

create table if not exists public.announcement_comments (
  id text primary key,
  announcement_id text not null references public.announcements(id) on delete cascade,
  author_id uuid references auth.users(id) on delete set null,
  author_name text not null,
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_announcement_comments_announcement_id
  on public.announcement_comments(announcement_id, created_at);

alter table public.announcement_comments enable row level security;

drop policy if exists "announcement_comments_select_authenticated" on public.announcement_comments;
create policy "announcement_comments_select_authenticated"
  on public.announcement_comments for select
  to authenticated
  using ( true );

drop policy if exists "announcement_comments_insert_authenticated" on public.announcement_comments;
create policy "announcement_comments_insert_authenticated"
  on public.announcement_comments for insert
  to authenticated
  with check ( author_id is null or author_id = (select auth.uid()) );

drop policy if exists "announcement_comments_delete_own_or_admin" on public.announcement_comments;
create policy "announcement_comments_delete_own_or_admin"
  on public.announcement_comments for delete
  to authenticated
  using (
    author_id = (select auth.uid())
    or (select public.is_club_admin())
  );

-- Keep announcements.comments_count automatically synced on insert/delete
create or replace function public.sync_announcement_comments_count()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    update public.announcements
      set comments_count = comments_count + 1
      where id = new.announcement_id;
    return new;
  elsif tg_op = 'DELETE' then
    update public.announcements
      set comments_count = greatest(comments_count - 1, 0)
      where id = old.announcement_id;
    return old;
  end if;
  return null;
end;
$$;

revoke execute on function public.sync_announcement_comments_count() from public, anon, authenticated;

drop trigger if exists trg_announcement_comments_count on public.announcement_comments;
create trigger trg_announcement_comments_count
  after insert or delete on public.announcement_comments
  for each row execute function public.sync_announcement_comments_count();

grant select, insert, delete on public.announcement_comments to authenticated;
