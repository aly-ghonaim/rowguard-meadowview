# Phase 2 setup: database + app on your laptop

## A. Database (Aly, once, in the Supabase dashboard)

Our Supabase project already has the 6 tables from Phase 1 (`supabase/migrations/0001_init.sql`). Do these in order:

1. **SQL Editor → New query →** paste all of `supabase/migrations/0002_staff_login_link.sql` → **Run**. Expect "Success. No rows returned".
2. **New query →** paste all of `supabase/seed.sql` → **Run**. This adds fake clinics, staff, 20 patients and 20 appointments.
3. **Authentication → Sign In / Providers → turn OFF "Allow new users to sign up".** Only the admin creates logins. (If sign-up stayed open, anyone with the app could make an account.)
4. **Authentication → Users → Add user → Create new user**, once per test login:
   - Emails: `reception1@rowguard.test`, `doctor1@rowguard.test`, `doctor2@rowguard.test`, `nurse1@rowguard.test`, `manager1@rowguard.test`, `admin1@rowguard.test`, `nurse2@rowguard.test` (deactivated, for the SR7 test)
   - Choose a password (keep it out of GitHub and the report), tick **Auto confirm user**.
   - The trigger from step 1 links each login to its staff row automatically.
5. Check the links: SQL Editor →
   ```sql
   select email, role, is_active, user_id is not null as linked from staff order by role;
   ```
   Every email you created should show `linked = true`.

## B. App (everyone who runs it)

1. Pull the repo. In `app/`, copy `.env.example` to `.env`.
2. Fill in `.env` from Supabase → **Project Settings → API**:
   - `SUPABASE_URL` = the Project URL
   - `SUPABASE_ANON_KEY` = the **anon / publishable** key. **Never the service_role / secret key** (the app refuses to start with it anyway).
   - `.env` is gitignored: never commit it, never screenshot it.
3. Start the Android emulator, then in `app/`:
   ```
   flutter pub get
   flutter run --dart-define-from-file=.env
   ```
4. Sign in as `doctor1@rowguard.test`: you should see "Hello, Test Doctor 01" and "Role: doctor".

## C. Checks before any commit

In `app/`: `flutter analyze` (no issues) and `flutter test` (all pass).
In `supabase/tests/`: `npm install` once, then `npm test` (ALL OK). This runs every migration and the seed on a fake Supabase and checks the security rules.
