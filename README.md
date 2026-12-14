# os-rustpbx — RustPBX for OPNsense

An [OPNsense](https://opnsense.org) plugin that runs
[RustPBX](https://github.com/restsend/rustpbx) — a lightweight SIP PBX
written in Rust — as a managed firewall service. Register clients (SIP
UDP/TCP/TLS and WebRTC over WebSocket), manage extensions, SIP trunks and
dial routes from the OPNsense GUI, and record calls — all without a
separate server.

Package name: `os-rustpbx` (plugin directory `net/rustpbx` inside
[opnsense/plugins](https://github.com/opnsense/plugins)).

![CI](https://github.com/hongkongkiwi-home/opnsense-os-rustpbx/actions/workflows/ci.yml/badge.svg)

## Features

- **Service lifecycle**: start / stop / restart / status / log viewer in the
  GUI; rc.d service with pidfile, safe reconfigures.
- **Transports**: SIP over UDP, TCP, TLS/SIPS (`ssl_certificate` /
  `ssl_private_key`), and WebSocket for WebRTC clients — each independently
  toggleable.
- **Extensions tab**: static `memory` user backend generated into
  `config.toml` (username, digest password, display name, realm,
  registrationless-calling flag, enable toggle).
- **Trunks tab**: provider gateways (dest, failover dest, auth, max calls,
  direction, inbound host allow-list).
- **Routes tab**: dial-pattern routing (`to.user` regex → trunk, priority
  ordered), matching rustpbx's documented route file format.
- **Recording**: local WAV recording with direction filter and auto-start.
- **Signaling capture**: optional sipflow SQLite capture.
- **SIP ACLs**: allow/deny CIDR rules and User-Agent white/blacklists
  alongside the built-in scanner blocking.
- **Console**: sign-up policy, secure cookie, stable session secret, admin
  account bootstrap; AMI network allow-list.
- **Config validation**: Apply runs `rustpbx check-config` and refuses to
  boot on invalid config; missing-binary state is shown in the GUI.
- **Firewall integration**: tagged pass rules synced on Apply (ports + media
  ranges), pruned when disabled.
- **Active calls**: live AMI `/calls` view; installed version shown in the GUI.
- Generated files: `/usr/local/etc/rustpbx/config.toml` (mode 0600),
  `/etc/rc.conf.d/rustpbx`, `/usr/local/etc/rc.d/rustpbx`.

## Install

### 1. The rustpbx binary

The plugin does not ship the binary (it is not a FreeBSD port yet). Easiest:
download the CI-built FreeBSD binary from this repo's releases (or the
Actions artifacts):

```sh
# on the firewall, as root
fetch -o - https://raw.githubusercontent.com/hongkongkiwi-home/opnsense-os-rustpbx/main/install-binary.sh | sh -
```

or build it yourself on FreeBSD 14.x (VM, jail, CI runner):

```sh
git clone --depth 1 --branch 0.5.2 --recurse-submodules https://github.com/restsend/rustpbx
cd rustpbx && cargo build --release
scp target/release/rustpbx root@<firewall>:/usr/local/bin/rustpbx && chmod +x /usr/local/bin/rustpbx
```

### 2. The plugin package

Grab `os-rustpbx-*.pkg` from a release / CI artifact and `pkg add` it, or
build locally:

```sh
./build.sh   # clones opnsense/plugins, drops net/rustpbx in, runs make package
```

### 3. Configure

1. **Services → RustPBX → General**: enable, set transports, **Apply**. Apply
   runs `rustpbx check-config` first — a broken config is reported and the
   service is left stopped instead of crash-looping.
2. **Extensions / Trunks / Routes** tabs: add entries, then **Apply** again
   (grid changes need a service reload to take effect).
3. Point a client (e.g. Linphone) at `<firewall>:5060` UDP with an extension
   you created. WebRTC/browser clients use the WebSocket port; calls between
   extensions connect directly.

#### Linphone walkthrough

1. Account assistant → *Use SIP account*.
2. SIP Identity: `sip:1001@<firewall-LAN-IP>`; SIP Server address:
   `<firewall-LAN-IP>`; SIP User ID: `1001`; Password: the extension password.
3. Transport: UDP (or TLS when the TLS port + certs are configured).
4. Press *Done* — the status should show **Registered**; call `1002` to test.

#### Browser clients (WebRTC)

Browsers require a secure context, so `ws://` only works on localhost. Serve
`wss://` by fronting the WebSocket port with the OPNsense **os-caddy** or
**os-nginx** plugin (reverse-proxy `wss://host/ws` → `127.0.0.1:<ws_port>/ws`,
TLS via ACME) and set the plugin's TLS certificate paths to the same PEMs.

#### Console admin

Set **Console admin username/password** on the General tab and press Apply —
rustpbx creates or resets that console super user on every start while the
fields are populated (clear both fields afterwards to stop re-applying).

#### Backups

OPNsense's own backup covers the plugin settings (they live in config.xml).
rustpbx's database, recordings and captures live under `/var/db/rustpbx` —
snapshot them with:

```sh
configctl rustpbx backup   # writes /usr/local/backups/rustpbx/*.tar.gz
```

## Firewall notes

Allow on LAN: your SIP ports (default UDP 5060) and the RTP range (default
12000–42000/UDP; WebRTC adds 30000–40000/UDP). For WAN access enable TLS,
set **External IP**, and read the security note.

**Security**: SIP endpoints on the internet attract constant scanning. The
plugin blocks known scanner User-Agents by default; still prefer binding SIP
to LAN/VPN, keep the console port (8080) off the WAN, use strong extension
passwords, and prefer TLS/SIPS for anything crossing the WAN. The daemon
runs as root on your firewall — treat it as part of your attack surface.

## Development

```
Makefile                     plugin port makefile (os-rustpbx)
src/etc/rc.d/rustpbx         FreeBSD rc.d service script
src/opnsense/mvc/...         GUI: models, forms, grid controllers, volt view
src/opnsense/service/...     configd actions + Jinja templates
src/opnsense/scripts/...     setup.sh (dirs)
tests/render_test.py         renders templates with mock data, validates TOML
build.sh / install-binary.sh packaging helpers
```

CI runs the lint + template tests on every push, builds the plugin package
on FreeBSD 14 (`vmactions/freebsd-vm`), cross-builds `rustpbx` itself for
FreeBSD 14 on tag `0.5.2` of upstream, and attaches both to GitHub releases
on `v*` tags.

## Roadmap

- [x] TLS/SIPS, TCP, WebSocket ports + cert wiring
- [x] Extensions, trunks and routes grids in the GUI
- [x] Recording, console and AMI options
- [x] Plugin-generated firewall rules (tagged `os-rustpbx:`, pruned when disabled)
- [x] Dedicated non-root `_rustpbx` daemon account
- [x] Active-calls view (AMI `/calls` over localhost) + version display
- [x] SIP ACL rules + UA white/blacklists, comfort noise, sipflow capture
- [x] `check-config` validation gate on Apply; binary-missing state in GUI
- [x] Console super-user bootstrap from the plugin
- [x] Backup action for the rustpbx data directory
- [x] FreeBSD CI (package + binary) with release artifacts
- [ ] Live registration table — needs a public listing endpoint in RustPBX
      (today only trunk registrations are exposed via AMI); tracked upstream
- [ ] Queues / IVR grids (rustpbx supports them; not wired yet)
- [ ] HA / cluster configuration
- [ ] FreeBSD port for `rustpbx` (needs crate list generated on FreeBSD);
      until then releases carry a prebuilt `rustpbx-freebsd14-amd64` binary
      and `install-binary.sh` wires it up in one step
- [ ] Upstream PR to opnsense/plugins

## License

BSD-2-Clause, matching OPNsense plugin conventions.
