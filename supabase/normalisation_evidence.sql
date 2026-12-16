-- Normalisation evidence for the Phase 2 report.
-- Run each query on its own in the Supabase SQL Editor (highlight it, then Run)
-- and screenshot the result.

-- E1. Every candidate key the database enforces (primary keys and UNIQUE).
-- BCNF says every determinant must be a candidate key, so this list is the
-- set of columns allowed to determine other columns in each table.
-- (one_patient_per_doctor_slot is a unique index, not a constraint, so it is
-- listed by E2.)
select c.conrelid::regclass as table_name,
       case c.contype when 'p' then 'PRIMARY KEY' else 'UNIQUE' end as key_type,
       string_agg(a.attname, ', ' order by k.ord) as key_columns
from pg_constraint c
cross join unnest(c.conkey) with ordinality as k(attnum, ord)
join pg_attribute a on a.attrelid = c.conrelid and a.attnum = k.attnum
where c.contype in ('p', 'u')
  and c.connamespace = 'public'::regnamespace
group by c.conrelid, c.conname, c.contype
order by c.conrelid::regclass::text, 2, 3;

-- E2. The partial unique index: one live booking per doctor per time.
select indexname, indexdef
from pg_indexes
where schemaname = 'public' and indexname = 'one_patient_per_doctor_slot';

-- E3. The 1NF fix: clinic no longer has the free-text opening_hours column...
select column_name
from information_schema.columns
where table_schema = 'public' and table_name = 'clinic'
order by ordinal_position;

-- E4. ...and the question free text could not answer is now one query:
-- "Which doctors work on Monday at 17:00, and in which clinic?"
select c.name as clinic, s.full_name as doctor, cs.starts, cs.ends
from clinic_session cs
join clinic c on c.clinic_id = cs.clinic_id
join staff  s on s.staff_id  = cs.doctor_id
where cs.weekday = 1
  and time '17:00' >= cs.starts and time '17:00' < cs.ends
order by c.name;
