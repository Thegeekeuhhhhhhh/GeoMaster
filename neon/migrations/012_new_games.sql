-- Run this BEFORE deploying the app version with the new games.
BEGIN;

-- Allow the scores of the games played in rounds.
ALTER TABLE public.best_scores
    DROP CONSTRAINT best_scores_valid,
    ADD CONSTRAINT best_scores_valid CHECK (
        quiz_type IN ('flags', 'capitals', 'states', 'countries', 'neighbours', 'us_capitals', 'phone_codes',
                      'flags_typed', 'capitals_typed', 'us_capitals_typed', 'countries_map', 'states_map',
                      'tries', 'mystery', 'journey', 'higher_lower')
        AND total BETWEEN 1 AND 300 AND best_score BETWEEN 0 AND total);

ALTER TABLE public.score_history
    DROP CONSTRAINT score_history_valid,
    ADD CONSTRAINT score_history_valid CHECK (
        quiz_type IN ('flags', 'capitals', 'states', 'countries', 'neighbours', 'us_capitals', 'phone_codes',
                      'flags_typed', 'capitals_typed', 'us_capitals_typed', 'countries_map', 'states_map',
                      'tries', 'mystery', 'journey', 'higher_lower')
        AND total BETWEEN 1 AND 300 AND score BETWEEN 0 AND total);

COMMIT;
