-- ======================================================================
-- RowGuard | DEV ONLY: empty every table (keeps the tables, rules and the
-- logins under Authentication). Then run seed.sql to refill with fake data;
-- seed.sql re-links the existing logins to their staff rows by email.
-- Never run this on a project with data you want to keep.
-- ======================================================================
truncate diagnosis, vital_signs, appointment, clinic_session, patient, clinic, staff;
