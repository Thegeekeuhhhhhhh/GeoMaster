-- What Neon Auth and the Data API create, reduced to what schema.sql needs.
CREATE ROLE anonymous NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA neon_auth;
CREATE TABLE neon_auth."user" (id uuid PRIMARY KEY);
CREATE TABLE neon_auth.verification (value text);
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anonymous, authenticated;
-- The real one reads the JWT; here, SET test.player chooses who is signed in.
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE
    AS $$ SELECT nullif(current_setting('test.player', true), '')::uuid $$;
