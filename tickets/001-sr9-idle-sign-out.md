# 001 SR9: sign out after 5 minutes without use

- **Status:** done
- **Goal:** A signed-in user who does not touch the app for 5 minutes is signed out (SR9). This also covers a phone that was locked and is picked up later (lost-phone threat in the §1 register).
- **Check:** new widget tests: no sign-out at 4:59, sign-out at 5:00; a touch restarts the 5 minutes; a locked phone (app paused) for 6 minutes signs out on return; a 2-minute break does not. `flutter analyze` clean, all app tests pass.
- **Notes:** Check passed 22 Dec (4 new tests, 40/40, analyze clean). Not checked: the real sign-out on the emulator (main.dart wiring calls Supabase; no unit test reaches it). Hardware-keyboard typing does not reset the timer (touches only).
