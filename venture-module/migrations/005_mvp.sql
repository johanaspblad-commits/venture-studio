-- MVP 2026-12-11: idébank, lärdomsbank, beslutslogg för pengar, kortkontroll och nödstopp.
CREATE TABLE IF NOT EXISTS idea (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  category text NOT NULL,            -- mallar, guider, tillagg, promptpaket, webbverktyg, datalistor, innehall
  problem text,                      -- med kundernas egna ord
  customer text,
  current_solution text,
  sources jsonb NOT NULL DEFAULT '[]',   -- [{url, datum, vad}]
  score int,                         -- 0-36
  score_detail jsonb NOT NULL DEFAULT '{}',
  weakest_point text,
  test_proposal jsonb NOT NULL DEFAULT '{}',
  accounts_needed text,
  status text NOT NULL DEFAULT 'ny', -- ny, poangsatt, foreslagen, rapport, testas, struken, vilande
  reason text,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS learning (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venture_id uuid REFERENCES venture(id),
  idea_id uuid REFERENCES idea(id),
  believed text NOT NULL,            -- vad vi trodde
  happened text NOT NULL,            -- vad som hände
  change text NOT NULL,              -- vad vi gör annorlunda
  actor text,
  created_at timestamptz NOT NULL DEFAULT now()
);
-- Beslutslogg för pengar: varje ja från Johan med tjänst och belopp. Kortkontrollen jämför mot denna.
CREATE TABLE IF NOT EXISTS approved_spend (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  service text NOT NULL,
  description text NOT NULL,
  amount_sek numeric(12,2) NOT NULL,
  period text NOT NULL CHECK (period IN ('once','monthly','yearly')),
  venture_id uuid REFERENCES venture(id),
  paperclip_approval_id text,
  approved_by text NOT NULL DEFAULT 'johan',
  approved_at timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz,
  note text
);
CREATE TABLE IF NOT EXISTS charge_snapshot (
  id bigserial PRIMARY KEY,
  source text NOT NULL,
  taken_at timestamptz NOT NULL DEFAULT now(),
  data jsonb NOT NULL
);
CREATE TABLE IF NOT EXISTS stop_event (
  id bigserial PRIMARY KEY,
  kind text NOT NULL,                -- nodstopp, omstart, larm
  at timestamptz NOT NULL DEFAULT now(),
  detail jsonb NOT NULL DEFAULT '{}'
);
GRANT SELECT, INSERT, UPDATE ON idea, learning, approved_spend, charge_snapshot, stop_event TO venture_api;
GRANT USAGE, SELECT ON SEQUENCE charge_snapshot_id_seq, stop_event_id_seq TO venture_api;
-- Redan godkända kostnader (Johans beslut 2026-12-10).
INSERT INTO approved_spend (service, description, amount_sek, period, approved_at, note)
SELECT * FROM (VALUES
  ('hetzner', 'Server CX23 (studio-1)', 85.00, 'monthly', '2026-12-10'::timestamptz, 'Godkänt i fas E'),
  ('hetzner', 'Lagringsvolym studio-data 10 GB', 8.00, 'monthly', '2026-12-10'::timestamptz, 'Godkänt i fas E'),
  ('openrouter', 'AI-krediter, köpta en gång (10 USD)', 103.60, 'once', '2026-12-10'::timestamptz, 'Förbetalt. Nya köp = kortdragning som kräver ja.')
) v WHERE NOT EXISTS (SELECT 1 FROM approved_spend);
