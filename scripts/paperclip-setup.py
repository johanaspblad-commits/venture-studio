#!/usr/bin/env python3
"""Skapar företaget och de sex pilotagenterna i Paperclip via API (idempotent per namn).
Nycklar hämtas från 1Password och lagras som krypterade företagshemligheter i Paperclip.
Agenterna startar med heartbeat AV: de arbetar bara när de får en uppgift eller väcks."""
import json, os, subprocess, sys, urllib.error, urllib.request

BASE = os.environ.get("PAPERCLIP_URL", "https://studio.aspblad.site")
VAULT = "Studio Infra"

def op(*a):
    return subprocess.run(["op", *a], check=True, capture_output=True, text=True).stdout.strip()

TOKEN = op("item", "get", "Paperclip board API key (Claude)", "--vault", VAULT, "--fields", "credential", "--reveal")

def api(method, path, body=None):
    req = urllib.request.Request(BASE + path, method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r:
            t = r.read()
            return json.loads(t) if t else None
    except urllib.error.HTTPError as e:
        sys.exit(f"{method} {path} -> {e.code}: {e.read().decode()[:800]}")

COMPANY = "AI Venture Studio"
# Anthropics egna modell-id: OpenRouter tar emot dem, och Claude Code räknar då rätt kostnad
# (med "anthropic/..." gissade Claude Code ett för högt pris, så Paperclips budgetstopp slog till för tidigt).
SONNET, HAIKU = "claude-sonnet-5-5", "claude-haiku-5-5"
# Modellplan (Johans ja 2026-12-12): Haiku är ca 20 gånger billigare än Sonnet.
# Strategen tänker med Sonnet men låter medhjälpare (underagenter) på Haiku läsa webbsidor.
# VD:n samordnar med Haiku och låter en medhjälpare på Sonnet skriva beslutsrapporter.
SUBAGENT = {"Strategist": HAIKU, "CEO": SONNET}
MAX_TURNS = {"Builder": 60, "Strategist": 20, "CEO": 20}
# namn, roll, titel, modell, månadstak USD (= OpenRouter-nyckelns tak), förmågor
AGENTS = [
    ("CEO", "ceo", "VD och Johans enda samtalspartner", HAIKU, 6,
     "Leder studion, prioriterar, delegerar, sammanfattar läget och samlar alla beslut som kräver Johan i godkännandekön."),
    ("Strategist", "researcher", "Strateg: idéer, marknad och validering", SONNET, 6,
     "Hittar och validerar affärsidéer, marknads- och konkurrentanalys, investeringsunderlag."),
    ("Builder", "engineer", "Byggare: produkt och kod", SONNET, 25,
     "Bygger och driftsätter produkten med Claude Code. Små, testade steg."),
    ("Growth", "cmo", "Tillväxt: lansering och marknadsföring", HAIKU, 4,
     "Positionering, landningssidor, texter, kanaler och lanseringsplan."),
    ("QA", "qa", "Kvalitetsgranskare", HAIKU, 2,
     "Granskar leveranser mot kvalitetsgrindarna innan något går till Johan eller lanseras."),
    ("Controller", "cfo", "Controller: budget och uppföljning", HAIKU, 1,
     "Följer kostnader mot budget, varnar tidigt och sammanställer veckorapport."),
]

companies = api("GET", "/api/companies") or []
companies = companies if isinstance(companies, list) else companies.get("companies", companies.get("data", []))
company = next((c for c in companies if c.get("name") == COMPANY), None)
if not company:
    company = api("POST", "/api/companies", {"name": COMPANY,
        "description": "Autonom AI-studio som hittar, bygger, lanserar och driver digitala verksamheter. Johan är ägare och godkänner strategi och kostnader."})
cid = company["id"]
api("PATCH", f"/api/companies/{cid}", {"budgetMonthlyCents": sum(a[4] for a in AGENTS) * 100})

secrets = api("GET", f"/api/companies/{cid}/secrets") or []
secrets = secrets if isinstance(secrets, list) else secrets.get("secrets", secrets.get("data", []))
existing = {a["name"]: a for a in (lambda r: r if isinstance(r, list) else r.get("agents", r.get("data", [])))(api("GET", f"/api/companies/{cid}/agents") or [])}

ids = {}
for name, role, title, model, usd, caps in AGENTS:
    sname = f"openrouter-{name.lower()}"
    sec = next((s for s in secrets if s.get("name") == sname), None)
    if not sec:
        val = op("item", "get", f"OpenRouter {name.lower()}", "--vault", VAULT, "--fields", "credential", "--reveal")
        sec = api("POST", f"/api/companies/{cid}/secrets", {"name": sname, "value": val})
    body = {
        "name": name, "role": role, "title": title, "capabilities": caps,
        "adapterType": "claude_local",
        "adapterConfig": {
            "engine": "cli",  # ACP-motorns inloggningsprob hänger på servern; CLI-vägen klarar hello-proben via OpenRouter
            "cwd": f"/paperclip/workspaces/{name.lower()}",
            "model": model,
            "maxTurnsPerRun": MAX_TURNS.get(name, 30),
            "timeoutSec": 1800,
            "env": {
                "ANTHROPIC_BASE_URL": "https://openrouter.ai/api",
                # Som API-nyckel (inte AUTH_TOKEN) så att Paperclip räknar körningarna som API-kostnad
                # och dess budgetstopp fungerar. OpenRouter accepterar x-api-key.
                "ANTHROPIC_API_KEY": {"type": "secret_ref", "secretId": sec["id"], "version": "latest"},
                # Alias "sonnet"/"haiku" och bakgrundsjobb pekar på rätt id (inte "anthropic/...", som felprissätts).
                "ANTHROPIC_DEFAULT_SONNET_MODEL": SONNET,
                "ANTHROPIC_DEFAULT_HAIKU_MODEL": HAIKU,
                **({"CLAUDE_CODE_SUBAGENT_MODEL": SUBAGENT[name], "CLAUDE_CODE_SUBAGENT_MODEL_FORCE": "1"} if name in SUBAGENT else {}),
            },
        },
        "runtimeConfig": {"heartbeat": {"enabled": False, "wakeOnDemand": True, "maxConcurrentRuns": 1}},
        "budgetMonthlyCents": usd * 100,
    }
    if name != "CEO":
        body["reportsTo"] = ids["CEO"]
    if name in existing:
        # Sänk aldrig en budget som Johan har höjt via godkännande.
        body["budgetMonthlyCents"] = max(body["budgetMonthlyCents"], existing[name].get("budgetMonthlyCents") or 0)
        a = api("PATCH", f"/api/agents/{existing[name]['id']}", {k: v for k, v in body.items() if k != "adapterType"})
    else:
        a = api("POST", f"/api/companies/{cid}/agents", body)
    a = a.get("agent", a)
    ids[name] = a["id"]
    print(f"{name}: {a.get('status')} modell={model} tak={usd} USD/mån")
print(json.dumps({"companyId": cid, "agents": ids}))
