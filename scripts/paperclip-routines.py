#!/usr/bin/env python3
"""Rutinerna för MVP:n (idempotent). Byter namn på gamla rutiner och sätter rätt schema."""
import json, os, subprocess, sys, urllib.error, urllib.request
BASE = os.environ.get("PAPERCLIP_URL", "https://studio.aspblad.site")
CID = os.environ.get("PAPERCLIP_COMPANY_ID", "55300b80-976b-45fa-a57c-2751483e1c39")
TOKEN = os.environ.get("PAPERCLIP_TOKEN") or subprocess.run(["op", "item", "get", "Paperclip board API key (Claude)", "--vault",
    "Studio Infra", "--fields", "credential", "--reveal"], check=True, capture_output=True, text=True).stdout.strip()
def api(method, path, body=None):
    req = urllib.request.Request(BASE + path, method=method, data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r: return json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e: sys.exit(f"{method} {path} -> {e.code}: {e.read().decode()[:600]}")
lst = lambda r, k: r if isinstance(r, list) else r.get(k, r.get("data", []))
agents = {a["name"]: a["id"] for a in lst(api("GET", f"/api/companies/{CID}/agents"), "agents")}
proj = next(p for p in lst(api("GET", f"/api/companies/{CID}/projects"), "projects") if p.get("name") == "Studio drift")
routines = lst(api("GET", f"/api/companies/{CID}/routines"), "routines")
# (titel, gamla titlar, agent, cron Europe/Stockholm, beskrivning)
WANT = [
    ("Nattlig genomgång", ["Daglig lägesbild"], "CEO", "30 5 * * *",
     "Följ din skill Nattlig genomgång. Kort lägesbild i event (daily_brief). Kort i Johans inkorg bara om något behöver honom."),
    ("Veckosummering", [], "CEO", "0 18 * * 0",
     "Följ din skill Nattlig genomgång, avsnittet Veckosummering. Lägg summeringen som ett kort i Johans inkorg (kind veckosummering)."),
    ("Daglig kortkontroll", ["Daglig kostnadsavstämning"], "Controller", "0 6 * * *",
     "Följ dina skills Daglig kortkontroll och Tak och varningar. Jämför vaktens charge_snapshot och alla kostnader med approved_spend. Avvikelse = larmkort i Johans inkorg."),
    ("Daglig idéjakt", ["Veckans idéjakt"], "Strategist", "0 6 * * *",
     "Följ dina skills Idéjakt och Granskning (grinden) för EN kategori per körning, i tur och ordning (den som längst inte genomsökts, se idébanken). Spara i idébanken. Idéer som klarar grinden får fem röster enligt Granskning (högst två per vecka) och lämnas sedan till VD:n som en uppgift med testförslag enligt Testdesign. Inga poäng."),
]
for title, old, agent, cron, desc in WANT:
    r = next((x for x in routines if x.get("title") in [title] + old), None)
    if r:
        d = api("GET", f"/api/routines/{r['id']}"); d = d.get("routine", d)
        api("PATCH", f"/api/routines/{r['id']}", {"title": title, "description": desc, "baseRevisionId": d.get("latestRevisionId")})
        for t in d.get("triggers") or []:
            if t["kind"] == "schedule" and t.get("cronExpression") != cron:
                api("PATCH", f"/api/routine-triggers/{t['id']}", {"cronExpression": cron, "timezone": "Europe/Stockholm"})
    else:
        r = api("POST", f"/api/companies/{CID}/routines", {"title": title, "description": desc, "assigneeAgentId": agents[agent],
            "projectId": proj["id"], "priority": "low", "status": "active", "concurrencyPolicy": "skip_if_active", "catchUpPolicy": "skip_missed"})
        r = r.get("routine", r)
        api("POST", f"/api/routines/{r['id']}/triggers", {"kind": "schedule", "cronExpression": cron, "timezone": "Europe/Stockholm"})
        api("POST", f"/api/routines/{r['id']}/triggers", {"kind": "api"})
    print(title, r["id"])
