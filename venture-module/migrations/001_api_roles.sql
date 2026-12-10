-- Roller för venture-API:t (PostgREST). Körs av infra/update.sh med -v pw=<lösenord>.
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'venture_api') THEN CREATE ROLE venture_api NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'venture_auth') THEN CREATE ROLE venture_auth LOGIN NOINHERIT; END IF;
END $$;
ALTER ROLE venture_auth PASSWORD :'pw';
GRANT venture_api TO venture_auth;
GRANT USAGE ON SCHEMA public TO venture_api;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO venture_api;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO venture_api;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE ON TABLES TO venture_api;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO venture_api;
