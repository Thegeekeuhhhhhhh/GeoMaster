// Minimal Neon client for the seeding scripts.
// Keeps the same shape as the old Supabase calls:
//   await db.from('table').insert(rows)            -> { data, error }
//   await db.from('table').update(patch).eq(col, v) -> { data, error }
// Needs DATABASE_URL (a Neon Postgres connection string) in scripts/.env.
import { neon } from '@neondatabase/serverless';

let sql;
const getSql = () => (sql ??= neon(process.env.DATABASE_URL));
const ident = (name) => '"' + String(name).replaceAll('"', '""') + '"';

async function run(text, params) {
    try {
        return { data: await getSql().query(text, params), error: null };
    } catch (error) {
        return { data: null, error };
    }
}

function from(table) {
    const t = `public.${ident(table)}`;
    return {
        insert(rows) {
            const list = Array.isArray(rows) ? rows : [rows];
            const cols = [...new Set(list.flatMap(Object.keys))].map(ident).join(', ');
            return run(
                `INSERT INTO ${t} (${cols}) SELECT ${cols} FROM jsonb_populate_recordset(null::${t}, $1::jsonb)`,
                [JSON.stringify(list)],
            );
        },
        update(patch) {
            return {
                eq(column, value) {
                    const cols = Object.keys(patch).map(ident);
                    return run(
                        `UPDATE ${t} AS t SET (${cols.join(', ')}) = ` +
                        `(SELECT ${cols.map((c) => 'r.' + c).join(', ')} FROM jsonb_populate_record(t, $1::jsonb) r) ` +
                        `WHERE t.${ident(column)} = $2`,
                        [JSON.stringify(patch), value],
                    );
                },
            };
        },
    };
}

export const db = { from };
