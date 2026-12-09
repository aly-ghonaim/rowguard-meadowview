-- ======================================================================
-- RowGuard | Migration 0004: weekly clinic schedule + booking rules
--
-- Normalisation: clinic.opening_hours held free text such as
-- "Mon-Fri 09:00-17:00". One column held several facts (days, start, end),
-- so it was not atomic (1NF) and the database could not check a booking
-- against it. It is replaced by clinic_session: one row per doctor, per
-- clinic, per weekday, with a start and end time.
--
-- Rules the DATABASE now enforces on every booking (trigger below):
--   * doctor_id is an active staff member with role 'doctor' (SR8a)
--   * the time is inside that doctor's session at that clinic, that weekday
--   * the time is on the 30-minute slot grid
-- Times are hospital time (Europe/London); starts_at is stored in UTC.
-- Run once, after 0003. Never edit after commit; add 0005 instead.
-- ======================================================================

begin;

-- 1. The slot length, in one place (the trigger and available_slots use it).
create or replace function public.slot_minutes()
returns int language sql immutable as $$ select 30 $$;

-- 2. Weekly sessions. weekday: 1 = Monday ... 7 = Sunday (ISO).
create table clinic_session (
  session_id uuid primary key default gen_random_uuid(),
  clinic_id  uuid not null,
  doctor_id  uuid not null,
  weekday    smallint not null,
  starts     time not null,
  ends       time not null,
  constraint clinic_session_clinic_id_fkey foreign key (clinic_id)
    references clinic (clinic_id) on delete restrict,
  constraint clinic_session_doctor_id_fkey foreign key (doctor_id)
    references staff (staff_id) on delete restrict,
  constraint clinic_session_weekday_chk check (weekday between 1 and 7),
  constraint clinic_session_order_chk   check (ends > starts),
  -- Sessions start and end on the slot grid (e.g. 16:00, 16:30), whole minutes.
  constraint clinic_session_grid_chk check (
        extract(minute from starts)::int % 30 = 0 and extract(second from starts) = 0
    and extract(minute from ends)::int   % 30 = 0 and extract(second from ends)   = 0),
  constraint clinic_session_unique_key unique (doctor_id, weekday, starts)
);

alter table clinic_session enable row level security;

-- A doctor cannot be in two sessions that overlap on the same weekday,
-- even at different clinics. A CHECK sees one row only, so this is a trigger.
create or replace function public.check_session_overlap()
returns trigger language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1 from public.clinic_session s
    where s.doctor_id = new.doctor_id
      and s.weekday   = new.weekday
      and s.session_id <> new.session_id
      and s.starts < new.ends and new.starts < s.ends
  ) then
    raise exception 'This doctor already works another session at that time.'
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger check_session_overlap
  before insert or update on clinic_session
  for each row execute function public.check_session_overlap();

-- Every active staff member may read the schedule; only the manager
-- (who runs the clinics) may change it.
create policy clinic_session_read_staff on clinic_session
  for select to authenticated
  using ((select public.current_staff_role()) is not null);

create policy clinic_session_write_manager on clinic_session
  for all to authenticated
  using      ((select public.current_staff_role()) = 'manager')
  with check ((select public.current_staff_role()) = 'manager');

-- The manager builds the schedule, so they must see the list of doctors too
-- (0003 allowed reception and nurses only). Replaced, not edited, because
-- 0003 has already run.
drop policy staff_read_doctors on staff;
create policy staff_read_doctors on staff
  for select to authenticated
  using ((select public.current_staff_role()) in ('receptionist', 'nurse', 'manager')
         and role = 'doctor' and is_active);

-- 3. The free-text column goes (its facts now live in clinic_session).
alter table clinic drop column opening_hours;

-- 4. Booking rule trigger. SECURITY DEFINER so it can always read staff and
--    clinic_session, whatever the caller's own row rules are; empty
--    search_path so nothing can be swapped in; not callable from the app.
create or replace function public.check_appointment_slot()
returns trigger language plpgsql
security definer
set search_path = ''
as $$
declare
  local_ts timestamp := new.starts_at at time zone 'Europe/London';
begin
  if not exists (select 1 from public.staff
                 where staff_id = new.doctor_id and role = 'doctor' and is_active) then
    raise exception 'The chosen doctor is not an active doctor.'
      using errcode = 'check_violation';
  end if;

  if extract(second from local_ts) <> 0
     or extract(minute from local_ts)::int % public.slot_minutes() <> 0 then
    raise exception 'Appointments start on the hour or half hour.'
      using errcode = 'check_violation';
  end if;

  if not exists (
    select 1 from public.clinic_session s
    where s.clinic_id = new.clinic_id
      and s.doctor_id = new.doctor_id
      and s.weekday   = extract(isodow from local_ts)
      and local_ts::time >= s.starts
      and local_ts::time + make_interval(mins => public.slot_minutes()) <= s.ends
  ) then
    raise exception 'The doctor does not work at this clinic at that time.'
      using errcode = 'check_violation';
  end if;

  return new;
end;
$$;

revoke all on function public.check_appointment_slot() from public, anon, authenticated;
revoke all on function public.check_session_overlap()  from public, anon, authenticated;

-- Only when the time, doctor or clinic changes: a status change
-- (attended, cancelled...) on an old booking is not re-checked.
create trigger check_appointment_slot
  before insert or update of starts_at, doctor_id, clinic_id on appointment
  for each row execute function public.check_appointment_slot();

-- 5. Free slots for one doctor, at one clinic, on one day (hospital date).
--    SECURITY INVOKER (the default): it only sees bookings the caller may
--    see, so it reveals nothing new. Returns start times in UTC.
create or replace function public.available_slots(p_clinic_id uuid, p_doctor_id uuid, p_day date)
returns table (slot_start timestamptz)
language sql stable
set search_path = ''
as $$
  select (p_day + s.starts + k * make_interval(mins => public.slot_minutes())) at time zone 'Europe/London'
  from public.clinic_session s
  cross join generate_series(
    0, (extract(epoch from (s.ends - s.starts)) / 60 / public.slot_minutes())::int - 1) as k
  where s.clinic_id = p_clinic_id
    and s.doctor_id = p_doctor_id
    and s.weekday   = extract(isodow from p_day)
    and (p_day + s.starts + k * make_interval(mins => public.slot_minutes())) at time zone 'Europe/London' > now()
    and not exists (
      select 1 from public.appointment a
      where a.doctor_id = p_doctor_id
        and a.status <> 'cancelled'
        and a.starts_at = (p_day + s.starts + k * make_interval(mins => public.slot_minutes())) at time zone 'Europe/London')
  order by 1;
$$;

revoke all on function public.available_slots(uuid, uuid, date) from public, anon;
grant execute on function public.available_slots(uuid, uuid, date) to authenticated;

commit;
