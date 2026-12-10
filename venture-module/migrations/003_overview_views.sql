-- Vyer för Johans översikt.
CREATE OR REPLACE VIEW overview_budget AS
SELECT coalesce(v.name, 'Studion') AS owner, b.category, b.agent, b.cap_sek, u.used_sek, u.used_pct, b.period_end
FROM budget_usage u JOIN budget b ON b.id = u.id LEFT JOIN venture v ON v.id = b.venture_id
ORDER BY owner, b.category;
CREATE OR REPLACE VIEW overview_pending AS
SELECT a.id, coalesce(v.name, 'Studion') AS owner, d.kind, d.proposal, d.recommendation, a.amount_sek, a.created_at
FROM approval a JOIN decision d ON d.id = a.decision_id LEFT JOIN venture v ON v.id = d.venture_id
WHERE a.status IN ('pending','question') ORDER BY a.created_at;
GRANT SELECT ON overview_budget, overview_pending TO venture_api;
REVOKE ALL ON schema_migration FROM venture_api;
