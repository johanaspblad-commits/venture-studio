#!/usr/bin/env bash
# Körs en gång av cloud-init. Skapar .env med slumpade apphemligheter, startar tjänsterna
# och publicerar Paperclips engångslänk för att ta över styrelsen bakom lösenordsskyddet.
set -euo pipefail
cd /opt/studio/infra
IP=$(curl -fsS http://169.254.169.254/hetzner/v1/metadata/public-ipv4)
HOST=$(cat /etc/studio/host 2>/dev/null || echo "${IP//./-}.sslip.io")
# Beständig lagring: data och .env ligger på Hetzner-volymen och överlever ombyggnad.
VOL=""
for i in $(seq 1 60); do VOL=$(ls -d /mnt/HC_Volume_* 2>/dev/null | head -1 || true); [ -n "$VOL" ] && mountpoint -q "$VOL" && break; sleep 5; done
if [ -n "$VOL" ]; then
  mkdir -p "$VOL/data"
  [ -e data ] && [ ! -L data ] && rm -rf data
  ln -sfn "$VOL/data" data
  [ -f .env ] && [ ! -L .env ] && rm -f .env
  ln -sfn "$VOL/env" .env
  ENVFILE="$VOL/env"
else
  ENVFILE=.env
fi
if [ -f "$ENVFILE" ]; then
  sed -i "s/^STUDIO_HOST=.*/STUDIO_HOST=$HOST/" "$ENVFILE"
else
  umask 077
  {
    echo "STUDIO_HOST=$HOST"
    echo "POSTGRES_PASSWORD=$(openssl rand -hex 24)"
    echo "BETTER_AUTH_SECRET=$(openssl rand -hex 32)"
    echo "PAPERCLIP_AGENT_JWT_SECRET=$(openssl rand -hex 32)"
    echo "PAPERCLIP_TOOL_ACTION_SIGNING_SECRET=$(openssl rand -hex 32)"
    echo "CADDY_AUTH_USER=$(cat /etc/studio/caddy.user)"
    echo "CADDY_AUTH_HASH='$(cat /etc/studio/caddy.hash)'"
  } > "$ENVFILE"
fi
mkdir -p data/paperclip data/postgres data/caddy status && chown -R 1000:1000 data/paperclip
echo "pulling $(date -Is)" > status/state.txt
docker compose pull -q
docker compose up -d
status() { { echo "$1 $(date -Is)"; docker compose ps --format '{{.Service}} {{.State}} {{.Health}}'; } > status/state.txt; }
status starting
for i in $(seq 1 60); do
  if docker compose exec -T paperclip node -e "fetch('http://127.0.0.1:3100/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"; then break; fi
  sleep 10
done
# Första administratören tas över i webbläsaren ("Claim this instance") bakom basic_auth.
status up
docker compose logs --tail 200 paperclip > status/paperclip.log 2>&1 || true
