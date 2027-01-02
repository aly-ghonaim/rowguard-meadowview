-- ======================================================================
-- RowGuard | Migration 0011: new functions start closed
-- Owner: Badrawy (security)
--
-- Problem: 0006 closed the default access for new tables, but not for new
-- functions. PostgreSQL lets everyone (PUBLIC) run a new function, and
-- Supabase also gives EXECUTE to anon and authenticated. So anyone with the
-- public key can call a new function, if its author forgets to revoke it.
-- This is worse for SECURITY DEFINER functions, because they skip RLS.
--
-- Fix: the app roles get no access to a new function. If the app calls it,
-- the migration that creates it must say so:
--   grant execute on function public.my_function(uuid) to authenticated;
-- Trigger functions need no GRANT.
--
-- postgres owns the functions, so it can still run them. service_role keeps
-- the EXECUTE that Supabase gave it.
-- Run once, after 0006. It can run before 0007, 0008, 0009 and 0010.
-- Never edit after commit.
-- ======================================================================

begin;

-- 1. PUBLIC gets EXECUTE from PostgreSQL itself, in every schema. So this
--    command has no schema. With "in schema public" it would change nothing.
alter default privileges for role postgres
  revoke execute on functions from public;

-- 2. anon and authenticated get EXECUTE from Supabase, in schema public.
alter default privileges for role postgres in schema public
  revoke execute on functions from anon, authenticated;

-- 3. The commands above are only for new functions. For the functions that we
--    have now, remove PUBLIC and anon. authenticated keeps its own grants.
revoke execute on all functions in schema public from public, anon;

-- slot_minutes (0004) never had a grant of its own. available_slots runs as
-- the user and calls it, so staff need it.
grant execute on function public.slot_minutes() to authenticated;

commit;
