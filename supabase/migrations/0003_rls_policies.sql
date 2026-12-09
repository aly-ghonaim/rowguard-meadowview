-- ======================================================================
-- RowGuard | Migration 0003: role-based Row-Level Security policies
--
-- Each policy answers: which ROLE may do WHAT to WHICH ROWS. The role comes
-- from current_staff_role() (migration 0002), which reads the caller's own
-- active staff row. A login with no active staff row gets NULL, so every
-- policy below is false for it (SR3, SR7).
-- Everything is "to authenticated": the anon key alone still gets nothing.
-- (select f()) instead of f() lets PostgreSQL run the function once per
-- query instead of once per row.
-- Run once, after 0002. Never edit after commit; add 0004 instead.
-- ======================================================================

begin;

-- ---------------------------------------------------------------- clinic
-- Every active staff member may read clinics (needed to book and to show
-- where an appointment is). Only the manager may change clinic details.
create policy clinic_read_staff on clinic
  for select to authenticated
  using ((select public.current_staff_role()) is not null);

create policy clinic_update_manager on clinic
  for update to authenticated
  using      ((select public.current_staff_role()) = 'manager')
  with check ((select public.current_staff_role()) = 'manager');

-- ----------------------------------------------------------------- staff
-- (staff_read_own from 0002 already lets everyone read their own row.)
-- Reception and nurses may read the list of active doctors (to book, and
-- to see whose appointment it is). The admin may read every staff row.
create policy staff_read_doctors on staff
  for select to authenticated
  using ((select public.current_staff_role()) in ('receptionist', 'nurse')
         and role = 'doctor' and is_active);

create policy staff_read_admin on staff
  for select to authenticated
  using ((select public.current_staff_role()) = 'admin');

-- FR8: only the admin adds staff and changes roles (SR6).
create policy staff_insert_admin on staff
  for insert to authenticated
  with check ((select public.current_staff_role()) = 'admin');

-- The admin may not edit their own row, so nobody can change their own role.
create policy staff_update_admin on staff
  for update to authenticated
  using      ((select public.current_staff_role()) = 'admin' and user_id is distinct from (select auth.uid()))
  with check ((select public.current_staff_role()) = 'admin' and user_id is distinct from (select auth.uid()));

-- Column rule: nobody may write staff_id or user_id from the app. Only the
-- login-link trigger sets user_id; otherwise an admin could attach their
-- own login to a doctor's row and act as that doctor.
revoke insert, update on staff from authenticated;
grant insert (full_name, role, email, is_active) on staff to authenticated;
grant update (full_name, role, email, is_active) on staff to authenticated;

-- --------------------------------------------------------------- patient
-- Reception: every patient (they book and register them, FR1, FR3).
-- Doctor: only patients who have an appointment with them (SR2).
-- Nurse: only patients with an appointment today (FR2, FR5).
-- Manager and admin: no patient rows at all.
create policy patient_read on patient
  for select to authenticated
  using (
    (select public.current_staff_role()) = 'receptionist'
    or exists (
      select 1 from appointment a
      where a.patient_id = patient.patient_id
        and (   (    (select public.current_staff_role()) = 'doctor'
                 and a.doctor_id = (select public.current_staff_id()))
             or (    (select public.current_staff_role()) = 'nurse'
                 and (a.starts_at at time zone 'Europe/London')::date
                     = (now() at time zone 'Europe/London')::date))
    )
  );

create policy patient_insert_reception on patient
  for insert to authenticated
  with check ((select public.current_staff_role()) = 'receptionist');

create policy patient_update_reception on patient
  for update to authenticated
  using      ((select public.current_staff_role()) = 'receptionist')
  with check ((select public.current_staff_role()) = 'receptionist');

-- ----------------------------------------------------------- appointment
-- Reception: all. Doctor: own only (SR2). Nurse: today's only (FR2).
-- Manager: no rows; they get counts from the clinic_appointment_stats view.
create policy appointment_read on appointment
  for select to authenticated
  using (
       (select public.current_staff_role()) = 'receptionist'
    or (    (select public.current_staff_role()) = 'doctor'
        and doctor_id = (select public.current_staff_id()))
    or (    (select public.current_staff_role()) = 'nurse'
        and (starts_at at time zone 'Europe/London')::date
            = (now() at time zone 'Europe/London')::date)
  );

