# 002 D1: GRANT and REVOKE (0006)

- **Status:** SQL written and tested with `npm test`. Not run on live yet (Aly).
- **Goal:** `anon` has no access to any table, `authenticated` has only the permission matrix, TRUNCATE is refused, and new tables start with no access.
- **Check:** `npm test` on PGlite 0.3.16: ALL OK in the 3 test files. Without 0006, 14 checks in `phase3.test.mjs` fail.
- **Changed in `rls.test.mjs`:** 4 checks. anon reading the tables, anon reading `clinic_session`, and deleting a booking now expect "permission denied" instead of 0 rows. "Nurse cannot write a diagnosis" also accepts "permission denied".
- **On live:** run this before and after 0006 and keep both screenshots for the report.

  ```sql
  select table_name, grantee, string_agg(privilege_type, ', ' order by privilege_type) as privileges
  from information_schema.role_table_grants
  where table_schema = 'public' and grantee in ('anon', 'authenticated')
  group by 1, 2 order by 1, 2;
  ```

  After 0006 there must be no `anon` rows. `staff` shows only SELECT, because its INSERT and UPDATE are column grants.
- **Notes:** Supabase changed the default privileges for new tables in 2026, so the "before" list on live can be different from our test. After 0006, every new table or view needs its own GRANT. For the audit log: `grant select on audit_log to authenticated;` and an RLS policy for the admin.
