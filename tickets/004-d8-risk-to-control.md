# 004 D8: risk-to-control table and permission matrix

- **Status:** written, in `Phase3_Security_Badrawy.docx`, sections 3 and 4. The file is not in this repo yet: Badrawy fills in his AI-use note first, then it goes to Marwan.
- **Goal:** each risk in the Phase 1 register has a control, a place and a proof. Each cell of the matrix has a GRANT and an RLS policy.
- **Check:** each proof is a line in `rls.test.mjs`, `phase3.test.mjs` or `idle_sign_out_test.dart`.
- **Notes:** rows 7, 13 and 14 are not finished. Update them after the audit log (D2) and the restore test (D7). The same table is used for CN5009 W2 and W5.
