#!/bin/sh
# Vakten: nödstopp, omstart och daglig kortkontroll. Körs i egen container, oberoende av agenterna.
# Hemligheter (PAPERCLIP_BOARD_KEY, CONTROLLER_AGENT_KEY, OPENROUTER_MANAGEMENT_KEY) läses från /state/vakt.env.
set -u
CID=55300b80-976b-45fa-a57c-2751483e1c39
CONTROLLER=6e28cd3b-0c71-4958-98ae-5b52a53cbac1
API=https://studio.aspblad.site
OR=https://openrouter.ai/api/v1
PC="postgres://studio:${POSTGRES_PASSWORD}@postgres:5432/paperclip"
VDB="postgres://studio:${POSTGRES_PASSWORD}@postgres:5432/venture"
S=/state; mkdir -p $S; touch $S/handled
log() { echo "$(date -u +%FT%TZ) $*" | tee -a $S/vakt.log >/dev/null; tail -n 40 $S/vakt.log > /status/vakt.txt 2>/dev/null; }
q() { psql "$PC" -tAq -c "$1"; }
vq() { psql "$VDB" -tAq -c "$1"; }
load() { [ -f $S/vakt.env ] && . $S/vakt.env; }
pc() { # metod sökväg [json]  med board-nyckel
  curl -s -o /tmp/pc.out -w '%{http_code}' -X "$1" -H "Authorization: Bearer ${PAPERCLIP_BOARD_KEY:-x}" -H 'Content-Type: application/json' "$API$2" ${3:+-d "$3"}; }
ask() { # vakt titel sammanfattning rekommendation  -> ny inkorgsfråga via Controllerns nyckel
  body=$(jq -n --arg v "$1" --arg t "$2" --arg s "$3" --arg r "$4" --arg a "$CONTROLLER" \
    '{type:"request_board_approval",requestedByAgentId:$a,payload:{vakt:$v,title:$t,summary:$s,recommendation:$r}}')
  c=$(curl -s -o /tmp/ask.out -w '%{http_code}' -X POST -H "Authorization: Bearer ${CONTROLLER_AGENT_KEY:-x}" \
    -H 'Content-Type: application/json' "$API/api/companies/$CID/approvals" -d "$body")
  [ "$c" -lt 300 ] || c=$(pc POST "/api/companies/$CID/approvals" "$body")
  log "fråga '$2' -> $c"; }
studio_keys() { curl -s -H "Authorization: Bearer $OPENROUTER_MANAGEMENT_KEY" $OR/keys |
  jq -r '.data[] | select((.name|startswith("studio-")) or .name=="AI Venture Studio") | .hash'; }
set_keys() { for h in $(studio_keys); do
  curl -s -o /dev/null -X PATCH -H "Authorization: Bearer $OPENROUTER_MANAGEMENT_KEY" -H 'Content-Type: application/json' \
    "$OR/keys/$h" -d "{\"disabled\":$1}"; done; log "AI-nycklar disabled=$1"; }

