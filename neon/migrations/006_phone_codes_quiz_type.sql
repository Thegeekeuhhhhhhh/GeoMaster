-- Allow the scores of the Phone Codes quiz.
ALTER TABLE public.best_scores
    DROP CONSTRAINT best_scores_valid,
    ADD CONSTRAINT best_scores_valid CHECK (
        quiz_type IN ('flags', 'capitals', 'states', 'countries', 'neighbours', 'us_capitals', 'phone_codes')
        AND total BETWEEN 1 AND 300 AND best_score BETWEEN 0 AND total);

ALTER TABLE public.score_history
    DROP CONSTRAINT score_history_valid,
    ADD CONSTRAINT score_history_valid CHECK (
        quiz_type IN ('flags', 'capitals', 'states', 'countries', 'neighbours', 'us_capitals', 'phone_codes')
        AND total BETWEEN 1 AND 300 AND score BETWEEN 0 AND total);
