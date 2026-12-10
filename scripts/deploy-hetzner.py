#!/usr/bin/env python3
"""Skapar studioservern hos Hetzner (CX23, hel1; LOCATION=fsn1 om hel1 är fullt) med cloud-init.
Hemligheter hämtas från 1Password ("Studio Infra") och skickas bara till servern via user_data.
PRIMARY_IP_ID återanvänder en befintlig IPv4 (samma adress efter ombyggnad).
Kräver HCLOUD_TOKEN, OP_SERVICE_ACCOUNT_TOKEN och op CLI."""
import json, os, pathlib, subprocess, sys, urllib.error, urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
VAULT = "Studio Infra"
NAME = os.environ.get("SERVER_NAME", "studio-1")

def op(*args):
    return subprocess.run(["op", *args], check=True, capture_output=True, text=True).stdout.strip()

def api(method, path, body=None):
    req = urllib.request.Request("https://api.hetzner.cloud/v1" + path, method=method,
        data=json.dumps(body).encode() if body else None,
        headers={"Authorization": "Bearer " + os.environ["HCLOUD_TOKEN"], "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        sys.exit(f"Hetzner {e.code}: {e.read().decode()[:500]}")

def file_entry(path, content, perm="0644"):
    return {"path": path, "permissions": perm, "content": content}

pub = op("item", "get", "Studio server SSH", "--vault", VAULT, "--fields", "public_key")
dk_id = json.loads(op("item", "get", "Studio deploy key (GitHub read)", "--vault", VAULT, "--format", "json"))["id"]
deploy_key = op("read", f"op://{VAULT}/{dk_id}/private key?ssh-format=openssh")
host = os.environ.get("STUDIO_HOST", "")  # t.ex. studio.exempel.se; tomt = <ip>.sslip.io
caddy_hash = pathlib.Path(sys.argv[1]).read_text().strip()  # bcrypt-hash av dashboard-lösenordet
caddy_user = op("item", "get", "Studio dashboard (Caddy)", "--vault", VAULT, "--fields", "username")

files = [
    file_entry("/opt/studio/infra/docker-compose.yml", (ROOT/"infra/docker-compose.yml").read_text()),
    file_entry("/opt/studio/infra/Caddyfile", (ROOT/"infra/Caddyfile").read_text()),
    file_entry("/opt/studio/infra/initdb/10-venture-db.sql", (ROOT/"infra/initdb/10-venture-db.sql").read_text()),
    file_entry("/opt/studio/infra/bootstrap.sh", (ROOT/"infra/bootstrap.sh").read_text(), "0755"),
    file_entry("/opt/studio/venture-module/schema.sql", (ROOT/"venture-module/schema.sql").read_text()),
    file_entry("/opt/studio/infra/update.sh", (ROOT/"infra/update.sh").read_text(), "0755"),
    file_entry("/etc/studio/deploy_key", deploy_key.strip() + "\n", "0600"),
    file_entry("/etc/systemd/system/studio-update.service",
        "[Unit]\nDescription=Studio: hamta och starta senaste versionen\n[Service]\nType=oneshot\nExecStart=/opt/studio/infra/update.sh\n"),
    file_entry("/etc/systemd/system/studio-update.timer",
        "[Unit]\nDescription=Studio: uppdatering var 5:e minut\n[Timer]\nOnBootSec=10min\nOnUnitActiveSec=5min\n[Install]\nWantedBy=timers.target\n"),
] + ([file_entry("/etc/studio/host", host)] if host else []) + [
    file_entry("/etc/studio/caddy.hash", caddy_hash, "0600"),
    file_entry("/etc/studio/caddy.user", caddy_user, "0600"),
]
cloud = {
    "package_update": True, "package_upgrade": True,
    "packages": ["docker.io", "docker-compose-v2", "ufw", "unattended-upgrades", "fail2ban", "git", "rsync"],
    "users": [{"name": "studio", "groups": ["docker", "sudo"], "shell": "/bin/bash",
               "sudo": "ALL=(ALL) NOPASSWD:ALL", "ssh_authorized_keys": [pub]}],
    "ssh_pwauth": False, "disable_root": True,
    "write_files": files,
    "runcmd": [
        "ufw default deny incoming", "ufw allow 22/tcp", "ufw allow 80/tcp", "ufw allow 443/tcp",
        "ufw --force enable", "systemctl enable --now docker fail2ban",
        "bash /opt/studio/infra/bootstrap.sh > /var/log/studio-bootstrap.log 2>&1",
        "systemctl daemon-reload", "systemctl enable --now studio-update.timer",
    ],
}
user_data = "#cloud-config\n" + json.dumps(cloud)  # JSON är giltig YAML

keys = api("GET", "/ssh_keys?name=studio-server")["ssh_keys"]
key_id = keys[0]["id"] if keys else api("POST", "/ssh_keys", {"name": "studio-server", "public_key": pub})["ssh_key"]["id"]
# Beständig volym (10 GB) som överlever ombyggnad av servern.
loc = os.environ.get("LOCATION", "hel1")
vols = api("GET", "/volumes?name=studio-data")["volumes"]
vol_id = vols[0]["id"] if vols else api("POST", "/volumes", {"name": "studio-data", "size": 10, "location": loc,
    "format": "ext4", "labels": {"project": "venture-studio"}})["volume"]["id"]
res = api("POST", "/servers", {"volumes": [vol_id], "automount": True, "name": NAME, "server_type": "cx23", "location": loc, "image": "ubuntu-24.04",
    "ssh_keys": [key_id], "user_data": user_data, "labels": {"project": "venture-studio"},
    "public_net": {"enable_ipv4": True, "enable_ipv6": True,
                   **({"ipv4": int(os.environ["PRIMARY_IP_ID"])} if os.environ.get("PRIMARY_IP_ID") else {})}})
s = res["server"]
print(json.dumps({"id": s["id"], "ip": s["public_net"]["ipv4"]["ip"], "status": s["status"]}))
