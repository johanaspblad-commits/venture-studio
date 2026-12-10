#!/usr/bin/env bash
# Skapar en OpenRouter-nyckel per pilotagent med månadstak (USD).
# Kräver OPENROUTER_MANAGEMENT_KEY. Nycklarna skrivs direkt till 1Password ("Studio Infra"), aldrig till skärmen.
set -euo pipefail
: "${OPENROUTER_MANAGEMENT_KEY:?saknas}"
VAULT="${VAULT:-Studio Infra}"
# agent:månadstak_usd  (summa 44 USD/mån ≈ 2 300 kr på 5 mån, budgetposterna AI)
AGENTS=("builder:25" "ceo:6" "strategist:6" "growth:4" "qa:2" "controller:1")
for entry in "${AGENTS[@]}"; do
  name="${entry%%:*}"; limit="${entry##*:}"
  key=$(curl -fsS -X POST https://openrouter.ai/api/v1/keys \
    -H "Authorization: Bearer $OPENROUTER_MANAGEMENT_KEY" -H "Content-Type: application/json" \
    -d "{\"name\":\"studio-${name}\",\"limit\":${limit},\"limit_reset\":\"monthly\"}" | jq -r '.key')
  op item create --vault "$VAULT" --category "API Credential" --title "OpenRouter ${name}" \
    "credential[password]=${key}" "limit_usd_month[text]=${limit}" >/dev/null
  echo "Skapade nyckel för ${name} (tak ${limit} USD/mån)"
done
