# 005 New functions start closed (0011)

- **Status:** SQL written and tested with `npm test`. Not run on live yet (Aly).
- **Goal:** `anon` and staff cannot run a new function until its migration gives them EXECUTE.
- **Why:** 0006 did this only for tables. PostgreSQL lets everyone run a new function, and Supabase also gives EXECUTE to `anon` and `authenticated`. A `SECURITY DEFINER` function also skips RLS. In the test, `anon` counted all 20 patients with a function like this.
- **Why the first command has no schema:** PUBLIC gets EXECUTE from PostgreSQL itself. The same command with `in schema public` changes nothing, and the test shows it.
- **Check:** `npm test` on PGlite 0.3.16: ALL OK in the 4 test files (121 checks). Without 0011, 7 of the 13 checks in `functions.test.mjs` fail.
- **Changed in `phase3.test.mjs`:** 1 check. `anon` could still run `slot_minutes()`, which only returns 30. Now it cannot run any function.
- **On live:** run it after 0006. It is best before 0007, 0008 and 0009. After it, this must return no rows:

  ```sql
  select p.proname
  from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and has_function_privilege('anon', p.oid, 'EXECUTE');
  ```

- **For 0007, 0008 and 0009:** a function that the app calls with `rpc()` needs this line in its own migration: `grant execute on function public.my_function(uuid) to authenticated;`. Trigger functions, for example for the audit log, need no GRANT.
