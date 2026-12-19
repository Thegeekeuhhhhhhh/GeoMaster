-- GeoMaster schema on Neon (database: geomaster).
-- Migrated from the Supabase backup of 21-11-2026: public schema only.
-- Reference data (countries_data, us_states_data) was copied as-is, then
-- countries_data was enriched: current exports in data/<table>.json.
-- User data (accounts, scores) was not migrated: users live in neon_auth.
--
-- Prerequisites (already done on the Neon project):
--   * Neon Auth enabled on the branch  -> creates neon_auth.* and auth.uid()
--   * Data API enabled on "geomaster"  -> creates roles anonymous / authenticated

CREATE TABLE public.countries_data (
    "flagLink" text,
    "countryName" text,
    "internetExtensions" text[] NOT NULL,
    cca3 text NOT NULL PRIMARY KEY,
    "unMember" boolean NOT NULL,
    capital text[] NOT NULL,
    borders text[] NOT NULL,
    area numeric NOT NULL,
    "iddRoot" text NOT NULL,
    "iddSuffixes" text[] NOT NULL,
    translations jsonb,
    "emblemLink" text,
    currencies text[],
    languages text[],
    population numeric,
    cca2 text,
    "shortName" text,
    -- {"fra": ["Paris"], ...}: same order as capital; keys match AppLanguage.translationKey
    "capitalTranslations" jsonb DEFAULT '{}' NOT NULL,
    -- Other accepted answers: USA, RDC, ...
    aliases text[] DEFAULT '{}' NOT NULL,
    continent text NOT NULL,
    CONSTRAINT countries_data_continent_valid CHECK (continent IN (
        'africa', 'antarctica', 'asia', 'europe', 'north_america', 'oceania', 'south_america'))
);
COMMENT ON TABLE public.countries_data IS 'This table contains everything you need to know about a country';
-- The rules for countries on two continents are in migrations/005_continents.sql.
COMMENT ON COLUMN public.countries_data.continent IS 'UN geoscheme (M49), with the Americas split in two';

CREATE TABLE public.us_states_data (
    id text NOT NULL PRIMARY KEY,
    name text NOT NULL,
    capital text NOT NULL,
    population numeric NOT NULL
);
COMMENT ON TABLE public.us_states_data IS 'This table contains all the data about US States used in Geo Master';

CREATE TABLE public.best_scores (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    user_id uuid NOT NULL DEFAULT auth.uid()
        REFERENCES neon_auth."user"(id) ON DELETE CASCADE,
    quiz_type text NOT NULL,
    best_score integer NOT NULL,
    total integer NOT NULL,
    updated_at timestamp with time zone DEFAULT now(),
    -- Null for the games played before the timer, or longer than a day
    duration_ms integer CONSTRAINT best_scores_duration_valid
        CHECK (duration_ms BETWEEN 1 AND 86400000),
    CONSTRAINT best_scores_user_id_quiz_type_key UNIQUE (user_id, quiz_type),
    CONSTRAINT best_scores_valid CHECK (
        quiz_type IN ('flags', 'capitals', 'states', 'countries', 'neighbours', 'us_capitals', 'phone_codes',
                      'flags_typed', 'capitals_typed', 'us_capitals_typed', 'countries_map', 'states_map',
                      'tries', 'mystery', 'journey', 'higher_lower')
        AND total BETWEEN 1 AND 300 AND best_score BETWEEN 0 AND total)
);

CREATE TABLE public.score_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    user_id uuid NOT NULL DEFAULT auth.uid()
        REFERENCES neon_auth."user"(id) ON DELETE CASCADE,
    quiz_type text NOT NULL,
    score integer NOT NULL,
    total integer NOT NULL,
    played_at timestamp with time zone DEFAULT now(),
    -- Chosen by the app, so that sending the same score again is refused
    client_id uuid,
    duration_ms integer CONSTRAINT score_history_duration_valid
        CHECK (duration_ms BETWEEN 1 AND 86400000),
    CONSTRAINT score_history_user_id_client_id_key UNIQUE (user_id, client_id),
    CONSTRAINT score_history_valid CHECK (
        quiz_type IN ('flags', 'capitals', 'states', 'countries', 'neighbours', 'us_capitals', 'phone_codes',
                      'flags_typed', 'capitals_typed', 'us_capitals_typed', 'countries_map', 'states_map',
                      'tries', 'mystery', 'journey', 'higher_lower')
        AND total BETWEEN 1 AND 300 AND score BETWEEN 0 AND total)
);
CREATE INDEX score_history_user_played_idx ON public.score_history (user_id, played_at DESC);

-- Saving a score is one write for the app: the best score follows by itself.
-- SECURITY DEFINER: players can't write best_scores. NEW.user_id is safe: the
-- policy of score_history only accepts the player's own id.
CREATE FUNCTION public.update_best_score() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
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
REVOKE ALL ON FUNCTION public.update_best_score() FROM PUBLIC;

CREATE TRIGGER update_best_score AFTER INSERT ON public.score_history
    FOR EACH ROW EXECUTE FUNCTION public.update_best_score();

-- Access control for the Data API ------------------------------------------
ALTER TABLE public.countries_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.us_states_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.best_scores    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.score_history  ENABLE ROW LEVEL SECURITY;

GRANT USAGE ON SCHEMA public TO anonymous, authenticated;
GRANT SELECT ON public.countries_data, public.us_states_data TO anonymous, authenticated;
GRANT SELECT ON public.best_scores TO authenticated;
-- Column grants: clients can't choose row ids or played_at.
GRANT SELECT, INSERT (user_id, quiz_type, score, total, client_id, duration_ms)
    ON public.score_history TO authenticated;

CREATE POLICY "Enable read access for all users" ON public.countries_data
    FOR SELECT TO anonymous, authenticated USING (true);
CREATE POLICY "Enable read access for all users" ON public.us_states_data
    FOR SELECT TO anonymous, authenticated USING (true);
CREATE POLICY "own best scores" ON public.best_scores
    FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own history" ON public.score_history
    FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Neon Auth has no endpoint for players to delete their own account.
-- SECURITY DEFINER: players have no access to neon_auth. The function takes no
-- argument, so a player can only delete the account of their own token.
-- Sessions, sign-in methods and scores follow through ON DELETE CASCADE.
CREATE FUNCTION public.delete_my_account() RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
    BEGIN
        -- Deleting nothing would still tell the player that it is done.
        IF auth.uid() IS NULL THEN
            RAISE insufficient_privilege USING MESSAGE = 'no player in the token';
        END IF;
        DELETE FROM neon_auth.verification WHERE value = auth.uid()::text;
        DELETE FROM neon_auth."user" WHERE id = auth.uid();
    END $$;
REVOKE ALL ON FUNCTION public.delete_my_account() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_my_account() TO authenticated;

-- Leaderboard -------------------------------------------------------------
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
