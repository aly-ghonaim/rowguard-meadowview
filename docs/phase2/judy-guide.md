# Judy's guide: testing the RowGuard app

**You don't need to know anything technical to do this.** Every step below is one small action, followed by what you should see. Do them in order. If what you see doesn't match, stop and send Aly a screenshot. That isn't a failure; it's useful information.

**Time needed:** about 1 hour to set up (only once), then about 1.5 hours for the tests.

---

## Part 1: What your job is

Our app is for a pretend hospital. Five kinds of staff use it: **receptionist, nurse, doctor, manager and admin.** Each one may only see and do certain things.

You will sign in as each of them, one at a time, and check:

- ✅ they **can** do their job (for example, the nurse can save a blood pressure);
- 🚫 they **can't** do what they shouldn't (for example, the receptionist never sees medical information).

For each check, you write down what happened and take a screenshot. That's called a **test log**. When the app correctly **refuses** something, that counts as a **pass**. The tutors specifically ask to see these refusals.

Everything in the app is **fake**: fake patients, fake staff, fake emails. You can't break anything that matters.

---

## Part 2: What you need before you start

Aly will send you these **privately** (never in the team group):

| Item | What it is |
|---|---|
| `RowGuard.apk` | The app. "APK" just means "an app file for Android phones" |
| The passwords | One password for each pretend staff member |
| `Phase2_TestLog_Judy.docx` | A Word file where you write your results. All the tests are already listed in it |

**Keep the passwords private:** don't post them anywhere, don't show them in a screenshot, and don't give the app file to anyone outside our team.

---

## Part 3: Get the app running

The app only works on **Android**, not on an iPhone. You have two ways to run it. **Pick one:**

- **Way A: you can borrow an Android phone** → go to Part 3A (10 minutes)
- **Way B: no Android phone** → go to Part 3B. Your laptop pretends to be an Android phone (about 45 minutes, mostly waiting for downloads)

### Part 3A: On a borrowed Android phone

1. On the Android phone, open WhatsApp (or email) and find the file `RowGuard.apk` that Aly sent.
2. Tap the file to download it, then tap it again to open it.
3. A message says something like **"For your security, your phone is not allowed to install unknown apps."**
    - Tap **Settings**.
    - Turn on **Allow from this source**.
    - Press the phone's **back** button.
4. Tap **Install**.
5. If a message says **"Play Protect doesn't recognise this app"**, tap **More details** → **Install anyway**. (It says this because our app is a student project, not from the Play Store.)
6. Tap **Open**.
7. ✅ You should see a screen with **Work email**, **Password** and a **Sign in** button. Go to Part 4.

### Part 3B: On your laptop (pretend Android phone)

You will install a free program called **Android Studio**. It includes a pretend Android phone that appears in a window on your laptop. It's large (2–4 GB), so **use good Wi-Fi and plug your laptop in.**

**Step 1: Download it**

1. Open your web browser and go to **developer.android.com/studio**.
2. Click the big green **Download Android Studio** button.
3. Tick **I have read and agree…** and click **Download**.
4. Wait for the download to finish.

**Step 2: Install it**

- **Windows:**
  1. Open your **Downloads** folder.
  2. Double-click the file that starts with `android-studio`.
  3. Click **Yes** if Windows asks for permission.
  4. Click **Next** on every screen, then **Install**, then **Finish**.
- **Mac:**
  1. Open **Downloads**.
  2. Double-click the `.dmg` file.
  3. Drag the Android Studio icon into the **Applications** folder.
  4. Open Android Studio from Applications.

**Step 3: The first-time setup** (it only happens once)

1. Android Studio opens a **Setup Wizard**. If it asks about importing settings, choose **Do not import**.
2. Click **Next**.
3. Choose **Standard**, then **Next**.
4. Pick any colour theme, then **Next**.
5. On the **License Agreement** screen, click each item on the left and choose **Accept**, until every item is accepted. Then click **Finish**.
6. ⏳ **Now it downloads a lot. This can take 10–30 minutes.** Leave it until the button says **Finish**, then click it.
7. ✅ You should see a **Welcome to Android Studio** window.

**Step 4: Create the pretend phone**

