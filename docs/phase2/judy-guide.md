# Judy: your Phase 2 job, step by step

You don't need to code anything, and you don't need to install Flutter. This guide walks you through everything. If any step doesn't work, send Aly a screenshot of what you see. That's normal, not a failure.

## 1. Your job in one paragraph

You are the team's **tester**. Our app is for a hospital, and each worker (receptionist, nurse, doctor, manager, admin) may only see and do certain things. You sign in as each of them and check two things:
1. They **can** do their job (e.g. the nurse can save a patient's blood pressure).
2. They **can't** do what they shouldn't (e.g. the receptionist never sees a diagnosis).

You write down what happened, with a screenshot, like a lab report. The tutors call the second kind of check **"show me a refusal"**. It's the evidence they look for most, and right now nobody else on the team is producing it.

You also **proofread** the final report on Monday.

## 2. What you'll get from Aly (privately, never in the group chat)

| What | What it's for |
|---|---|
| `RowGuard.apk` | The app, ready to install. No setup needed |
| The test passwords | One login per hospital role (the emails are below) |
| `Phase2_TestLog_Judy.docx` | Your test log, with every test already listed. You fill in the results |

**Never** post the passwords anywhere, never put them in a screenshot, and never send the APK to anyone outside the team.

## 3. Install the app (pick ONE option)

### Option A: you have an Android phone (easiest)
1. Save `RowGuard.apk` from WhatsApp or email onto the phone.
2. Tap it. Android will warn you it's from an "unknown source". Tap **Settings** → allow it for this app (WhatsApp, Files, etc.) → go back → **Install**.
3. Open **RowGuard**. You should see the sign-in screen.

> Google Play Protect may say it doesn't recognise the app. That's because it's our student app, not from the Play Store. Choose **Install anyway**.

### Option B: you don't have an Android phone (iPhone, or no phone)
1. Install **Android Studio** from developer.android.com/studio (free, about 20 minutes).
2. Open it → **More Actions** → **Virtual Device Manager** → **Create device** → pick **Pixel 7** → Next → download the recommended system image → Finish.
3. Press the ▶ button next to the device. A phone appears on your screen; wait until it shows the home screen.
4. **Drag `RowGuard.apk` from your folder and drop it onto the phone window.** It installs by itself. Open RowGuard from the app list.

If your laptop is too slow for Option B, tell Aly. You can test on Aly's emulator in person instead.

## 4. The test logins

| Role | Email | Who they are |
|---|---|---|
| Receptionist | `reception1@rowguard.test` | Books appointments |
| Doctor | `doctor1@rowguard.test` | Works at Cardiology, Dermatology, Diabetes |
| Doctor | `doctor2@rowguard.test` | A different doctor |
| Nurse | `nurse1@rowguard.test` | Takes readings today |
| Nurse (left) | `nurse2@rowguard.test` | Deactivated, should get NO access |
| Manager | `manager1@rowguard.test` | Sees numbers per clinic |
| Admin | `admin1@rowguard.test` | Manages staff |

The emails are fake (`.test`) and so is every patient ("Test Patient 01"). The data is made up on purpose, so you can't break anything that matters.

To switch role: tap the **sign-out icon** (top right of Home) → **Sign out** → sign in with the next email.

## 5. Things that will look strange (they're correct)

- **All times are UK time.** Egypt is 2 hours ahead, so 4:00 PM in the app is 6:00 PM in Cairo.
- **Clinics run 4 PM to 10 PM UK time.** You can only book times inside those hours. That's a rule we built.
- **Each clinic has its own colour** in the lists (Cardiology red, Dermatology purple, Diabetes teal).
- Your bookings and readings really are saved, so the next person sees them. That's fine.

## 6. How to do one test (worked example: TC04)

**TC04: the nurse can save readings.**
1. Sign in as `nurse1@rowguard.test`.
2. On Home, tap **"Today's patients: tap one for vital signs"**.
3. Tap any patient.
4. Type **120** in Systolic, **80** in Diastolic and **72** in Heart rate. Leave the rest blank.
5. Tap **Save readings**.
6. **Expected:** a message "Vital signs saved." appears, and the readings show under "Already recorded".
7. **Take a screenshot** and save it as `TC04.png`.
8. In your test log, fill the TC04 row:
   - **What happened:** "Saved. 120/80, HR 72 shows under Already recorded."
   - **Pass/Fail:** Pass
   - **Screenshot:** TC04.png

**A refusal is also a Pass.** In TC05 you type 80 over 120 on purpose (impossible blood pressure). If the app **refuses** it with a message, write **Pass**, because refusing was the expected result.

If something happens that you didn't expect, write exactly what you saw, mark **Fail**, and tell Aly. Finding a real problem is the best result a tester can have.

### How to take a screenshot
- **Android phone:** press **Power + Volume down** together.
- **Emulator:** click the **camera icon** in the thin toolbar beside the phone. It saves to your Desktop.

## 7. All the tests (also in your test log file)

| ID | Sign in as | Do this | Expected |
|---|---|---|---|
| TC01 | reception1 | Book appointment: pick a patient (search "Test"), a clinic, a doctor, a day, a time → Book | "Booked" message; it appears in Today's list if you booked today |
| TC02 | reception1 | Open Book again, same clinic, doctor and day | The time you just booked is **no longer offered** |
| TC03 | reception1 | Look through every screen for blood pressure or a diagnosis | Nowhere. Reception has no clinical screens |
| TC04 | nurse1 | Tap a patient, save 120/80, heart rate 72 | Saved; shows under "Already recorded" |
| TC05 | nurse1 | Type Systolic 80, Diastolic 120 → Save | **Refused** with a message |
| TC06 | doctor1 | Tap the same patient as TC04 (if it's doctor1's) | Sees the nurse's readings; can save a diagnosis |
| TC07 | doctor2 | Look at the Today list, compare with doctor1's | Does **not** see doctor1's patients |
| TC08 | nurse2 | Sign in | "Your login has no access. Ask your admin." |
| TC09 | any email | Sign in with a wrong password | "Wrong email or password." |
| TC10 | manager1 | Look at Home | Numbers per clinic, **no patient names** anywhere |
| TC11 | admin1 | Look at Home | Staff numbers, **no patient data** anywhere |

## 8. Quick accessibility check (about 15 minutes)

Do these on the phone or emulator and write what you find under "Accessibility" in your log:
1. **Big text:** Settings → Display → Font size → largest. Open the app. Is any text cut off or overlapping? Screenshot any problem. Set it back after.
2. **Screen reader:** Settings → Accessibility → **TalkBack** → On. Tap a button once: does it read out what the button does? (With TalkBack on, **tap once to select, double-tap to press**.) Turn TalkBack off the same way when done.
3. **Colour:** wherever something is shown by colour (clinic colours, status chips), is it also written as text?

## 9. How you'll work with the team

| When | What | Send to |
|---|---|---|
| Thu 10 Dec | Install the app, sign in once as reception1, and tell Aly "it works" (or send a screenshot of the problem) | Aly |
| Fri 11 – Sat 12 Dec | Run TC01–TC11 and the accessibility check; fill in the test log | |
| **Sat 12 Dec, 22:00** | Test log (.docx) + all screenshots in one zip | **Marwan**, copy Aly |
| **Mon 14 Dec, 18:00** | Proofread the full report (checklist below) and send your list of problems | **Aly** |

**Proofreading checklist:**
- the role names (receptionist, doctor, nurse, manager, admin) are spelled the same everywhere;
- every screenshot has a caption, e.g. "Figure 5: nurse records vital signs";
- the cover page names who wrote each section;
- no password, key or real person's name is visible in any screenshot.

**About credit:** your name goes on the cover page once the TA confirms in writing that you're registered with our team. Aly is chasing this. Your work counts either way.

**About AI:** if you use AI for anything (e.g. checking your wording), tell Marwan what for, so it goes in the AI-use appendix. Write the test results yourself: they must be what **you** saw.

**Stuck for more than 30 minutes? Message Aly with a screenshot.**
