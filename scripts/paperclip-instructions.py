#!/usr/bin/env python3
"""Skriver varje agents AGENTS.md i Paperclip: Tesen/Personalhandbok + roll + skills + teknik (från agents/)."""
import json, os, pathlib, subprocess, sys, urllib.error, urllib.request
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = os.environ.get("PAPERCLIP_URL", "https://studio.aspblad.site")
CID = os.environ.get("PAPERCLIP_COMPANY_ID", "55300b80-976b-45fa-a57c-2751483e1c39")
TOKEN = os.environ.get("PAPERCLIP_TOKEN") or subprocess.run(["op", "item", "get", "Paperclip board API key (Claude)", "--vault",
    "Studio Infra", "--fields", "credential", "--reveal"], check=True, capture_output=True, text=True).stdout.strip()
DIRS = {"CEO": "vd", "Strategist": "strateg", "Builder": "byggare", "Growth": "tillvaxt", "QA": "qa", "Controller": "controller"}
def api(method, path, body=None):
    req = urllib.request.Request(BASE + path, method=method, data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r: return json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e: sys.exit(f"{method} {path} -> {e.code}: {e.read().decode()[:600]}")
A = ROOT / "agents"
tesen = (A / "00-tesen-personalhandbok.md").read_text()
teknik = (A / "teknik.md").read_text()
agents = api("GET", f"/api/companies/{CID}/agents")
agents = agents if isinstance(agents, list) else agents.get("agents", agents.get("data", []))
for a in agents:
    d = DIRS.get(a["name"])
    if not d: continue
    parts = [tesen, "\n---\n\n", (A / d / "roll.md").read_text()]
    for f in sorted((A / d / "skills").glob("*.md")): parts += ["\n---\n\n", f.read_text()]
    content = "".join(parts) + teknik + f"\n\nDitt agent-id: {a['id']}. Företagets id: {CID}.\n"
    cur = api("GET", f"/api/agents/{a['id']}/instructions-bundle/file?path=AGENTS.md")
    if cur.get("content") == content: print(a["name"], "oförändrad"); continue
    api("PUT", f"/api/agents/{a['id']}/instructions-bundle/file", {"path": "AGENTS.md", "content": content, "baseHash": cur.get("contentHash")})
    print(a["name"], "uppdaterad", len(content), "tecken")