1. In the Welcome window, click **More Actions** (or the **⋮** three dots) → **Virtual Device Manager**.
2. If a phone is already in the list (e.g. "Medium Phone"), skip to Step 5.
3. Otherwise:
    1. Click **+** (or **Create Virtual Device**).
    2. Choose **Phone** on the left, pick **Pixel 8** (or any Pixel), and click **Next**.
    3. Next to the top item in the list, click the **download arrow ⬇**. Wait for it to finish, then click **Finish**.
    4. Click **Next**, then **Finish**.

**Step 5: Start the pretend phone**

1. Click the **▶ (play)** button next to the phone in the list.
2. ⏳ A phone appears in a window. The first start takes 1–3 minutes, so wait until you see its home screen with app icons.
3. **If you see an error about "virtualization", "HAXM" or "hypervisor"**, take a screenshot and send it to Aly. It's a laptop setting he can walk you through.

**Step 6: Put our app on the pretend phone**

1. Open the folder where you saved `RowGuard.apk` (probably **Downloads**).
2. **Drag the file with your mouse and drop it onto the pretend phone's screen.**
3. ⏳ Wait about 30 seconds. Nothing seems to happen; that's normal.
4. On the pretend phone, swipe **up** from the bottom to see all apps. Click **RowGuard**.
5. ✅ You should see **Work email**, **Password** and **Sign in**.

**Using the pretend phone:**

- Your mouse click is a finger tap.
- To scroll, click and drag up or down.
- The ◀ back button is at the bottom of the pretend phone, or in its side bar.

---

## Part 4: First check (5 minutes), then tell Aly

1. Click in **Work email** and type: `reception1@rowguard.test`
2. Click in **Password** and type the receptionist password Aly gave you.
3. Tap **Sign in**.
4. ✅ You should see **"Good afternoon," / "Good evening,"**, the name **Test Reception 01**, some number boxes, and a list called **Your screens**.
5. **Send Aly a message: "The app works."** If it didn't work, send a screenshot of what you see instead.

### How to sign out (you'll do this between tests)
1. On the Home screen, tap the **door-with-arrow icon** at the top right.
2. A box says **"Sign out?"**. Tap **Sign out**.
3. ✅ You're back at the sign-in screen.

---

## Part 5: Before the tests: three things that look strange but are correct

1. **All times are UK time.** Egypt is 2 hours ahead, so **4:00 PM in the app = 6:00 PM in Cairo**. That's correct: the pretend hospital is in the UK.
2. **Clinics are open 4 PM to 10 PM (UK time) only**, so you can only book times in those hours.
3. **Each clinic has a colour:** Cardiology red, Dermatology purple, Diabetes teal. The clinic name is always written too.

---

## Part 6: How to take and save screenshots

- **Android phone:** press the **Power** and **Volume down** buttons at the same time. The picture goes to **Photos/Gallery → Screenshots**.
- **Pretend phone on your laptop:** in the small toolbar next to the phone, click the **camera icon 📷**. If a window asks where to save, choose **Desktop**.

**Name each screenshot after its test**, e.g. `TC01.png`, `TC02.png`. To rename a file on your laptop: right-click it → **Rename**.

Make one folder on your Desktop called **Judy screenshots** and put them all in it.

---

## Part 7: The tests, one by one

### How to fill in your Word file
1. Open `Phase2_TestLog_Judy.docx`.
2. At the top, write the device you used, e.g. "Borrowed Samsung phone" or "Pretend phone on my laptop", and the date.
3. For each test, fill in three boxes in its row:
    - **What happened:** describe what **you saw**, in your own words, e.g. "It said Booked and showed the appointment."
    - **Pass / Fail:** write **Pass** if what happened matches "Expected". Write **Fail** if it doesn't.
    - **Screenshot:** the file name, e.g. TC01.png.

Remember: when a test **expects a refusal** and the app refuses, that's a **Pass**.

---

### TC01: The receptionist books an appointment
Sign in as **`reception1@rowguard.test`**.

1. Under **Your screens**, tap **Book appointment**.
2. In the box **Search by name or NHS number**, type `Test` and tap the 🔍 magnifying glass.
3. A list of patients appears. Tap any one, e.g. **Test Patient 05**.
4. Under **2 Clinic**, tap any clinic, e.g. **Cardiology Clinic**.
5. Under **3 Doctor**, tap a doctor. Under each name you can see the days and hours they work.
6. Under **4 Day**, tap a day.
7. Under **5 Time (UK time)**, tap a time, e.g. **5:30 PM**.
8. Tap the big button at the bottom (it says **Book** plus your day and time).
9. **Expected:** a message at the bottom says **"Booked: …"**, and you're back on Home.
10. 📷 Take the screenshot before the message disappears (it lasts a few seconds). If you miss it, screenshot step 8 instead. **Write down the clinic, doctor, day and time you chose: you need them for TC02.**

