#!/usr/bin/env bash
# Körs var 5:e minut av systemd (studio-update.timer). Hämtar main från GitHub med en läs-nyckel
# och startar om tjänsterna om infra eller venture-modulen ändrats. Data och .env rörs aldrig.
set -euo pipefail
SRC=/opt/studio-src
export GIT_SSH_COMMAND="ssh -i /etc/studio/deploy_key -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
if [ ! -d "$SRC/.git" ]; then
  git clone -q --depth 1 git@github.com:johanaspblad-commits/venture-studio.git "$SRC"
else
  git -C "$SRC" fetch -q --depth 1 origin main
  [ "$(git -C "$SRC" rev-parse HEAD)" = "$(git -C "$SRC" rev-parse origin/main)" ] && [ -f /opt/studio/.deployed ] && exit 0
  git -C "$SRC" reset -q --hard origin/main
fi
rsync -a --exclude data --exclude .env --exclude status "$SRC/infra/" /opt/studio/infra/
rsync -a "$SRC/venture-module/" /opt/studio/venture-module/
chmod +x /opt/studio/infra/*.sh
cd /opt/studio/infra && docker compose up -d --remove-orphans
git -C "$SRC" rev-parse HEAD > /opt/studio/.deployed
echo "deployed $(cat /opt/studio/.deployed) $(date -Is)" > /opt/studio/infra/status/deploy.txt
