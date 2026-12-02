> **Out of date (written Fri 27 Nov, before the deadline moved).** Use `team-schedule.pdf` instead.

# RowGuard Phase 1: final steps (Fri 27 Nov)

Phase 1 is due **tonight at 23:59**. We upload at **20:00**, so we have time to fix anything that goes wrong. Almost everything is written; what's left is small fixes and putting it all together. Please do your part by the time shown and reply "done" in the group.

Every file named below is in our private GitHub repo, `rowguard-meadowview`, in each person's folder.

## Timeline

| Time | What |
|---|---|
| **18:45** | Everyone sends their last items (AI notes, student IDs) to Marwan |
| **19:15** | Marwan sends the finished PDF to Aly |
| **19:40** | Last fixes from the final check |
| **20:00** | Aly uploads |

---

## Badrawy (§1 and §2 text): ✅ done

Your final file, `RowGuard_Phase1_Badrawy_final.docx`, has every fix in: SR1 with admin, SR11, FR2 for nurses, and the draft notes removed. Thank you. Only one thing is left:

1. Send your AI-use note to **Marwan** by 18:45, if you haven't already. In the note, say what you used AI for, or write "No AI used".

Optional, if you have 2 minutes: add a nurse check to FR2's test: "Log in as a nurse. Do you see every appointment today?"

## Eissa (§2 diagrams and wireframes): ✅ done

Your final files, `e1.zip` and `Eissa_Section2_Tables_and_Notes1.docx`, have everything: screen 3 now shows nurses all of today's appointments (FR2), and your AI-use note is complete. Thank you. Nothing is left for you tonight.

## Marwan (§4 and the report), PDF to Aly by 19:15

Your SQL ran with zero errors. It was built from an old picture of the ER model, so Aly has updated `RowGuard_Phase1.sql` to match the final model. **Use that file now.** Three things changed:
- the table `observation` is now `vital_signs`;
- `staff` has a new column, `is_active`;
- the double-booking rule is now an index that skips cancelled bookings, so a cancelled slot can be booked again.

Your original file is kept as `RowGuard_Phase1.original.sql` so you can compare the two.

Update the report to match:

1. Change `observation` to `vital_signs` in **Table 3.1, Table 4.1, Table 4.2 and Query 2** (both the algebra and the SQL). That includes the column `observation_id` → `vital_signs_id` and every constraint name.
2. **Table 3.1:** add the row `staff | is_active | boolean | | Internal`.
3. **Table 4.1:** for appointment, change the UNIQUE cell to "(doctor_id, starts_at) except cancelled bookings".
4. Under "What the schema cannot enforce yet", **delete the "Cancelled slots" paragraph**, because the database enforces it now.
5. **Re-paste the SQL listing** from the updated file.
6. **Figure 3.1:** replace it with the new ER picture Aly sends you.
7. **Paste in:** Badrawy's §1 and §2 from `RowGuard_Phase1_Badrawy_final.docx` (**not** the v3 file); Eissa's use-case diagram, class diagram, wireframes and tables from `e1.zip` and `Eissa_Section2_Tables_and_Notes1.docx` (**not** the old `e.zip`, which has an outdated screen 3); and Aly's exposure note. Then delete every "PASTE HERE" box.
8. **Cover page:**
   - fill in everyone's full name and student ID;
   - change the §4 row to "Marwan; corrections by Aly";
   - in "Files", rename the SQL file to `CN5000_Phase1_RowGuard.sql`, and rename the actual file to match.
9. **AI appendix:** fill in everyone's row from the notes they send you.
10. Export the PDF as `CN5000_Phase1_RowGuard.pdf` and send it to Aly with the `.sql` file.

## Everyone, by 18:45

- Send Marwan your **full name and student ID** for the cover page.
- Send Marwan your **AI-use note**: what you used AI for and what you changed, or "No AI used".
- Make sure you can **explain every part of your own section**. In the January defence you'll be asked about it, and marks depend on it.

## Aly, now

- Sends Marwan the new ER picture and the exposure note.
- Runs a final check of the PDF against the marking checklist, then uploads.

## Judy

Welcome! Nothing is required from you tonight. Please read `judy-onboarding.pdf`. If Aly sends you the PDF, a fresh read for spelling and name mismatches would help a lot.

---

**Our rule for everything:** the ER model is the one source of table and column names. If you see a name in your section that differs from it, tell Aly before changing anything.