### TC02: A booked time can't be booked again
Still signed in as **reception1**.

1. Tap **Book appointment** again.
2. Pick any patient.
3. Pick the **same clinic, same doctor and same day** as in TC01.
4. Look at the times under **5 Time**.
5. **Expected:** the time you booked in TC01 is **not in the list anymore**. Taken times are hidden, so nobody can double-book a doctor.
6. 📷 Screenshot the list of times. Then tap the ◀ back arrow at the top left without booking.

### TC03: The receptionist never sees medical information
Still signed in as **reception1**.

1. Tap **Today's appointments**. You'll see patients grouped by clinic.
2. Tap any patient. A list of choices appears (Booked, Attended, Cancelled, No-show).
3. **Don't choose anything.** Tap outside the list to close it.
4. Look through everything you've seen in the app as the receptionist.
5. **Expected:** you never see **blood pressure, heart rate, temperature, weight or a diagnosis** anywhere. The receptionist only sees names, times, clinics and doctors.
6. 📷 Screenshot the choice list from step 2.
7. **Sign out.**

### TC04: The nurse saves readings
Sign in as **`nurse1@rowguard.test`**.

1. Tap **Today's patients: tap one for vital signs**.
2. Find a patient whose small grey line says **Test Doctor 01**. **Write down the patient's name, clinic and time: you need them for TC06.**
3. Tap that patient.
4. Tap the **Systolic** box and type `120`.
5. Tap the **Diastolic** box and type `80`.
6. Tap the **Heart rate** box and type `72`.
7. Leave Temperature and Weight empty.
8. Scroll down and tap **Save readings**.
9. **Expected:** a message says **"Vital signs saved."**, and under **Already recorded** you see **BP 120/80 · HR 72**.
10. 📷 Screenshot.

### TC05: The nurse can't save an impossible blood pressure
Still on the same patient as **nurse1**.

1. Type `80` in **Systolic** and `120` in **Diastolic**. (The bottom number is bigger than the top one, which is impossible.)
2. Tap **Save readings**.
3. **Expected:** it does **not** save. Red text says **"Diastolic (lower number) must be below systolic."**
4. 📷 Screenshot.
5. Go back and **sign out**.

### TC06: The doctor sees the nurse's readings and writes a diagnosis
Sign in as **`doctor1@rowguard.test`**.

1. Tap **My patients today: tap one to diagnose**.
2. Tap the **same patient you wrote down in TC04**.
3. **Expected (part 1):** under **Vital signs** you see **BP 120/80 · HR 72**, the readings the nurse saved.
4. In the **Diagnosis** box, type `Test diagnosis by Judy`.
5. Tap **Save diagnosis**.
6. **Expected (part 2):** a message says **"Diagnosis saved."**, and it appears under **Diagnosis so far**.
7. 📷 Screenshot.
8. Go back to **My patients today** and **write down 2 or 3 patient names and their times** from this list. You need them for TC07.
9. **Sign out.**

### TC07: One doctor can't see another doctor's patients
Sign in as **`doctor2@rowguard.test`**.

1. Tap **My patients today: tap one to diagnose**.
2. Compare this list with the names and times you wrote down in TC06.
3. **Expected:** doctor1's patients at those times are **not** in doctor2's list.
4. 📷 Screenshot.
5. **Sign out.**

### TC08: A member of staff who has left gets no access
1. Sign in as **`nurse2@rowguard.test`** with her password. (In our story, she has left the hospital.)
2. **Expected:** the message **"Your login has no access. Ask your admin."** and no data at all.
3. 📷 Screenshot.
4. **Sign out** (door icon, top right).

### TC09: A wrong password is refused
1. Type `reception1@rowguard.test` as the email.
2. Type a wrong password, e.g. `wrong123`.
3. Tap **Sign in**.
4. **Expected:** red text says **"Wrong email or password."** and you stay on the sign-in screen.
5. 📷 Screenshot.

### TC10: The manager sees numbers, never patient names
Sign in as **`manager1@rowguard.test`**.

