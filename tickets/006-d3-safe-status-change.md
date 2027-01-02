# 006 D3: version column and safe status change (0008)

- **Status:** done: SQL and app written and tested. Not run on live yet (Aly).
- **Goal:** if two receptionists change the same booking, the second save is refused with a clear message instead of silently overwriting the first.
- **How:** `appointment.version` goes up by 1 on every change (trigger). The app calls `set_appointment_status(id, status, version)` with `rpc()`. The function checks the version and saves in one `UPDATE`.
- **Check:**
  - `npm test`: ALL OK in the 4 files, 138 checks (17 new ones in `rls.test.mjs`).
  - App: `flutter analyze` clean, 41 tests pass (1 new).
  - Two real sessions on a local PostgreSQL 17, fake data:

    | Test | Result |
    |---|---|
    | Plain `UPDATE` from both sessions | Both say 1 row; the first save is lost with no error |
    | `set_appointment_status`, B saves while A has not committed | B waits for A, then gets `PT409`; A's status is kept |
    | 200 races, both saves sent together | Exactly one winner in 200 of 200 |
    | Deadlock: A locks booking 1 then 2, B locks 2 then 1 | PostgreSQL stops one of them after about 1 second: `40P01 deadlock detected`; the other finishes |

- **On live:** run after 0006, and **before** installing the new app, because the new app reads `version`. The old app still works after it.
- **Limits:** a receptionist who skips the app can still send a plain `UPDATE` without a version. They gain no new access, and the version still goes up, so the next person is warned. The function cannot deadlock on its own, because it changes only one row.
- **Not checked:** the live database, and the message on a phone with two logins.
