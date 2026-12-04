-- =============================================================================
-- IEU Engineering for Good — Auto-create Member Profile on Sign Up & Role Guard
-- =============================================================================

-- 1. Automatically create a `public.profiles` row when a user signs up via Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta_full_name text := nullif(trim(coalesce(new.raw_user_meta_data ->> 'full_name', '')), '');
  fallback_name text := initcap(replace(replace(split_part(coalesce(new.email, ''), '@', 1), '.', ' '), '_', ' '));
begin
  insert into public.profiles (id, email, full_name, title, role)
  values (
    new.id,
    lower(coalesce(new.email, '')),
    coalesce(meta_full_name, nullif(fallback_name, ''), 'Kulüp Üyesi'),
    'Kulüp Üyesi',
    'member'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 2. Prevent non-admin users from escalating their own `role` on profile updates
create or replace function public.prevent_self_role_escalation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.role is distinct from old.role then
    if current_user in ('authenticated', 'anon') and not public.is_club_admin() then
      raise exception 'Only club management can change member roles.';
    end if;
  end if;
  return new;
end;
$$;

revoke execute on function public.prevent_self_role_escalation() from public, anon, authenticated;

drop trigger if exists trg_profiles_prevent_role_escalation on public.profiles;
create trigger trg_profiles_prevent_role_escalation
  before update on public.profiles
  for each row execute function public.prevent_self_role_escalation();
