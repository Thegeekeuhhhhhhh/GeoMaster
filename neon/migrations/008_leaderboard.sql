-- Order: 001 to 007, then this file (as the owner of the tables), then refresh the Data API
-- schema cache (Neon Console > Data API), then deploy the app version with the leaderboard.
-- Older app versions keep working: those that also write best_scores themselves only do so
-- when their score is better than the saved one, and the trigger of 003 has already saved it.
BEGIN;

-- Scores: only the trigger below writes best_scores now.
REVOKE INSERT, UPDATE ON public.best_scores FROM authenticated;
DROP POLICY "own best scores" ON public.best_scores;
CREATE POLICY "own best scores" ON public.best_scores
    FOR SELECT TO authenticated USING (auth.uid() = user_id);

-- SECURITY DEFINER: players can't write best_scores. NEW.user_id is safe: the
-- policy of score_history only accepts the player's own id.
ALTER FUNCTION public.update_best_score() SECURITY DEFINER;
REVOKE ALL ON FUNCTION public.update_best_score() FROM PUBLIC;

-- The players who chose to be on the leaderboard: no row, no appearance.
-- Not the account name, which starts as the beginning of the email address.
CREATE TABLE public.public_names (
    user_id uuid NOT NULL DEFAULT auth.uid() PRIMARY KEY
        REFERENCES neon_auth."user"(id) ON DELETE CASCADE,
    -- NFKC also catches the other forms of @. The list holds the control, invisible
    -- and bidi characters, and every space but the normal one.
    name text NOT NULL CONSTRAINT public_names_name_valid CHECK (
        char_length(name) BETWEEN 1 AND 30
        AND name = btrim(name)
        AND normalize(name, NFKC) !~ '@'
        AND name !~ '  |[\u0001-\u001F\u007F-\u00A0\u00AD\u034F\u061C\u115F\u1160\u1680\u17B4\u17B5\u180B-\u180F\u2000-\u200F\u2028-\u202F\u205F-\u206F\u2800\u3000\u3164\uFE00-\uFE0F\uFEFF\uFFA0\uFFF0-\uFFFB\U0001D173-\U0001D17A\U000E0000-\U000E0FFF]')
);
-- Unique ignoring case, so that nobody can pass for another player.
CREATE UNIQUE INDEX public_names_name_key ON public.public_names (lower(normalize(name, NFKC)));

ALTER TABLE public.public_names ENABLE ROW LEVEL SECURITY;
GRANT SELECT, INSERT (name), UPDATE (name), DELETE ON public.public_names TO authenticated;
CREATE POLICY "own public name" ON public.public_names
    FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- The 50 best players of a quiz, then the caller if they are lower.
-- SECURITY DEFINER: players can only read their own rows. This function returns
-- what they agreed to show, never a user id or an email. Guests can call it too.
-- No index needed: it looks up the scores of public_names by (user_id, quiz_type).
CREATE FUNCTION public.leaderboard(quiz text)
    RETURNS TABLE (rank bigint, name text, score integer, total integer,
                   duration_ms integer, played_on date, is_me boolean)
    LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
    AS $$
        SELECT * FROM (
            SELECT row_number() OVER (ORDER BY best.best_score DESC,
                                      best.duration_ms ASC NULLS LAST, best.updated_at, best.user_id),
                   players.name, best.best_score, best.total, best.duration_ms, best.updated_at::date,
                   COALESCE(best.user_id = auth.uid(), false)
            FROM public.public_names AS players
            JOIN public.best_scores AS best USING (user_id)
            WHERE best.quiz_type = quiz
        ) AS ranked (rank, name, score, total, duration_ms, played_on, is_me)
        WHERE ranked.rank <= 50 OR ranked.is_me
        ORDER BY ranked.rank;
    $$;
REVOKE ALL ON FUNCTION public.leaderboard(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.leaderboard(text) TO anonymous, authenticated;

COMMIT;
