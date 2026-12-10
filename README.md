# AI Venture Studio – kod och konfiguration (fas E1)

- `infra/` – Docker Compose för Postgres, Paperclip och Caddy, samt cloud-init för servern (Hetzner CX23).
- `venture-module/schema.sql` – databasschema för Single Source of Truth (testat mot Postgres 16, 13 tabeller).
- `scripts/openrouter-keys.sh` – skapar en OpenRouter-nyckel per agent med månadstak och sparar den i 1Password.

Hemligheter finns bara i 1Password-valvet "Studio Infra". `.env` på servern renderas därifrån och checkas aldrig in.
Flyttas till ett privat GitHub-förråd när studions GitHub är kopplat.
