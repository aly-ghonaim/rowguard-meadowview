-- ======================================================================
-- RowGuard | Migration 0008: safe status change (optimistic locking)
-- Owner: Aly (database)
--
-- Problem: two receptionists open the same booking. One marks it attended,
-- the other marks it cancelled. Today the last save wins and nobody notices.
-- This is called a lost update.
--
-- Fix: every booking has a version number that goes up by 1 on every change.
-- The app sends back the version it read. If the booking has moved on, the
-- save is refused and the user reloads. Nobody waits for a lock, so it is
-- called optimistic locking.
--
-- Run once, after 0006. Run it BEFORE installing the app that uses it: the
-- new app reads the version column. The old app still works after it.
-- Never edit after commit.
-- ======================================================================

begin;

alter table appointment add column version int not null default 1;

-- 1. The database counts, not the app: a version sent by the app is ignored.
create function public.set_appointment_version()
returns trigger language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.version := 1;
  else
    new.version := old.version + 1;
  end if;
  return new;
end;
$$;

revoke all on function public.set_appointment_version() from public, anon, authenticated;

create trigger set_appointment_version
  before insert or update on appointment
  for each row execute function public.set_appointment_version();

-- 2. Change the status only if nobody changed the booking first.
--    Returns the new version. SECURITY INVOKER (the default), so the GRANTs
--    and RLS still apply to the caller.
create function public.set_appointment_status(
  p_appointment_id uuid, p_status text, p_version int)
returns int
language plpgsql
set search_path = ''
as $$
declare
  new_version int;
begin
  -- RLS already refuses the other roles, but silently (0 rows). Without this
  -- check they would get the "someone else changed it" message below.
  if public.current_staff_role() is distinct from 'receptionist' then
    raise exception 'Only reception can change a booking.'
      using errcode = 'insufficient_privilege';
  end if;

  -- Check and save in ONE statement. If two saves arrive together, the second
  -- waits for the first, checks the version again and finds no row.
  update public.appointment
     set status = p_status
   where appointment_id = p_appointment_id
     and version = p_version
  returning version into new_version;

  if not found then
    -- PT409 makes the Supabase API answer HTTP 409 (conflict). Not 40001:
    -- that code means "try again", and a retry would fail forever.
    raise exception 'Someone else changed this booking. Reload and try again.'
      using errcode = 'PT409';
  end if;

  return new_version;

exception
  when unique_violation then
    raise exception 'That doctor already has a booking at that time.'
      using errcode = 'unique_violation';
  when check_violation then
    raise exception 'That is not a valid status.'
      using errcode = 'check_violation';
end;
$$;

revoke all on function public.set_appointment_status(uuid, text, int) from public, anon;
grant execute on function public.set_appointment_status(uuid, text, int) to authenticated;

commit;
