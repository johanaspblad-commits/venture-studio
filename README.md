# AI Venture Studio – kod och konfiguration (fas E1)

- `infra/` – Docker Compose för Postgres, Paperclip och Caddy (TLS + lösenordsskydd) och `bootstrap.sh` som körs en gång på servern.
- `venture-module/schema.sql` – databasschema för Single Source of Truth (Postgres 16, 13 tabeller, databasen `venture`).
- `scripts/openrouter-keys.sh` – skapar en OpenRouter-nyckel per agent med månadstak och sparar den i 1Password.
- `scripts/deploy-hetzner.py` – skapar servern (Hetzner CX23) med cloud-init. Ingen SSH behövs för driftsättning.

Hemligheter finns bara i 1Password-valvet "Studio Infra". Apphemligheter skapas på servern och checkas aldrig in.
Status efter start: `https://<ip-med-bindestreck>.sslip.io/studio-status/state.txt` (bakom inloggningen).
