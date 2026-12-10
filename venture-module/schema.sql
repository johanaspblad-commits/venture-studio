-- Venture-modulen: Single Source of Truth (fas B, datamodell).
-- Körs mot databasen "venture". Inga hemligheter lagras här.
\connect venture

CREATE TYPE lifecycle_step AS ENUM (
  'discovery','validation','investment_decision','resource_preparation','development',
  'quality_assurance','launch','operations','evaluation','portfolio_decision');
CREATE TYPE venture_status AS ENUM ('active','paused','closed','sold');
CREATE TYPE autonomy_mode AS ENUM ('supervised','autonomous');
CREATE TYPE approval_status AS ENUM ('pending','approved','rejected','question');
CREATE TYPE budget_category AS ENUM ('start','development','marketing','operations','ai','test','reserve');

CREATE TABLE venture (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  step lifecycle_step NOT NULL DEFAULT 'discovery',
  mode autonomy_mode NOT NULL DEFAULT 'supervised',
  status venture_status NOT NULL DEFAULT 'active',
  paperclip_company_id text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE investment_thesis (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venture_id uuid NOT NULL REFERENCES venture(id),
  version int NOT NULL,
  problem text, target_group text, business_model text,
  assumptions jsonb NOT NULL DEFAULT '[]',
  milestones jsonb NOT NULL DEFAULT '[]',
  success_criteria jsonb NOT NULL DEFAULT '[]',
  kill_criteria jsonb NOT NULL DEFAULT '[]',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (venture_id, version)
);

CREATE TABLE decision (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venture_id uuid REFERENCES venture(id),
  kind text NOT NULL,              -- t.ex. gate_G1, new_cost, publish, budget_increase
  proposal text NOT NULL,
  evidence jsonb NOT NULL DEFAULT '{}',
  recommendation text,
  outcome text,
  decided_by text,                 -- 'johan', 'rule:<namn>'
  decided_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE approval (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  decision_id uuid NOT NULL REFERENCES decision(id),
  amount_sek numeric(12,2),
  status approval_status NOT NULL DEFAULT 'pending',
  remind_at timestamptz,
  notified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE plan (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venture_id uuid NOT NULL REFERENCES venture(id),
  version int NOT NULL,
  roadmap jsonb NOT NULL DEFAULT '[]',
  goals jsonb NOT NULL DEFAULT '[]',
  approved_decision_id uuid REFERENCES decision(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (venture_id, version)
);

CREATE TABLE budget (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venture_id uuid REFERENCES venture(id),   -- NULL = studions egen drift
  agent text,                                -- NULL = hela posten
  category budget_category NOT NULL,
  cap_sek numeric(12,2) NOT NULL,
  period_start date NOT NULL,
  period_end date NOT NULL
);

CREATE TABLE cost_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  budget_id uuid NOT NULL REFERENCES budget(id),
  amount numeric(12,4) NOT NULL,
  currency char(3) NOT NULL,
  amount_sek numeric(12,2) NOT NULL,
  source text NOT NULL,            -- openrouter, hetzner, stripe, invoice
  agent text, paperclip_task_id text,
  occurred_at timestamptz NOT NULL DEFAULT now()
);

CREATE VIEW budget_usage AS
SELECT b.*, coalesce(sum(c.amount_sek),0) AS used_sek,
       round(100 * coalesce(sum(c.amount_sek),0) / nullif(b.cap_sek,0), 1) AS used_pct
FROM budget b LEFT JOIN cost_event c ON c.budget_id = b.id
GROUP BY b.id;

CREATE TABLE tool (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  purpose text, cost_note text, integration text,
  permissions text,                -- vad nyckeln får göra (använda, aldrig administrera)
  vault_ref text,                  -- op://Vault/Item/field, aldrig själva värdet
  allowed_agents text[] NOT NULL DEFAULT '{}',
  health text NOT NULL DEFAULT 'unverified',  -- unverified, verified, failing
  checked_at timestamptz
);

CREATE TABLE venture_tool (
  venture_id uuid REFERENCES venture(id),
  tool_id uuid REFERENCES tool(id),
  PRIMARY KEY (venture_id, tool_id)
);

CREATE TABLE skill (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL, origin text NOT NULL, version_ref text NOT NULL,  -- commit-hash
  license text, dependencies jsonb NOT NULL DEFAULT '[]',
  security_review jsonb, test_results jsonb,
  for_agents text[] NOT NULL DEFAULT '{}',
  status text NOT NULL DEFAULT 'proposed',     -- proposed, sandbox, approved, rejected
  UNIQUE (name, version_ref)
);

CREATE TABLE metric (
  venture_id uuid NOT NULL REFERENCES venture(id),
  kpi text NOT NULL, value numeric NOT NULL,
  period_start date NOT NULL, period_end date NOT NULL, source text NOT NULL,
  PRIMARY KEY (venture_id, kpi, period_start)
);

CREATE TABLE evaluation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venture_id uuid NOT NULL REFERENCES venture(id),
  day int NOT NULL CHECK (day IN (30,60,90)),
  result jsonb NOT NULL, root_cause text, recommendation text,
  decision_id uuid REFERENCES decision(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Händelselogg: allt som ändrar plan, budget eller status.
CREATE TABLE event (
  id bigserial PRIMARY KEY,
  venture_id uuid REFERENCES venture(id),
  actor text NOT NULL, kind text NOT NULL, payload jsonb NOT NULL DEFAULT '{}',
  at timestamptz NOT NULL DEFAULT now()
);
