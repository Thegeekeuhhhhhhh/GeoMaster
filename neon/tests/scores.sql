-- Saving scores, as a signed-in player does through the Data API.
-- Run by CI on an empty database, after setup.sql and schema.sql.
INSERT INTO neon_auth."user" VALUES
    ('00000000-0000-0000-0000-00000000000a'), ('00000000-0000-0000-0000-00000000000b');

SET ROLE authenticated;
SET test.player = '00000000-0000-0000-0000-00000000000a';

DO $$
DECLARE
    game record;
    best text;
BEGIN
    FOR game IN SELECT * FROM (VALUES
        (1, 'first score', 10, NULL, '10 -'),
        (2, 'better score', 12, NULL, '12 -'),
        (3, 'worse score', 11, 500, '12 -'),
        (4, 'same score, first known time', 12, 900, '12 900'),
        (5, 'same score, slower', 12, 950, '12 900'),
        (6, 'same score, faster', 12, 800, '12 800'),
        (7, 'same score, no time', 12, NULL, '12 800'),
        (8, 'better score, slower', 13, 990, '13 990')
    ) AS games (n, name, score, duration_ms, expected) ORDER BY n LOOP
        INSERT INTO public.score_history (user_id, quiz_type, score, total, duration_ms)
            VALUES (auth.uid(), 'flags', game.score, 20, game.duration_ms);
        SELECT concat(best_score, ' ', coalesce(duration_ms::text, '-')) INTO STRICT best
            FROM public.best_scores WHERE quiz_type = 'flags';
        ASSERT best = game.expected, format('%s: %s instead of %s', game.name, best, game.expected);
    END LOOP;
    ASSERT (SELECT count(*) = 8 FROM public.score_history), 'every game is in the history';
END $$;

-- The app sends a score again when the answer got lost: it must count once.
DO $$
BEGIN
    INSERT INTO public.score_history (user_id, quiz_type, score, total, client_id)
        VALUES (auth.uid(), 'capitals', 5, 20, '00000000-0000-0000-0000-000000000001');
    INSERT INTO public.score_history (user_id, quiz_type, score, total, client_id)
        VALUES (auth.uid(), 'capitals', 5, 20, '00000000-0000-0000-0000-000000000001');
    RAISE assert_failure USING MESSAGE = 'the same score was saved twice';
EXCEPTION WHEN unique_violation THEN NULL;
END $$;

SET test.player = '00000000-0000-0000-0000-00000000000b';
DO $$
BEGIN
    ASSERT NOT EXISTS (SELECT FROM public.score_history), 'a player sees the history of another';
    ASSERT NOT EXISTS (SELECT FROM public.best_scores), 'a player sees the best scores of another';
    INSERT INTO public.score_history (user_id, quiz_type, score, total)
        VALUES ('00000000-0000-0000-0000-00000000000a', 'flags', 20, 20);
    RAISE assert_failure USING MESSAGE = 'a player saved a score for another';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;

-- Guests have no access to the scores at all.
SET ROLE anonymous;
DO $$
BEGIN
    PERFORM FROM public.best_scores;
    RAISE assert_failure USING MESSAGE = 'a guest can read the scores';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
