#!/usr/bin/env python3
"""Render os-rustpbx OPNsense templates with mock model data and validate the
resulting TOML. Mirrors the configd template engine (Jinja2 + helpers)."""
import json, sys, tomllib
from jinja2 import Environment, FileSystemLoader, StrictUndefined

TPL_DIR = "src/opnsense/service/templates/OPNsense/Rustpbx"

def get_by_path(d, dotted):
    cur = d
    for part in dotted.split('.'):
        cur = cur[part]
    return cur

class Helpers:
    def __init__(self, root):
        self.root = root
    def exists(self, dotted):
        try:
            get_by_path(self.root, dotted); return True
        except Exception:
            return False
    def toList(self, dotted):
        try:
            v = get_by_path(self.root, dotted)
            return v if isinstance(v, list) else []
        except Exception:
            return []

def general(overrides=None):
    g = {
        "enabled": "1", "http_addr": "0.0.0.0:8080", "log_level": "info",
        "database_url": "sqlite:///var/db/rustpbx/rustpbx.sqlite3",
        "proxy_addr": "0.0.0.0", "udp_port": 5060, "tcp_port": 5060,
        "tls_port": 5061, "ssl_certificate": "/usr/local/etc/rustpbx/certs/fullchain.pem",
        "ssl_private_key": "/usr/local/etc/rustpbx/certs/privkey.pem", "ws_port": 8089,
        "external_ip": "203.0.113.10",
        "rtp_start_port": 12000, "rtp_end_port": 42000,
        "webrtc_start_port": 30000, "webrtc_end_port": 40000,
        "console_allow_registration": "0", "console_secure_cookie": "1",
        "console_session_secret": "abcd1234",
        "console_admin_user": "", "console_admin_password": "",
        "ami_allows": "127.0.0.1,10.0.0.0/8", "ua_block_scanners": "1",
        "ua_white_list": "", "ua_black_list": "",
        "acl_allow": "", "acl_deny": "",
        "comfort_noise": "1",
        "sipflow_enabled": "0", "sipflow_root": "/var/db/rustpbx/sipflow",
        "recording_enabled": "1", "recording_auto_start": "1",
        "recording_path": "/var/db/rustpbx/recordings",
        "recording_directions": "inbound,outbound",
    }
    if overrides:
        g.update(overrides)
    return g

def context(general_data, extensions, trunks, routes):
    ctx = {
        "OPNsense": {"rustpbx": {
            "general": general_data,
            "extensions": {"extension": extensions},
            "trunks": {"trunk": trunks},
            "routes": {"route": routes},
        }},
    }
    ctx["helpers"] = Helpers(ctx)
    return ctx

EX = [{"enabled": "1", "username": "1001", "password": "s3cret!", "display_name": "Alice",
       "realm": "", "allow_guest_calls": "0"},
      {"enabled": "0", "username": "1002", "password": "x4pass", "display_name": "",
       "realm": "pbx.local", "allow_guest_calls": "1"}]
TR = [{"enabled": "1", "name": "provider_a", "dest": "sip:sip.provider.com:5060",
       "backup_dest": "sip:backup.provider.com", "username": "myuser", "password": "tkpass",
       "max_calls": 50, "direction": "bidirectional", "inbound_hosts": "203.0.113.50,203.0.113.51"},
      {"enabled": "1", "name": "provider_b", "dest": "sip:other.com:5060", "backup_dest": "",
       "username": "", "password": "", "max_calls": 10, "direction": "inbound", "inbound_hosts": ""}]
RO = [{"enabled": "1", "name": "Outbound US", "priority": 10,
       "match_pattern": "^1[2-9][0-9]{9}$", "dest_trunk": "provider_a", "select": "sequential"}]

env = Environment(loader=FileSystemLoader(TPL_DIR), undefined=StrictUndefined,
                  keep_trailing_newline=True)

def render(name, ctx):
    out = env.get_template(name).render(ctx)
    out = "\n".join(l for l in out.split("\n"))  # keep structure
    return out

def parse_toml(tag, text):
    data = tomllib.loads(text)
    print(f"[{tag}] TOML valid; proxy={('proxy' in data)}, recording={('recording' in data)}")
    return data

