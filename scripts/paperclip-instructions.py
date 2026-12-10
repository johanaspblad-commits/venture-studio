#!/usr/bin/env python3
"""Skriver rollinstruktionerna i agents/*.md (plus _gemensamt.md) till varje agents AGENTS.md i Paperclip."""
import json, os, pathlib, subprocess, sys, urllib.error, urllib.request
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = os.environ.get("PAPERCLIP_URL", "https://91-107-210-160.sslip.io")
CID = os.environ.get("PAPERCLIP_COMPANY_ID", "9af3002d-ee4a-45d6-a959-c7cb726ad524")
TOKEN = subprocess.run(["op", "item", "get", "Paperclip board API key (Claude)", "--vault", "Studio Infra",
    "--fields", "credential", "--reveal"], check=True, capture_output=True, text=True).stdout.strip()
def api(method, path, body=None):
    req = urllib.request.Request(BASE + path, method=method, data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r: return json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e: sys.exit(f"{method} {path} -> {e.code}: {e.read().decode()[:600]}")
common = (ROOT / "agents/_gemensamt.md").read_text()
agents = api("GET", f"/api/companies/{CID}/agents")
agents = agents if isinstance(agents, list) else agents.get("agents", agents.get("data", []))
for a in agents:
    f = ROOT / "agents" / f"{a['name'].lower()}.md"
    if not f.exists(): continue
    cur = api("GET", f"/api/agents/{a['id']}/instructions-bundle/file?path=AGENTS.md")
    content = f.read_text() + common
    if cur.get("content") == content: print(a["name"], "oförändrad"); continue
    api("PUT", f"/api/agents/{a['id']}/instructions-bundle/file", {"path": "AGENTS.md", "content": content, "baseHash": cur.get("contentHash")})
    print(a["name"], "uppdaterad")
