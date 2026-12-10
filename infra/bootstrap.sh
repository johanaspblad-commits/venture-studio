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
echo "pulling $(date -Is)" > status/state.txt
docker compose pull -q
docker compose up -d
status() { { echo "$1 $(date -Is)"; docker compose ps --format '{{.Service}} {{.State}} {{.Health}}'; } > status/state.txt; }
status starting
for i in $(seq 1 60); do
  if docker compose exec -T paperclip node -e "fetch('http://127.0.0.1:3100/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"; then break; fi
  sleep 10
done
# Engångsinbjudan för första administratören (authenticated/public kräver CLI-vägen).
out=$(docker compose exec -T paperclip bash -lc 'timeout 120s npx --yes paperclipai@latest auth bootstrap-ceo --data-dir "$PAPERCLIP_HOME" --base-url "$PAPERCLIP_PUBLIC_URL"' 2>&1 || true)
echo "$out" > status/bootstrap-ceo.log
url=$(echo "$out" | grep -oE 'https?://[^[:space:]]*/invite/pcp_bootstrap_[[:alnum:]]*' | tail -1 || true)
[ -n "$url" ] && echo "$url" > status/claim.txt
status up
docker compose logs --tail 200 paperclip > status/paperclip.log 2>&1 || true
