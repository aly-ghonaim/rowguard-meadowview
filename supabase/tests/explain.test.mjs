// Proves the Phase 2 indexes are used: runs 0001-0004 + seed + bulk data,
// runs every query in explain_indexes.sql (expects Seq Scan), then 0005
// (expects each query to use its index). Same steps Aly runs in Supabase.
import { PGlite } from '@electric-sql/pglite';
import { pg_trgm } from '@electric-sql/pglite/contrib/pg_trgm';
import { readFileSync, readdirSync } from 'node:fs';

const R = (f) => readFileSync(new URL('../' + f, import.meta.url), 'utf8');
const db = new PGlite({ extensions: { pg_trgm } });
let fail = 0;
const ok = (cond, msg) => { console.log((cond ? 'ok   ' : 'FAIL ') + msg); if (!cond) fail++; };

await db.exec(`
create schema auth; create schema extensions;
create table auth.users (id uuid primary key default gen_random_uuid(), email text, email_confirmed_at timestamptz);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
create role anon; create role authenticated;`);
const migrations = readdirSync(new URL('../migrations/', import.meta.url)).filter((f) => f.endsWith('.sql')).sort();
for (const f of migrations.filter((f) => f < '0005')) await db.exec(R('migrations/' + f));
await db.exec(R('seed.sql'));
await db.exec(R('bulk_test_data.sql'));
const n = async (t) => (await db.query(`select count(*)::int n from ${t}`)).rows[0].n;
ok(await n('appointment') > 7000, `bulk appointments: ${await n('appointment')}`);
ok(await n('vital_signs') > 5000, `bulk vital signs: ${await n('vital_signs')}`);
let again = false;
try { await db.exec(R('bulk_test_data.sql')); } catch { again = true; await db.exec('rollback'); }
ok(again, 'bulk script refuses to run twice');

// The queries from explain_indexes.sql, each paired with the index it needs.
const queries = R('explain_indexes.sql').split(';').map((q) => q.slice(q.indexOf('explain analyze')))
  .filter((q) => q.startsWith('explain analyze'));
const wanted = ['appointment_starts_at_idx', 'patient_full_name_trgm_idx', 'appointment_patient_id_idx', 'vital_signs_appointment_id_idx'];
ok(queries.length === wanted.length, `${queries.length} queries in explain_indexes.sql`);
const plan = async (q) => (await db.query(q.replace('explain analyze', 'explain (costs off)'))).rows.map((r) => r['QUERY PLAN']).join('\n');

const before = await Promise.all(queries.map(plan));
await db.exec(R('migrations/0005_indexes.sql'));
await db.exec('analyze');
for (const [i, q] of queries.entries()) {
  const after = await plan(q);
  const table = q.match(/from (\w+)\s*\nwhere/)[1];
  ok(before[i].includes(`Seq Scan on ${table}`), `Q${i + 1} before: Seq Scan on ${table}`);
  ok(after.includes(wanted[i]) && !after.includes(`Seq Scan on ${table}`), `Q${i + 1} after: uses ${wanted[i]}`);
  if (!after.includes(wanted[i])) console.log(after);
}

// Every query in queries.sql runs and returns rows (Marwan's screenshots).
const dml = R('queries.sql').split(/\n(?=-- Q\d)/).filter((q) => q.startsWith('-- Q'));
ok(dml.length === 8, `${dml.length} queries in queries.sql`);
for (const q of dml) {
  const name = q.slice(3, q.indexOf('.'));
  try {
    const r = await db.query(q.slice(0, q.indexOf(';') + 1));
    if (name === 'Q5') ok(r.rows.length === 0, 'Q5 as owner returns 0 rows (the view only answers the manager; rls.test checks the manager)');
    else ok(r.rows.length > 0, `${name} runs and returns ${r.rows.length} rows`);
  } catch (e) { ok(false, `${name}: ${e.message}`); }
}
console.log(fail ? `\n${fail} FAILED` : '\nALL OK');
process.exit(fail ? 1 : 0);
