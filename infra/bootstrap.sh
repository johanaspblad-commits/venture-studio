#!/usr/bin/env bash
# Körs en gång av cloud-init. Skapar .env med slumpade apphemligheter, startar tjänsterna
# och publicerar Paperclips engångslänk för att ta över styrelsen bakom lösenordsskyddet.
set -euo pipefail
cd /opt/studio/infra
IP=$(curl -fsS http://169.254.169.254/hetzner/v1/metadata/public-ipv4)
HOST="${IP//./-}.sslip.io"
if [ ! -f .env ]; then
  umask 077
  {
    echo "STUDIO_HOST=$HOST"
    echo "POSTGRES_PASSWORD=$(openssl rand -hex 24)"
    echo "BETTER_AUTH_SECRET=$(openssl rand -hex 32)"
    echo "PAPERCLIP_AGENT_JWT_SECRET=$(openssl rand -hex 32)"
    echo "PAPERCLIP_TOOL_ACTION_SIGNING_SECRET=$(openssl rand -hex 32)"
    echo "OPENROUTER_KEY_BUILDER=$(cat /etc/studio/builder.key)"
    echo "CADDY_AUTH_USER=$(cat /etc/studio/caddy.user)"
    echo "CADDY_AUTH_HASH='$(cat /etc/studio/caddy.hash)'"
  } > .env
fi
mkdir -p data/paperclip status && chown -R 1000:1000 data/paperclip
echo "starting $(date -Is)" > status/state.txt
docker compose pull -q
docker compose up -d
for i in $(seq 1 120); do
  url=$(docker compose logs paperclip 2>&1 | grep -oE 'https?://[^ ]*board-claim[^ ]*' | tail -1 || true)
  if [ -n "$url" ]; then echo "$url" > status/claim.txt; break; fi
  sleep 10
done
{ echo "up $(date -Is)"; docker compose ps --format '{{.Service}} {{.State}} {{.Health}}'; } > status/state.txt
docker compose logs --tail 200 paperclip > status/paperclip.log 2>&1 || true
