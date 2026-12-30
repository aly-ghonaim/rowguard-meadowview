-- ======================================================================
-- RowGuard | Migration 0006: GRANT and REVOKE (least privilege)
-- Owner: Badrawy (security)
--
-- Problem: Supabase's default privileges give the anon and authenticated
-- roles access to our tables, including TRUNCATE, and we never removed them.
-- Only RLS was protecting the data. If RLS is switched off on a table by
-- mistake, or a new table is added without RLS, anyone with the public key
-- can read it. RLS also does not apply to TRUNCATE.
--
-- Fix: remove everything, then give back only what the permission matrix
-- allows. Each request is now checked two times:
--   GRANT: can this role do this action on this table?
--   RLS (0003, 0004): which rows can it reach?
--
-- service_role and postgres are not changed, Supabase needs them.
-- Run once, after 0005. Never edit after commit.
-- ======================================================================

begin;

-- 1. Remove all privileges. This also removes the column grants on staff
--    from 0003, so they are granted again below.
revoke all on all tables in schema public from anon, authenticated;

-- New tables (for example the audit log) also start with no access.
alter default privileges for role postgres in schema public
  revoke all on tables from anon, authenticated;

-- 2. Give back what the matrix allows. anon gets nothing.
--    All app users have the same database role (authenticated), so RLS still
--    decides what each of the five staff roles can do.

-- clinic: all staff read, the manager updates.
grant select, update on clinic to authenticated;

-- clinic_session: all staff read, the manager changes the schedule.
-- This is the only table with DELETE.
grant select, insert, update, delete on clinic_session to authenticated;

-- staff: the admin can write only these four columns.
-- Nobody can write staff_id or user_id.
grant select on staff to authenticated;
grant insert (full_name, role, email, is_active) on staff to authenticated;
grant update (full_name, role, email, is_active) on staff to authenticated;

-- patient and appointment: no DELETE, so the history is kept.
grant select, insert, update on patient     to authenticated;
grant select, insert, update on appointment to authenticated;

-- vital_signs and diagnosis: read and add only.
grant select, insert on vital_signs to authenticated;
grant select, insert on diagnosis   to authenticated;

-- Manager statistics. The view checks the role itself.
grant select on clinic_appointment_stats to authenticated;

commit;