nodstopp() {
  log "NÖDSTOPP utlöst"
  set_keys true
  c=$(pc PATCH "/api/companies/$CID" '{"status":"paused"}')
  [ "$c" -lt 300 ] || q "UPDATE companies SET status='paused', pause_reason='manual', paused_at=now() WHERE id='$CID'"
  q "SELECT id FROM routines WHERE company_id='$CID' AND status='active'" > $S/routines_paused
  for r in $(cat $S/routines_paused); do c=$(pc PATCH "/api/routines/$r" '{"status":"paused"}'); [ "$c" -lt 300 ] || q "UPDATE routines SET status='paused' WHERE id='$r'"; done
  for a in $(q "SELECT id FROM agents WHERE company_id='$CID' AND status NOT IN ('paused','terminated')"); do pc POST "/api/agents/$a/pause" >/dev/null; done
  vq "INSERT INTO stop_event(kind,detail) VALUES ('nodstopp','{\"av\":\"johan\"}')"
  ask omstart "Starta studion igen?" "Allt är stoppat: agenter, rutiner och AI-nycklar. Inget kostar pengar nu." "Godkänn bara när du vill att allt ska starta igen."
}
omstart() {
  log "OMSTART"
  set_keys false
  c=$(pc PATCH "/api/companies/$CID" '{"status":"active"}')
  [ "$c" -lt 300 ] || q "UPDATE companies SET status='active', pause_reason=NULL, paused_at=NULL WHERE id='$CID'"
  for a in $(q "SELECT id FROM agents WHERE company_id='$CID' AND status='paused'"); do pc POST "/api/agents/$a/resume" >/dev/null; done
  for r in $(cat $S/routines_paused 2>/dev/null); do c=$(pc PATCH "/api/routines/$r" '{"status":"active"}'); [ "$c" -lt 300 ] || q "UPDATE routines SET status='active' WHERE id='$r'"; done
  vq "INSERT INTO stop_event(kind,detail) VALUES ('omstart','{\"av\":\"johan\"}')"
}
ensure_stop_button() {
  st=$(q "SELECT status FROM companies WHERE id='$CID'")
  [ "$st" = active ] || return 0
  n=$(q "SELECT count(*) FROM approvals WHERE company_id='$CID' AND status IN ('pending','revision_requested','resubmitted') AND payload->>'vakt'='nodstopp'")
  [ "$n" = 0 ] && ask nodstopp "NÖDSTOPP: stoppa allt" "Ligger alltid här. Godkänn bara om något går fel: då stoppas alla agenter, rutiner och AI-nycklar direkt. Inget startar igen förrän du godkänner omstart." "Låt ligga orörd så länge allt fungerar."
}
check_approvals() {
  q "SELECT id||' '||(payload->>'vakt') FROM approvals WHERE company_id='$CID' AND status='approved' AND payload->>'vakt' IN ('nodstopp','omstart') AND decided_at > now() - interval '7 days'" |
  while read id kind; do grep -q "$id" $S/handled && continue; echo "$id" >> $S/handled
    [ "$kind" = nodstopp ] && nodstopp; [ "$kind" = omstart ] && omstart; done
}
daily_charge_check() {
  today=$(date -u +%F); [ "$(cat $S/last_check 2>/dev/null)" = "$today" ] && return 0
  [ "$(date -u +%H%M)" -ge 0330 ] || return 0
  cr=$(curl -s -H "Authorization: Bearer $OPENROUTER_MANAGEMENT_KEY" $OR/credits)
  ks=$(curl -s -H "Authorization: Bearer $OPENROUTER_MANAGEMENT_KEY" $OR/keys | jq -c '[.data[]|{name,limit,usage,disabled}]')
  echo "$cr" | jq -e .data >/dev/null 2>&1 || { log "kortkontroll: kunde inte läsa OpenRouter"; return 0; }
  snap=$(jq -n --argjson c "$cr" --argjson k "$ks" '{credits:$c.data,keys:$k}')
  prev=$(vq "SELECT data FROM charge_snapshot WHERE source='openrouter' ORDER BY id DESC LIMIT 1")
  vq "INSERT INTO charge_snapshot(source,data) VALUES ('openrouter', \$\$${snap}\$\$::jsonb)"
  echo "$today" > $S/last_check
  if [ -n "$prev" ]; then
    p=$(echo "$prev" | jq '.credits.total_credits'); n=$(echo "$snap" | jq '.credits.total_credits')
    if [ "$(awk "BEGIN{print ($n>$p)}")" = 1 ]; then
      ask larm "LARM: nya AI-krediter köpta" "OpenRouter-kontots köpta krediter ökade från $p till $n USD sedan i går. Det betyder att ett kort har debiterats. Kontot delas med andra projekt, så köpet kan vara ditt eget." "Godkänn om du känner igen köpet. Annars: godkänn NÖDSTOPP och säg till."
    fi
    pl=$(echo "$prev" | jq -c '[.keys[]|{name,limit}]|sort_by(.name)'); nl=$(echo "$snap" | jq -c '[.keys[]|{name,limit}]|sort_by(.name)')
    [ "$pl" = "$nl" ] || ask larm "LARM: AI-nycklarnas tak har ändrats" "Taken eller nycklarna på OpenRouter-kontot har ändrats sedan i går. Före: $pl. Nu: $nl." "Godkänn om du känner igen ändringen. Annars: godkänn NÖDSTOPP."
  fi
  log "kortkontroll klar: $(echo "$snap" | jq -c .credits)"
}
log "vakten startar"
while true; do
  load
  if [ -n "${OPENROUTER_MANAGEMENT_KEY:-}" ]; then
    check_approvals; ensure_stop_button; daily_charge_check
  else log "saknar hemligheter (vakt.env)"; sleep 270; fi
  sleep 30
done
