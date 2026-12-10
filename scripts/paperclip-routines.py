#!/usr/bin/env python3
"""Skapar projektet "Studio drift" och de två schemalagda rutinerna (idempotent per titel)."""
import json, os, subprocess, sys, urllib.error, urllib.request
BASE = os.environ.get("PAPERCLIP_URL", "https://studio.aspblad.site")
CID = os.environ.get("PAPERCLIP_COMPANY_ID", "55300b80-976b-45fa-a57c-2751483e1c39")
TOKEN = subprocess.run(["op", "item", "get", "Paperclip board API key (Claude)", "--vault", "Studio Infra",
    "--fields", "credential", "--reveal"], check=True, capture_output=True, text=True).stdout.strip()
def api(method, path, body=None):
    req = urllib.request.Request(BASE + path, method=method, data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r: return json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e: sys.exit(f"{method} {path} -> {e.code}: {e.read().decode()[:600]}")
lst = lambda r, k: r if isinstance(r, list) else r.get(k, r.get("data", []))
agents = {a["name"]: a["id"] for a in lst(api("GET", f"/api/companies/{CID}/agents"), "agents")}
projects = lst(api("GET", f"/api/companies/{CID}/projects"), "projects")
proj = next((p for p in projects if p.get("name") == "Studio drift"), None) or api("POST", f"/api/companies/{CID}/projects",
    {"name": "Studio drift", "description": "Studions egen drift: lägesbild, kostnader och underhåll."})
proj = proj.get("project", proj)
routines = lst(api("GET", f"/api/companies/{CID}/routines"), "routines")
WANT = [
    ("Daglig kostnadsavstämning", "Controller", "0 7 * * *", "Följ instruktionen 'Daglig kostnadsavstämning' i dina rollinstruktioner."),
    ("Daglig lägesbild", "CEO", "30 7 * * *", "Följ instruktionen 'Daglig lägesbild' i dina rollinstruktioner."),
]
for title, agent, cron, desc in WANT:
    r = next((x for x in routines if x.get("title") == title), None)
    if not r:
        r = api("POST", f"/api/companies/{CID}/routines", {"title": title, "description": desc, "assigneeAgentId": agents[agent],
            "projectId": proj["id"], "priority": "low", "status": "active", "concurrencyPolicy": "skip_if_active", "catchUpPolicy": "skip_missed"})
        r = r.get("routine", r)
        api("POST", f"/api/routines/{r['id']}/triggers", {"kind": "schedule", "cronExpression": cron, "timezone": "Europe/Stockholm"})
        api("POST", f"/api/routines/{r['id']}/triggers", {"kind": "api"})
    print(title, r["id"])
print(json.dumps({"projectId": proj["id"]}))
