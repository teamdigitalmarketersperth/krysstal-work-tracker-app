-- Krysstal Work Tracker: team database for Supabase.
-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run.
-- It is safe to run again.
-- The app opens without sign-in; the members table and its functions are kept but unused.

-- Who may use the tracker. The first person to sign in becomes the admin.
create table if not exists public.members (
  email      text primary key check (email = lower(email)),
  role       text not null default 'member' check (role in ('admin', 'member')),
  added_at   timestamptz not null default now()
);

-- One row per task; the task itself is stored as JSON.
create table if not exists public.tasks (
  id          text primary key,
  data        jsonb not null,
  updated_at  timestamptz not null default now(),
  updated_by  text
);

-- Shared settings (task categories). One row with id 'main'.
create table if not exists public.app_settings (
  id          text primary key,
  data        jsonb not null,
  updated_at  timestamptz not null default now()
);

alter table public.members      enable row level security;
alter table public.tasks        enable row level security;
alter table public.app_settings enable row level security;

create or replace function public.is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where email = lower(auth.jwt() ->> 'email'));
$$;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where email = lower(auth.jwt() ->> 'email') and role = 'admin');
$$;

-- Called by the app after sign-in. Makes the very first user the admin,
-- then reports whether the signed-in email is on the team.
create or replace function public.claim_admin() returns boolean
language plpgsql security definer set search_path = public as $$
declare e text := lower(auth.jwt() ->> 'email');
begin
  if e is null or e = '' then return false; end if;
  lock table public.members in exclusive mode;
  if not exists (select 1 from public.members) then
    insert into public.members (email, role) values (e, 'admin');
  end if;
  return exists (select 1 from public.members where email = e);
end $$;

revoke all on function public.is_member()   from public, anon;
revoke all on function public.is_admin()    from public, anon;
revoke all on function public.claim_admin() from public, anon;
grant execute on function public.is_member()   to authenticated;
grant execute on function public.is_admin()    to authenticated;
grant execute on function public.claim_admin() to authenticated;

drop policy if exists "members read members" on public.members;
drop policy if exists "admins add members"   on public.members;
drop policy if exists "admins edit members"  on public.members;
drop policy if exists "admins remove members" on public.members;
create policy "members read members"  on public.members for select to authenticated using (public.is_member());
create policy "admins add members"    on public.members for insert to authenticated with check (public.is_admin() and email = lower(email));
create policy "admins edit members"   on public.members for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admins remove members" on public.members for delete to authenticated using (public.is_admin());

-- Open link, no sign-in: anyone with the site (or the public key) can read, edit and delete tasks and settings.
drop policy if exists "team uses tasks" on public.tasks;
drop policy if exists "anyone uses tasks" on public.tasks;
create policy "anyone uses tasks" on public.tasks for all to anon, authenticated
  using (true) with check (true);

drop policy if exists "team uses settings" on public.app_settings;
drop policy if exists "anyone uses settings" on public.app_settings;
create policy "anyone uses settings" on public.app_settings for all to anon, authenticated
  using (true) with check (true);

grant select, insert, update, delete on public.tasks, public.app_settings to anon, authenticated;
grant select, insert, update, delete on public.members to authenticated;
revoke all on public.members from anon;

-- Live updates between devices.
do $$
begin
  begin alter publication supabase_realtime add table public.tasks;        exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.app_settings; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.members;      exception when duplicate_object then null; end;
end $$;