# Case 1: full config (all grids populated)
ctx = context(general(), EX, TR, RO)
c1 = parse_toml("full", render("config.toml", ctx))
p = c1["proxy"]
assert p["udp_port"] == 5060 and p["tcp_port"] == 5060 and p["tls_port"] == 5061
assert p["ws_port"] == 8089 and p["ua_block_scanners"] is True
assert p["trunks"]["provider_a"]["dest"] == "sip:sip.provider.com:5060"
assert p["trunks"]["provider_a"]["username"] == "myuser"
assert p["trunks"]["provider_a"]["inbound_hosts"] == ["203.0.113.50", "203.0.113.51"]
assert "username" not in p["trunks"]["provider_b"]  # empty auth omitted
ub = p["user_backends"][0]
assert ub["type"] == "memory"
assert ub["users"] == [{"username": "1001", "password": "s3cret!", "display_name": "Alice"}]
r0 = p["routes"][0]
assert r0["name"] == "Outbound US" and r0["match"]["to.user"] == "^1[2-9][0-9]{9}$"
# action fields follow the [proxy.routes.match] table exactly as rustpbx docs show
assert r0["match"]["action"] == "forward" and r0["match"]["dest"] == "provider_a"
assert r0["match"]["select"] == "sequential"
assert c1["recording"]["enabled"] is True
assert c1["console"]["allow_registration"] is False and c1["console"]["secure_cookie"] is True
assert c1["console"]["session_secret"] == "abcd1234"
assert c1["ami"]["allows"] == ["127.0.0.1", "10.0.0.0/8"]
assert c1["ssl_certificate"] == "/usr/local/etc/rustpbx/certs/fullchain.pem"
assert c1["external_ip"] == "203.0.113.10"
print("[full] assertions passed")

# Case 2: minimal — TLS/WS off, no grids, no optional values
ctx2 = context(general({
    "tcp_port": 0, "tls_port": 0, "ws_port": 0, "ssl_certificate": "", "ssl_private_key": "",
    "external_ip": "", "console_session_secret": "", "recording_enabled": "0",
}), [], [], [])
c2 = parse_toml("minimal", render("config.toml", ctx2))
assert "user_backends" not in c2["proxy"]
assert "routes" not in c2["proxy"]
assert "trunks" not in c2["proxy"]
assert c2["proxy"]["tls_port"] if False else True
assert "tls_port" not in c2["proxy"] and "ws_port" not in c2["proxy"] and "tcp_port" not in c2["proxy"]
assert "ssl_certificate" not in c2
assert "external_ip" not in c2
assert c2["recording"]["enabled"] is False
assert c2["ami"]["allows"] == ["127.0.0.1", "10.0.0.0/8"]  # default value carried through
print("[minimal] assertions passed")

# Case 3: UDP disabled only (udp_port=0, tcp on) — udp keys omitted
ctx3 = context(general({"udp_port": 0}), EX, TR, RO)
c3 = parse_toml("no-udp", render("config.toml", ctx3))
assert "udp_port" not in c3["proxy"] and c3["proxy"]["tcp_port"] == 5060
print("[no-udp] assertions passed")

# Case 4: security extras — ACL rules, UA lists, sipflow capture
ctx4 = context(general({
    "acl_deny": "203.0.113.0/24, 198.51.100.7/32", "acl_allow": "192.168.1.0/24,10.0.0.0/8",
    "ua_black_list": "superphone,my-sip-tool", "ua_white_list": "",
    "sipflow_enabled": "1",
}), EX, TR, RO)
c4 = parse_toml("security-extras", render("config.toml", ctx4))
assert c4["proxy"]["acl_rules"] == ["deny 203.0.113.0/24", "deny 198.51.100.7/32",
                                     "allow 192.168.1.0/24", "allow 10.0.0.0/8"]
assert c4["proxy"]["ua_black_list"] == ["superphone", "my-sip-tool"]
assert "ua_white_list" not in c4["proxy"]
assert c4["sipflow"]["root"] == "/var/db/rustpbx/sipflow" and c4["sipflow"]["engine"] == "sqlite"
assert c4["proxy"]["user_backends"][0]["users"][0] == {
    "username": "1001", "password": "s3cret!", "display_name": "Alice"}
assert c4["graceful_shutdown"]["drain_timeout_secs"] == 15
print("[security-extras] assertions passed")

# rc.conf.d rendering
rc1 = render("rc.conf.d", ctx)
assert 'rustpbx_enable="YES"' in rc1.replace("\n", "")
rc2 = render("rc.conf.d", context(general({"enabled": "0"}), [], [], []))
assert 'rustpbx_enable="NO"' in rc2.replace("\n", "")
print("[rc.conf.d] enabled/disabled render OK")

print("\nALL TEMPLATE TESTS PASSED")
