#!/usr/bin/env bash
# Körs var 5:e minut av systemd (studio-update.timer). Hämtar main från GitHub med en läs-nyckel
# och startar om tjänsterna om infra eller venture-modulen ändrats. Data och .env rörs aldrig.
set -euo pipefail
# Kör från en kopia, eftersom skriptet skriver över sig självt under rsync.
if [ "${STUDIO_UPDATE_COPY:-}" != 1 ]; then
  cp "$0" /tmp/studio-update.sh && STUDIO_UPDATE_COPY=1 exec bash /tmp/studio-update.sh "$@"
fi
SRC=/opt/studio-src
export GIT_SSH_COMMAND="ssh -i /etc/studio/deploy_key -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
if [ ! -d "$SRC/.git" ]; then
  git clone -q --depth 1 git@github.com:johanaspblad-commits/venture-studio.git "$SRC"
else
  git -C "$SRC" fetch -q --depth 1 origin main
  [ "$(git -C "$SRC" rev-parse HEAD)" = "$(git -C "$SRC" rev-parse origin/main)" ] && [ -f /opt/studio/.deployed-v2 ] && exit 0
  git -C "$SRC" reset -q --hard origin/main
fi
rsync -a --exclude data --exclude .env --exclude status "$SRC/infra/" /opt/studio/infra/
rsync -a "$SRC/venture-module/" /opt/studio/venture-module/
chmod +x /opt/studio/infra/*.sh
cd /opt/studio/infra
mkdir -p /opt/studio/overview && rsync -a --delete "$SRC/overview/" /opt/studio/overview/
# Lösenord för venture-API:t skapas en gång och sparas i .env på volymen.
grep -q '^VENTURE_DB_PASSWORD=' .env || echo "VENTURE_DB_PASSWORD=$(openssl rand -hex 24)" >> .env
mkdir -p data/sites && chown 1000:1000 data/sites
# Vaktens hemligheter: krypterade i förrådet med deploy-nyckelns publika del, dekrypteras här. Får aldrig stoppa resten.
mkdir -p data/vakt && chmod 700 data/vakt
command -v age >/dev/null || { apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq age >/dev/null; } || true
{
  echo "age: $(command -v age || echo saknas) $(age --version 2>&1 || true)"
  echo "nyckel: $(ls -l /etc/studio/deploy_key 2>&1 | awk '{print $1,$3,$5}') $(head -1 /etc/studio/deploy_key 2>&1 | cut -c1-40)"
  echo "fil: $(ls -l "$SRC/infra/secrets/vakt.env.age" 2>&1 | awk '{print $5}')"
  if age -d -i /etc/studio/deploy_key -o data/vakt/vakt.env.new "$SRC/infra/secrets/vakt.env.age" 2>&1; then
    chmod 600 data/vakt/vakt.env.new && mv data/vakt/vakt.env.new data/vakt/vakt.env && echo "dekrypterad ok"
  else echo "dekryptering misslyckades: $?"; fi
} > status/vakt-decrypt.txt 2>&1 || true
# Läsbrowserns hemligheter (Reddit, bara läsning), samma metod.
mkdir -p data/browser && chmod 700 data/browser
{ age -d -i /etc/studio/deploy_key -o data/browser/browser.env.new "$SRC/infra/secrets/browser.env.age" && chmod 644 data/browser/browser.env.new && mv data/browser/browser.env.new data/browser/browser.env && echo "browser: dekrypterad ok"; } >> status/vakt-decrypt.txt 2>&1 || true
# Starta om läsbrowsern när dess kod ändrats.
if ! cmp -s "$SRC/infra/browser/server.js" data/browser/server.js.last; then cp "$SRC/infra/browser/server.js" data/browser/server.js.last; docker compose restart browser >/dev/null 2>&1 || true; fi
docker compose up -d --remove-orphans
# Databasmigreringar för venture-modulen, var och en körs en gång.
PW=$(grep '^VENTURE_DB_PASSWORD=' .env | cut -d= -f2)
psql() { docker compose exec -T postgres psql -U studio -d venture -v ON_ERROR_STOP=1 -q "$@"; }
for i in $(seq 1 30); do psql -c 'select 1' >/dev/null 2>&1 && break; sleep 2; done
psql -c "CREATE TABLE IF NOT EXISTS schema_migration (name text PRIMARY KEY, applied_at timestamptz DEFAULT now())"
for f in $(ls /opt/studio/venture-module/migrations/*.sql | sort); do
  n=$(basename "$f")
  if [ -z "$(psql -tAc "SELECT 1 FROM schema_migration WHERE name='$n'")" ]; then
    psql -v pw="$PW" -f "/venture-migrations/$n" && psql -c "INSERT INTO schema_migration(name) VALUES ('$n')"
  fi
done
docker compose restart venture-api >/dev/null
git -C "$SRC" rev-parse HEAD > /opt/studio/.deployed-v2
{ echo "deployed $(cat /opt/studio/.deployed-v2) $(date -Is)"; docker compose ps --format '{{.Service}} {{.State}} {{.Health}}';
  echo "migreringar: $(psql -tAc "select string_agg(name, ' ') from schema_migration")"; } > /opt/studio/infra/status/deploy.txt
docker compose logs --tail 30 venture-api > /opt/studio/infra/status/venture-api.log 2>&1 || true
