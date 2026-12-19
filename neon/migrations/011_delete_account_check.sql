-- An account deletion without a known player is now an error, not a false success.
CREATE OR REPLACE FUNCTION public.delete_my_account() RETURNS void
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
