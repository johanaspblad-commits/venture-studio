-- Studions budget för piloten (fas C, 5 000 kr, 2026-12-10 till 2027-05-10) och verktygsregister.
INSERT INTO budget (venture_id, agent, category, cap_sek, period_start, period_end)
SELECT NULL, a, c::budget_category, cap, '2026-12-10', '2027-05-10' FROM (VALUES
  ('builder','ai',1300), (NULL,'ai',1000), (NULL,'operations',1200), (NULL,'start',1000), (NULL,'reserve',500)
) v(a,c,cap)
WHERE NOT EXISTS (SELECT 1 FROM budget WHERE venture_id IS NULL);

INSERT INTO tool (name, purpose, cost_note, integration, permissions, vault_ref, allowed_agents, health, checked_at) VALUES
 ('OpenRouter','Modellanrop för alla agenter','Tokenpris, tak per agentnyckel','Anthropic-kompatibelt API','En nyckel per agent, bara anrop','op://Studio Infra/OpenRouter <agent>/credential','{ceo,strategist,builder,growth,qa,controller}','verified',now()),
 ('Hetzner Cloud','Server och lagring','ca 92 kr/mån','REST-API','Endast Claude/Johan','op://Studio Infra (HCLOUD_TOKEN i miljön)','{}','verified',now()),
 ('1Password','Hemligheter','ca 600 kr/år','service account','Läs/skriv i Studio Infra','-','{}','verified',now()),
 ('GitHub','Kod och skill-bibliotek','Gratis','git, REST','Deploy-nyckel läs för servern','op://Studio Infra/Studio deploy key (GitHub read)','{builder}','verified',now()),
 ('Cloudflare','Domän aspblad.site och DNS','ca 150 kr/år','Webbgränssnitt','Endast Johan','-','{}','verified',now())
ON CONFLICT (name) DO NOTHING;

INSERT INTO event (actor, kind, payload)
SELECT 'claude', 'studio_started', '{"note":"Grunden för studion klar: server, Paperclip, sex agenter"}'
WHERE NOT EXISTS (SELECT 1 FROM event);