-- FR1 and FR4: only reception books and changes status. There is no DELETE
-- policy: a booking is cancelled by status, never erased.
create policy appointment_insert_reception on appointment
  for insert to authenticated
  with check ((select public.current_staff_role()) = 'receptionist');

create policy appointment_update_reception on appointment
  for update to authenticated
  using      ((select public.current_staff_role()) = 'receptionist')
  with check ((select public.current_staff_role()) = 'receptionist');

-- ----------------------------------------------------------- vital_signs
-- recorded_by is filled by the database from the caller's login, never
-- sent by the app, so nobody can save readings under a colleague's name.
alter table vital_signs alter column recorded_by set default public.current_staff_id();

-- Read: the nurse for today's appointments, and the doctor of that
-- appointment (SR11: reception, manager, admin get nothing).
create policy vital_signs_read on vital_signs
  for select to authenticated
  using (exists (
    select 1 from appointment a
    where a.appointment_id = vital_signs.appointment_id
      and (   (    (select public.current_staff_role()) = 'doctor'
               and a.doctor_id = (select public.current_staff_id()))
           or (    (select public.current_staff_role()) = 'nurse'
               and (a.starts_at at time zone 'Europe/London')::date
                   = (now() at time zone 'Europe/London')::date))
  ));

-- FR5, SR8b: only a nurse records readings, under their own name, for an
-- appointment they can see (today's).
create policy vital_signs_insert_nurse on vital_signs
  for insert to authenticated
  with check (
        (select public.current_staff_role()) = 'nurse'
    and recorded_by = (select public.current_staff_id())
    and exists (select 1 from appointment a where a.appointment_id = vital_signs.appointment_id)
  );

-- ------------------------------------------------------------- diagnosis
alter table diagnosis alter column recorded_by set default public.current_staff_id();

-- SR1, SR2: only the doctor of that appointment reads its diagnosis.
-- Nobody else: not reception, not the nurse, not the manager or admin.
create policy diagnosis_read_own_doctor on diagnosis
  for select to authenticated
  using (
        (select public.current_staff_role()) = 'doctor'
    and exists (select 1 from appointment a
                where a.appointment_id = diagnosis.appointment_id
                  and a.doctor_id = (select public.current_staff_id()))
  );

-- FR6, SR8a: a doctor writes a diagnosis only for their own appointment,
-- under their own name.
create policy diagnosis_insert_own_doctor on diagnosis
  for insert to authenticated
  with check (
        (select public.current_staff_role()) = 'doctor'
    and recorded_by = (select public.current_staff_id())
    and exists (select 1 from appointment a
                where a.appointment_id = diagnosis.appointment_id
                  and a.doctor_id = (select public.current_staff_id()))
  );

-- ------------------------------------------- view: manager's statistics
-- FR7: appointment numbers per clinic, never patient names. The view runs
-- with its owner's rights (it reads appointment rows the manager cannot),
-- so it checks the caller's role itself and returns only counts.
create view clinic_appointment_stats as
select c.clinic_id,
       c.name as clinic_name,
       count(a.appointment_id) filter (
         where (a.starts_at at time zone 'Europe/London')::date
             = (now() at time zone 'Europe/London')::date
           and a.status <> 'cancelled')                            as today,
       count(a.appointment_id) filter (where a.status = 'booked')    as booked,
       count(a.appointment_id) filter (where a.status = 'attended')  as attended,
       count(a.appointment_id) filter (where a.status = 'cancelled') as cancelled,
       count(a.appointment_id) filter (where a.status = 'no_show')   as no_show
from clinic c
left join appointment a on a.clinic_id = c.clinic_id
where (select public.current_staff_role()) = 'manager'
group by c.clinic_id, c.name;

revoke all on clinic_appointment_stats from public, anon;
grant select on clinic_appointment_stats to authenticated;

commit;
