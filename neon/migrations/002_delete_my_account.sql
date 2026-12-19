-- Neon Auth has no endpoint for players to delete their own account.
-- SECURITY DEFINER: players have no access to neon_auth. The function takes no
-- argument, so a player can only delete the account of their own token.
-- Sessions, sign-in methods and scores follow through ON DELETE CASCADE.
CREATE FUNCTION public.delete_my_account() RETURNS void
    LANGUAGE sql SECURITY DEFINER SET search_path = ''
    AS $$
        DELETE FROM neon_auth.verification WHERE value = auth.uid()::text;
        DELETE FROM neon_auth."user" WHERE id = auth.uid();
    $$;
REVOKE ALL ON FUNCTION public.delete_my_account() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_my_account() TO authenticated;
