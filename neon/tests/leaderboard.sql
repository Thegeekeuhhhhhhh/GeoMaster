-- Joining, reading and leaving the leaderboard, as players do through the Data API.
-- Run by CI after scores.sql, whose two players are still there.
RESET ROLE;

-- Runs a statement that must fail with the given error code.
CREATE FUNCTION public.must_fail(statement text, code text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE statement;
    RAISE assert_failure USING MESSAGE = 'accepted: ' || statement;
EXCEPTION WHEN OTHERS THEN -- Does not catch assert_failure.
    IF SQLSTATE <> code THEN RAISE; END IF;
END $$;

SET ROLE authenticated;
SET test.player = '00000000-0000-0000-0000-00000000000a';

-- Only the trigger writes the best scores, and a saved game can't be changed.
SELECT public.must_fail($$INSERT INTO public.best_scores (user_id, quiz_type, best_score, total)
    VALUES (auth.uid(), 'states', 50, 50)$$, '42501');
SELECT public.must_fail('UPDATE public.best_scores SET best_score = 20', '42501');
SELECT public.must_fail('DELETE FROM public.best_scores', '42501');
SELECT public.must_fail('UPDATE public.score_history SET score = 20', '42501');
SELECT public.must_fail('DELETE FROM public.score_history', '42501');

-- Nobody is on the leaderboard by default.
DO $$ BEGIN
    ASSERT EXISTS (SELECT FROM public.best_scores WHERE quiz_type = 'flags');
    ASSERT NOT EXISTS (SELECT FROM public.leaderboard('flags')), 'a player appears without joining';
END $$;

SELECT public.must_fail(format('INSERT INTO public.public_names (name) VALUES (%L)', name), '23514')
FROM unnest(ARRAY['', ' a', 'a ', 'a  b', repeat('a', 31), 'a@b.c', U&'a\FF20b', U&'a\FE6Bb',
    E'a\tb', E'a\nb', U&'a\00A0b', U&'a\200Bb', U&'a\200Fb', U&'a\202Eb', U&'a\2066b',
    U&'\3164', U&'a\FEFF', U&'a\+0E0041']) AS name;

INSERT INTO public.public_names (name) VALUES (repeat('é', 30));
UPDATE public.public_names SET name = 'Léa 田中 O''Neil';
DO $$ BEGIN
    ASSERT (SELECT array_agg(name) = ARRAY['Léa 田中 O''Neil'] AND bool_and(is_me)
        FROM public.leaderboard('flags')), 'joining shows the player';
END $$;

-- Another player can't see, change, take or copy that name.
SET test.player = '00000000-0000-0000-0000-00000000000b';
SELECT public.must_fail($$INSERT INTO public.public_names (name) VALUES ('LÉA 田中 o''neil')$$, '23505');
SELECT public.must_fail($$INSERT INTO public.public_names (user_id, name)
    VALUES ('00000000-0000-0000-0000-00000000000a', 'b')$$, '42501');
SELECT public.must_fail('UPDATE public.public_names SET user_id = auth.uid()', '42501');
DO $$ BEGIN
    ASSERT NOT EXISTS (SELECT FROM public.public_names), 'a player sees the row of another';
    UPDATE public.public_names SET name = 'b';
    ASSERT NOT FOUND, 'a player renamed another';
    DELETE FROM public.public_names;
    ASSERT NOT FOUND, 'a player removed another';
    ASSERT (SELECT array_agg(name) = ARRAY['Léa 田中 O''Neil'] AND NOT bool_or(is_me)
        FROM public.leaderboard('flags')), 'others see the player';
END $$;

-- Leaving works at once, and keeps the scores.
SET test.player = '00000000-0000-0000-0000-00000000000a';
DELETE FROM public.public_names;
DO $$ BEGIN
    ASSERT NOT EXISTS (SELECT FROM public.leaderboard('flags')), 'the player left but still appears';
    ASSERT EXISTS (SELECT FROM public.best_scores), 'leaving deleted the scores';
END $$;

-- Ranking of 60 players: score, then time (none comes last), then the oldest date.
RESET ROLE;
CREATE TEMP TABLE players AS
    SELECT ('00000000-0000-0000-0001-' || lpad(n::text, 12, '0'))::uuid AS id, n FROM generate_series(1, 60) AS n;
INSERT INTO neon_auth."user" SELECT id FROM players;
INSERT INTO public.public_names (user_id, name) SELECT id, 'p' || n FROM players;
INSERT INTO public.best_scores (user_id, quiz_type, best_score, total, duration_ms, updated_at)
    SELECT id, 'countries',
        CASE n WHEN 60 THEN 12 WHEN 59 THEN 12 WHEN 58 THEN 11 ELSE 10 END, 20,
        CASE n WHEN 60 THEN 9000 WHEN 59 THEN NULL WHEN 58 THEN 1 WHEN 57 THEN 4000 WHEN 1 THEN NULL ELSE 5000 END,
        timestamptz '2026-01-01' + n * interval '1 day'
    FROM players;

SET ROLE authenticated;
SET test.player = '00000000-0000-0000-0001-000000000001';
DO $$
DECLARE
    names text[] := (SELECT array_agg(name ORDER BY rank) FROM public.leaderboard('countries'));
BEGIN
    ASSERT names[1:6] = ARRAY['p60', 'p59', 'p58', 'p57', 'p2', 'p3'], 'wrong order: ' || names::text;
    ASSERT cardinality(names) = 51 AND names[51] = 'p1', 'the caller comes after the 50 best';
    ASSERT (SELECT rank = 60 FROM public.leaderboard('countries') WHERE is_me), 'wrong rank of the caller';
END $$;

-- Guests read the same list, without ids or emails, and no table.
SET ROLE anonymous;
SET test.player = '';
DO $$ BEGIN
    ASSERT (SELECT count(*) = 50 AND NOT bool_or(is_me) FROM public.leaderboard('countries')), 'wrong list for guests';
    ASSERT (SELECT bool_and(to_jsonb(entry) - ARRAY['rank', 'name', 'score', 'total', 'duration_ms',
        'played_on', 'is_me'] = '{}') FROM public.leaderboard('countries') AS entry), 'the list says too much';
END $$;
SELECT public.must_fail('SELECT name FROM public.public_names', '42501');

-- Deleting the account also deletes the public name.
SET ROLE authenticated;
SET test.player = '00000000-0000-0000-0001-000000000060';
SELECT public.delete_my_account();
DO $$ BEGIN
    ASSERT (SELECT name FROM public.leaderboard('countries') WHERE rank = 1) = 'p59', 'a deleted player still appears';
END $$;
