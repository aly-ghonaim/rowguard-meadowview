-- ======================================================================
-- RowGuard | Migration 0002: link Supabase logins to staff rows
--
-- Staff never sign themselves up. The admin pre-registers a work email on
-- the staff row, then creates the login in the Supabase dashboard
-- (Authentication -> Add user, "Auto confirm" ticked). The trigger below
-- links the two by email. An email that is not on a staff row gets no
-- staff row, so the security rules show that login nothing.
--
-- Also: helper functions that the RLS policies use to ask "who is calling
-- and what is their role?", and the first policy (staff read their own row).
-- Run once, after 0001. Never edit after commit; add 0003 instead.
-- ======================================================================

begin;

-- 1. Work email on the staff row (Internal: every signed-in staff member may
--    know a colleague's work email). Stored in lower case so matching is exact.
alter table staff add column email text;
alter table staff add constraint staff_email_key unique (email);
alter table staff add constraint staff_email_chk
  check (email is null or (email = lower(email) and email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'));

-- 2. Trigger: when a login's email is confirmed, fill staff.user_id.
--    Only CONFIRMED emails are linked. Otherwise someone could sign up with a
--    doctor's email before the doctor does and be linked as that doctor.
--    SECURITY DEFINER because the trigger runs as the auth system, which may
--    not have rights on public.staff. search_path is empty so a fake "staff"
--    table in another schema can't be swapped in.
create or replace function public.link_staff_login()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.email_confirmed_at is not null then
    update public.staff
       set user_id = new.id
     where email = lower(new.email)
       and user_id is null;
  end if;
  return new;
end;
$$;

-- Nobody may call it directly from the app; only the trigger uses it.
revoke all on function public.link_staff_login() from public, anon, authenticated;

create trigger link_staff_login
  after insert or update of email_confirmed_at on auth.users
  for each row execute function public.link_staff_login();

-- 3. Helpers for RLS: the caller's role and staff_id, or NULL if the caller
--    has no active staff row (unknown login or deactivated: SR7).
--    SECURITY DEFINER so a policy ON staff can call them without looping
--    back into the policies of staff itself.
create or replace function public.current_staff_role()
returns text
language sql stable security definer
set search_path = ''
as $$
  select role from public.staff where user_id = auth.uid() and is_active;
$$;

create or replace function public.current_staff_id()
returns uuid
language sql stable security definer
set search_path = ''
as $$
  select staff_id from public.staff where user_id = auth.uid() and is_active;
$$;

revoke all on function public.current_staff_role() from public, anon;
revoke all on function public.current_staff_id()   from public, anon;
grant execute on function public.current_staff_role() to authenticated;
grant execute on function public.current_staff_id()   to authenticated;

-- 4. First policy: a signed-in, active staff member can read their own row
--    (the app needs it after login to know the user's name and role).
--    "to authenticated" means the anon key alone still reads nothing.
create policy staff_read_own on staff
  for select to authenticated
  using (user_id = (select auth.uid()) and is_active);

commit;