1. Look at the Home screen. Scroll down.
2. **Expected:** number boxes (Today, Booked, Attended, No-show) and one card per clinic with counts. **No patient names anywhere.**
3. 📷 Screenshot.
4. **Sign out.**

### TC11: The admin sees staff numbers, never patient data
Sign in as **`admin1@rowguard.test`**.

1. Look at the Home screen.
2. **Expected:** boxes for Doctors, Nurses, Reception and Deactivated. **No patients, appointments or medical information.**
3. 📷 Screenshot.
4. **Sign out.**

🎉 That's all the tests.

---

## Part 8: The accessibility check (15 minutes)

"Accessibility" means: can people with poor eyesight, or people who use a screen reader, still use the app? Write what you find in the **Accessibility** table at the end of your Word file.

### Check 1: Very big text
1. On the phone (or pretend phone), open **Settings** (the ⚙️ gear icon).
2. Tap **Display** → **Display size and text** (on some phones: **Font size**).
3. Drag the **Font size** slider all the way to the **right** (biggest).
4. Open RowGuard and look at the sign-in screen, Home and Today's appointments.
5. Write down whether any words are **cut off, overlapping or hidden**. 📷 Screenshot anything that looks wrong.
6. Go back to Settings and put the slider back where it was.

### Check 2: The screen reader (TalkBack)
TalkBack reads the screen out loud for blind users. **It changes how tapping works, so read all of these steps before you start:**

- With TalkBack on, **tap once** to select something (it reads it out), and **double-tap** to press it.
- To scroll, use **two fingers** (on the pretend phone this is hard, so just don't scroll).

1. Open **Settings** → **Accessibility** → **TalkBack**.
2. Turn **Use TalkBack** on (tap, then double-tap), and allow it.
3. Open RowGuard. Tap once on the **Sign in** button, the **email box** and the **eye icon** next to the password.
4. Write down whether each one is **read out with a sensible name** (e.g. "Sign in, button").
5. **To turn TalkBack off:** go back to **Settings → Accessibility → TalkBack**, tap the switch once, then **double-tap** it. If you get stuck, restart the phone (or close and restart the pretend phone).

### Check 3: Colour
1. Look at Today's appointments.
2. Write down: wherever the app uses **colour** (the clinic colours, the coloured status labels), is the same information **also written in words**? It should be.

---

## Part 9: Send your work by **Wednesday 16 December, 22:00**

1. Save and close the Word file.
2. Move the Word file into your **Judy screenshots** folder.
3. Turn the folder into a single file:
    - **Windows:** right-click the folder → **Send to** → **Compressed (zipped) folder**.
    - **Mac:** right-click the folder → **Compress**.
4. Send that **.zip** file on WhatsApp to **Marwan**, and send a copy to **Aly**.
5. **Before you send:** check that **no screenshot shows a password**.

---

## Part 10: Proofread the report on **Thursday 17 December, by 16:00**

Marwan sends the full report by Thursday 12:00. Read it and write down the page number of every problem you find:

- Are the job names **receptionist, doctor, nurse, manager, admin** spelled the same everywhere?
- Does every picture have a caption underneath, e.g. "Figure 5: the nurse records vital signs"?
- Does the cover page say **who wrote each section**?
- Is any **password, key or real person's name** visible in any picture?
- Any typos or sentences that don't make sense?

Send your list to **Aly** by Thursday 16:00.

---

## Part 11: If something goes wrong

| What you see | What to do |
|---|---|
| The app says "No connection" | Check the Wi-Fi, then try again |
| "Wrong email or password" when you typed it right | Check there's no space at the end of the email; then ask Aly |
| The pretend phone is very slow or black | Close it and press ▶ again. Wait 2 minutes |
| An error about "virtualization" or "HAXM" | Screenshot it and send it to Aly |
| A test doesn't match "Expected" | **Don't fix anything.** Write exactly what you saw, mark **Fail**, take a screenshot and tell Aly. Finding a real problem is the most useful thing a tester can do |
| You're stuck for more than 30 minutes | Message Aly with a screenshot |

---

## Two important notes

- **About credit:** your name goes on the report's cover page once the teaching assistant confirms in writing that you're in our team. Aly is chasing this. Your work is useful either way.
- **About AI:** if you use an AI tool for anything (e.g. checking your English), tell Marwan what you used it for. Write the test results yourself: they must be what **you** saw.
