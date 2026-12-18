-- Run this BEFORE deploying the app version that sends duration_ms, then refresh the
-- Data API schema cache (Neon Console > Data API). Older app versions keep working.
BEGIN;

-- Null for the games played before the timer, or longer than a day.
ALTER TABLE public.score_history
    ADD COLUMN duration_ms integer,
    ADD CONSTRAINT score_history_duration_valid CHECK (duration_ms BETWEEN 1 AND 86400000);
ALTER TABLE public.best_scores
    ADD COLUMN duration_ms integer,
    ADD CONSTRAINT best_scores_duration_valid CHECK (duration_ms BETWEEN 1 AND 86400000);

GRANT INSERT (duration_ms) ON public.score_history TO authenticated;
-- For the trigger below, which runs with the rights of the player.
GRANT INSERT (duration_ms), UPDATE (duration_ms) ON public.best_scores TO authenticated;

CREATE OR REPLACE FUNCTION public.update_best_score() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
    INSERT INTO public.best_scores AS best (user_id, quiz_type, best_score, total, duration_ms, updated_at)
    VALUES (NEW.user_id, NEW.quiz_type, NEW.score, NEW.total, NEW.duration_ms, now())
    ON CONFLICT (user_id, quiz_type) DO UPDATE
        SET best_score = EXCLUDED.best_score,
            total = EXCLUDED.total,
            duration_ms = EXCLUDED.duration_ms,
            updated_at = EXCLUDED.updated_at
        WHERE best.best_score < EXCLUDED.best_score
            -- With equal scores the fastest wins, and any time beats no time.
            OR (best.best_score = EXCLUDED.best_score
                AND EXCLUDED.duration_ms < COALESCE(best.duration_ms, 2147483647));
    RETURN NULL;
END $$;

COMMIT;
