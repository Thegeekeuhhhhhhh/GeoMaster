-- Deleting an account: an error without a player, and only the caller's data.
SET ROLE authenticated;
SET test.player = '';
DO $$
BEGIN
    PERFORM public.delete_my_account();
    RAISE assert_failure USING MESSAGE = 'a deletion without a player looks done';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
SET test.player = '00000000-0000-0000-0000-00000000000b';
SELECT public.delete_my_account();
RESET ROLE;
DO $$
BEGIN
    ASSERT NOT EXISTS (SELECT FROM neon_auth."user" WHERE id = '00000000-0000-0000-0000-00000000000b'),
        'the account of the player is deleted';
    ASSERT EXISTS (SELECT FROM neon_auth."user" WHERE id = '00000000-0000-0000-0000-00000000000a'),
        'the other accounts stay';
END $$;
