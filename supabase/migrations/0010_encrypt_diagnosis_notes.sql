-- ======================================================================
-- RowGuard | Migration 0010: encrypt diagnosis notes, masked patient view
-- Owner: Badrawy (security)
--
-- Problem: RLS stops other users from reading the notes in the app, but a
-- stolen backup has no RLS. Anyone who opens it can read the notes.
--
-- Fix: the notes are encrypted in the table with pgcrypto (AES-256).
--   Saving:  the app sends notes the same way as before. A trigger encrypts
--            them into notes_enc and leaves notes empty.
--   Reading: the doctor calls get_diagnoses(appointment_id).
--   Key:     in Supabase Vault, not in this file, because the repo is public.
--
-- BEFORE running this file (Aly, once, in the Supabase dashboard):
--   create a Vault secret named diagnosis_notes_key with a long random value,
--   for example from: openssl rand -base64 32
--   Keep a copy offline, in a different place from the backups. If the key is
--   lost, the notes cannot be read again.
--
-- Limits: only the notes are encrypted, and the project owner can still read
-- the key in Vault.
-- Run once, after 0009. Never edit after commit.
-- ======================================================================

begin;

create extension if not exists pgcrypto with schema extensions;

-- 1. Read the key from Vault. The app roles cannot use this schema or call
--    this function.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create or replace function private.notes_key()
returns text
language plpgsql stable
security definer
set search_path = ''
as $$
declare
  k text;
begin
  select decrypted_secret into k
  from vault.decrypted_secrets
  where name = 'diagnosis_notes_key';

  -- No key: stop here, so a note is never saved without encryption.
  if k is null or length(k) < 16 then
    raise exception 'Encryption key is not set up.'
      using errcode = 'object_not_in_prerequisite_state',
            hint = 'Create the Vault secret diagnosis_notes_key.';
  end if;
  return k;
end;
$$;
revoke all on function private.notes_key() from public, anon, authenticated;

-- 2. New column for the encrypted notes.
alter table diagnosis add column notes_enc bytea;

-- 3. Encrypt the notes when a diagnosis is saved.
create or replace function public.encrypt_diagnosis_notes()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.notes is not null then
    -- Same rule as diagnosis_notes_chk in 0001.
    if length(btrim(new.notes)) = 0 then
      raise exception 'Notes cannot be only spaces.'
        using errcode = 'check_violation';
    end if;
    new.notes_enc := extensions.pgp_sym_encrypt(
      new.notes, private.notes_key(), 'cipher-algo=aes256');
    new.notes := null;
  end if;
  return new;
end;
$$;
revoke all on function public.encrypt_diagnosis_notes() from public, anon, authenticated;

create trigger encrypt_diagnosis_notes
  before insert or update of notes on diagnosis
  for each row execute function public.encrypt_diagnosis_notes();

-- 4. Encrypt the notes that are already saved. This runs the trigger above.
update diagnosis set notes = notes where notes is not null;

-- The plain column must stay empty from now on.
alter table diagnosis add constraint diagnosis_notes_plain_empty_chk
  check (notes is null);

-- 5. Read the notes. The function needs the key, so it runs as its owner and
--    RLS does not apply inside it. It checks the doctor itself, with the same
--    rule as diagnosis_read_own_doctor in 0003. Other users get no rows.
create or replace function public.get_diagnoses(p_appointment_id uuid)
returns table (recorded_at timestamptz, description text, notes text)
language plpgsql stable
security definer
set search_path = ''
as $$
begin
  if public.current_staff_role() is distinct from 'doctor'
     or not exists (select 1 from public.appointment a
                    where a.appointment_id = p_appointment_id
                      and a.doctor_id = public.current_staff_id()) then
    return;
  end if;

  return query
    select d.recorded_at, d.description,
           case when d.notes_enc is null then null
                else extensions.pgp_sym_decrypt(d.notes_enc, private.notes_key())
           end
    from public.diagnosis d
    where d.appointment_id = p_appointment_id
    order by d.recorded_at;
end;
$$;
revoke all on function public.get_diagnoses(uuid) from public, anon;
grant execute on function public.get_diagnoses(uuid) to authenticated;

-- 6. The app cannot read or write notes_enc. 0006 gave access to the whole
--    table, so change it to named columns.
revoke select, insert on diagnosis from authenticated;
grant select (diagnosis_id, appointment_id, recorded_by, recorded_at, description, notes)
  on diagnosis to authenticated;
grant insert (appointment_id, description, notes) on diagnosis to authenticated;

-- 7. Masked patient view: last 3 digits of the NHS number and phone, and only
--    the year of birth. security_invoker means the RLS rules on patient still
--    apply to the user who reads the view.
create view patient_masked
with (security_invoker = true) as
select patient_id,
       full_name,
       '*******' || right(nhs_number, 3)     as nhs_number_masked,
       extract(year from date_of_birth)::int as birth_year,
       case when phone is null then null
            else '*** *** ' || right(regexp_replace(phone, '\D', '', 'g'), 3)
       end                                   as phone_masked
from patient;

revoke all on patient_masked from public, anon;
grant select on patient_masked to authenticated;

commit;
