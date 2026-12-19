-- Run this BEFORE deploying the app version that sends client_id, then refresh the
-- Data API schema cache (Neon Console > Data API). Older app versions keep working.
BEGIN;

ALTER TABLE public.score_history ADD COLUMN client_id uuid;
ALTER TABLE public.score_history
    ADD CONSTRAINT score_history_user_id_client_id_key UNIQUE (user_id, client_id);
GRANT INSERT (client_id) ON public.score_history TO authenticated;

CREATE FUNCTION public.update_best_score() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
    INSERT INTO public.best_scores AS best (user_id, quiz_type, best_score, total, updated_at)
    VALUES (NEW.user_id, NEW.quiz_type, NEW.score, NEW.total, now())
    ON CONFLICT (user_id, quiz_type) DO UPDATE
        SET best_score = EXCLUDED.best_score,
            total = EXCLUDED.total,
            updated_at = EXCLUDED.updated_at
        WHERE best.best_score < EXCLUDED.best_score;
    RETURN NULL;
END $$;

CREATE TRIGGER update_best_score AFTER INSERT ON public.score_history
    FOR EACH ROW EXECUTE FUNCTION public.update_best_score();

COMMIT;
