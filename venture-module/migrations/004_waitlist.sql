-- Väntelistor för verksamheternas landningssidor. Publikt endast INSERT via Caddy (POST /v-api/waitlist).
CREATE TABLE IF NOT EXISTS waitlist (
  id bigserial PRIMARY KEY,
  venture_slug text NOT NULL CHECK (venture_slug ~ '^[a-z0-9-]{2,40}$'),
  email text NOT NULL CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' AND length(email) <= 200),
  consent boolean NOT NULL CHECK (consent),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (venture_slug, email)
);
GRANT SELECT, INSERT ON waitlist TO venture_api;
GRANT USAGE, SELECT ON SEQUENCE waitlist_id_seq TO venture_api;
CREATE OR REPLACE VIEW waitlist_count AS SELECT venture_slug, count(*) AS signups, max(created_at) AS latest FROM waitlist GROUP BY venture_slug;
GRANT SELECT ON waitlist_count TO venture_api;
