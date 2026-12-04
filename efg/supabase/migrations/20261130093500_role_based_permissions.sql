-- =============================================================================
-- IUE Tech Club — Role-Based Access Control (RBAC) & Account Deletion
-- Management Roles: president, vice_president, secretary_general, team_lead
-- Regular Role: member
-- =============================================================================

-- 1. Add `role` column to `public.profiles`
alter table public.profiles
  add column if not exists role text not null default 'member'
  constraint profiles_role_check
  check (role in ('president', 'vice_president', 'secretary_general', 'team_lead', 'member'));

-- Update default title for newly created member profiles
alter table public.profiles
  alter column title set default 'Kulüp Üyesi';

create index if not exists idx_profiles_id_role on public.profiles(id, role);

-- 2. Helper function to check whether the current authenticated user is in club management
create or replace function public.is_club_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = (select auth.uid())
      and role in ('president', 'vice_president', 'secretary_general', 'team_lead')
  );
$$;

revoke execute on function public.is_club_admin() from public, anon;
grant execute on function public.is_club_admin() to authenticated;

-- 3. Self-service account deletion RPC for App Store / Play Store compliance
drop policy if exists "profiles_delete_own" on public.profiles;
create policy "profiles_delete_own"
  on public.profiles for delete
  to authenticated
  using ( (select auth.uid()) = id );

create or replace function public.delete_user_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_user_id uuid := (select auth.uid());
begin
  if current_user_id is null then
    raise exception 'Not authenticated';
  end if;

  delete from public.profiles where id = current_user_id;
  delete from auth.users where id = current_user_id;
end;
$$;

revoke execute on function public.delete_user_account() from public, anon;
grant execute on function public.delete_user_account() to authenticated;

-- 4. Restrict write operations (INSERT / DELETE) on club resources to management roles
drop policy if exists "tasks_insert_all" on public.tasks;
drop policy if exists "tasks_insert_admin_only" on public.tasks;
create policy "tasks_insert_admin_only"
  on public.tasks for insert
  to authenticated
  with check ( (select public.is_club_admin()) );

drop policy if exists "tasks_delete_all" on public.tasks;
drop policy if exists "tasks_delete_admin_only" on public.tasks;
create policy "tasks_delete_admin_only"
  on public.tasks for delete
  to authenticated
  using ( (select public.is_club_admin()) );

drop policy if exists "announcements_insert_all" on public.announcements;
drop policy if exists "announcements_insert_admin_only" on public.announcements;
create policy "announcements_insert_admin_only"
  on public.announcements for insert
  to authenticated
  with check ( (select public.is_club_admin()) );

drop policy if exists "calendar_events_insert_all" on public.calendar_events;
drop policy if exists "calendar_events_insert_admin_only" on public.calendar_events;
create policy "calendar_events_insert_admin_only"
  on public.calendar_events for insert
  to authenticated
  with check ( (select public.is_club_admin()) );

drop policy if exists "teams_insert_all" on public.teams;
drop policy if exists "teams_insert_admin_only" on public.teams;
create policy "teams_insert_admin_only"
  on public.teams for insert
  to authenticated
  with check ( (select public.is_club_admin()) );

drop policy if exists "team_members_insert_all" on public.team_members;
drop policy if exists "team_members_insert_admin_only" on public.team_members;
create policy "team_members_insert_admin_only"
  on public.team_members for insert
  to authenticated
  with check ( (select public.is_club_admin()) );

-- 5. Sync official EFG IEU club teams
insert into public.teams (id, name, category, member_count, progress_percent, description)
values
  ('social-media', 'Sosyal Medya Takımı', 'socialMedia', 9, 75, 'Kulübün dijital mecralardaki iletişim stratejisini, içerik takvimini, görsel paylaşımlarını ve topluluk etkileşimini yönetir.'),
  ('events', 'Etkinlik Takımı', 'events', 8, 68, 'Kulüp içi ve kampüs genelindeki zirve, söyleşi, atölye ve sosyal organizasyonların uçtan uca planlanmasını yürütür.'),
  ('social-projects', 'Sosyal Proje Takımı', 'socialProjects', 8, 62, 'Toplumsal fayda odaklı sosyal sorumluluk projelerini, saha çalışmalarını ve sürdürülebilir farkındalık kampanyalarını geliştirir.'),
  ('partnerships', 'İş Birliği Takımı', 'partnerships', 8, 70, 'Diğer öğrenci toplulukları, kurumlar ve üniversite paydaşlarıyla ortak projeler ve stratejik iş birlikleri kurar.'),
  ('audit-board', 'Denetim Kurulu', 'auditBoard', 7, 85, 'Kulüp faaliyetlerinin tüzüğe uygunluğunu, süreç şeffaflığını ve takım içi koordinasyon standartlarını denetler.'),
  ('sponsorship', 'Sponsorluk ve Finansman Takımı', 'sponsorship', 8, 80, 'Etkinlik ve projeler için kurumsal sponsorluk dosyalarını, bütçe planlamasını ve finansman ilişkilerini koordine eder.')
on conflict (id) do update set
  name = excluded.name,
  category = excluded.category,
  member_count = excluded.member_count,
  progress_percent = excluded.progress_percent,
  description = excluded.description;

