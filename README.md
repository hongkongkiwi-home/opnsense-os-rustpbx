<div align="center">

# os-rustpbx — RustPBX for OPNsense

**Managed [RustPBX](https://github.com/restsend/rustpbx) SIP PBX and WebRTC registrar plugin for OPNsense.**

<p>
  <a href="https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/actions/workflows/release.yml"><img src="https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/actions/workflows/release.yml/badge.svg" alt="CI Status" /></a>
  <a href="https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/releases/latest"><img src="https://img.shields.io/github/v/release/hongkongkiwi-selfhosted/opnsense-os-rustpbx?label=release" alt="Latest Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-BSD--2--Clause-blue.svg" alt="License: BSD-2-Clause" /></a>
  <img src="https://img.shields.io/badge/OPNsense-24%20%2F%2025%20%2F%2026-D94F00.svg" alt="OPNsense 24 / 25 / 26" />
  <img src="https://img.shields.io/badge/FreeBSD-14%20amd64-AB2B28.svg" alt="FreeBSD 14 amd64" />
</p>

<p>
  <a href="#features">Features</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#3-configure">Configure</a> ·
  <a href="#development">Development</a> ·
  <a href="#related-opnsense-plugins">Related</a>
</p>

</div>

---

An [OPNsense](https://opnsense.org) plugin that runs
[RustPBX](https://github.com/restsend/rustpbx) — a lightweight SIP PBX
written in Rust — as a managed firewall service. Register clients (SIP
UDP/TCP/TLS and WebRTC over WebSocket), manage extensions, SIP trunks and
dial routes from the OPNsense GUI, and record calls — all without a
separate server.

Package name: `os-rustpbx` (version `0.3.0`, plugin directory `net/rustpbx`
inside [opnsense/plugins](https://github.com/opnsense/plugins)). Part of the
[hongkongkiwi-selfhosted](https://github.com/hongkongkiwi-selfhosted) OPNsense plugin
collection ([`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages)).

## Features

- **Service lifecycle**: start / stop / restart / status / log viewer in the
  GUI; rc.d service running as the dedicated unprivileged `_rustpbx` user with
  pidfile and safe reconfigures.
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
- **Firewall integration**: tagged pass rules (`os-rustpbx:`) synced on Apply
  (enabled SIP ports + RTP/WebRTC media ranges).
- **Active calls**: live AMI `/ami/v1/calls` view; installed version shown in
  the GUI.
- **Generated files**: `/usr/local/etc/rustpbx/config.toml` (mode 0600, owned
  by `_rustpbx`) and `/etc/rc.conf.d/rustpbx`; rc.d service script installed
  at `/usr/local/etc/rc.d/rustpbx`.

## Installation

> **Release status:** No `v*` release has been tagged yet (current `Makefile`
> version: `0.3.0`). Until the first `v*` release is published, download the
> prebuilt package and FreeBSD binary from
> [GitHub Actions](https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/actions/workflows/release.yml)
> artifacts or build them locally. Once a `v*` `.pkg` release is tagged,
> `os-rustpbx` will automatically join the signed
> [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages)
> catalog and GitHub Release downloads will go live.

### 1. The rustpbx binary

The plugin does not ship the binary (it is not a FreeBSD port yet).

Once a `v*` release is published, [`install-binary.sh`](install-binary.sh)
downloads the CI-built `rustpbx-freebsd14-amd64` binary from GitHub Releases
and installs it to `/usr/local/bin/rustpbx`:

```sh
# on the firewall, as root (once a v* release is published)
fetch -o - https://raw.githubusercontent.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/main/install-binary.sh | sh -
```

Until the first `v*` release is tagged, download the `rustpbx-freebsd14-amd64`
artifact from
[GitHub Actions](https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/actions/workflows/release.yml)
and install it to `/usr/local/bin/rustpbx` (`chmod 0755`), or build it
yourself on FreeBSD 14.x (VM, jail, CI runner):

```sh
git clone --depth 1 --branch 0.5.2 --recurse-submodules https://github.com/restsend/rustpbx
cd rustpbx && cargo build --release
scp target/release/rustpbx root@<firewall>:/usr/local/bin/rustpbx
ssh root@<firewall> chmod 0755 /usr/local/bin/rustpbx
```

### 2. The plugin package

#### Via `opnsense-packages` (once a `v*` release is published)

`os-rustpbx` is registered in the unified signed
[`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages)
repository and will be available in its `pkg` catalog as soon as the first
`v*` `.pkg` release is published. Configure the repository on your OPNsense
firewall once:

```sh
fetch -o /tmp/bootstrap.sh https://github.com/hongkongkiwi-selfhosted/opnsense-packages/releases/latest/download/bootstrap.sh && sh /tmp/bootstrap.sh
```

Once published to the catalog, install with:

```sh
pkg install os-rustpbx
```

#### From CI artifacts or a local build (available now)

Download `os-rustpbx-*.pkg` from the `os-rustpbx-package` artifact on
[GitHub Actions](https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/actions/workflows/release.yml)
(or a GitHub Release once tagged) and install it with `pkg add os-rustpbx-*.pkg`,
or build locally on FreeBSD using [`build.sh`](build.sh):

```sh
./build.sh   # clones opnsense/plugins, drops net/rustpbx in, runs make package
```

### 3. Configure

1. **Services → RustPBX** (**General** tab): enable, set transports,
   **Apply**. Apply runs `rustpbx check-config` first — a broken config is
   reported and the service is left stopped instead of crash-looping.
2. **Extensions / Trunks / Routes** tabs: add entries, then press **Apply**
   on the **General** tab (grid changes need a service reload to take effect).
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

OPNsense's own backup covers the plugin settings (they live in `config.xml`).
rustpbx's database, recordings and captures live under `/var/db/rustpbx`
(and generated config under `/usr/local/etc/rustpbx`) — snapshot both with:

```sh
configctl rustpbx backup   # writes /usr/local/backups/rustpbx/rustpbx-*.tar.gz
```

## Firewall notes

Allow on LAN: your SIP ports (default UDP 5060) and the RTP range (default
12000–42000/UDP; WebRTC adds 30000–40000/UDP). For WAN access enable TLS,
set **External IP (NAT)**, and read the security note.

**Security**: SIP endpoints on the internet attract constant scanning. The
plugin blocks known scanner User-Agents by default; still prefer binding SIP
to LAN/VPN, keep the console port (8080) off the WAN, use strong extension
passwords, and prefer TLS/SIPS for anything crossing the WAN. Although the
daemon runs under the dedicated unprivileged `_rustpbx` account, it still
runs directly on your firewall — treat it as part of your attack surface.

## Development

```
Makefile                     plugin port makefile (os-rustpbx)
pkg-descr                    FreeBSD package description
src/etc/rc.d/rustpbx         FreeBSD rc.d service script
src/opnsense/mvc/...         GUI: models, forms, grid controllers, volt view
src/opnsense/service/...     configd actions + Jinja templates
src/opnsense/scripts/...     setup.sh, fw_sync.php, ami_calls.sh
tests/render_test.py         renders templates with mock data, validates TOML
build.sh                     local FreeBSD package build helper
install-binary.sh            installs prebuilt rustpbx binary from releases
```

CI ([`.github/workflows/release.yml`](.github/workflows/release.yml)) runs PHP
8.2 syntax checks, shell syntax checks, XML/JSON validation, and the template
render tests ([`tests/render_test.py`](tests/render_test.py)) on pushes to
`main`, `v*` tags, and pull requests. It then builds the `os-rustpbx` `.pkg`
and natively builds `rustpbx` (upstream tag `0.5.2`) inside FreeBSD 14.2 VMs
(`vmactions/freebsd-vm`). On `v*` tags, CI publishes both artifacts (plus the
binary's `.sha256` checksum) to the GitHub Release and dispatches a catalog
refresh to [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages).

## Roadmap

- [x] TLS/SIPS, TCP, WebSocket ports + cert wiring
- [x] Extensions, trunks and routes grids in the GUI
- [x] Recording, console and AMI options
- [x] Plugin-generated firewall rules (tagged `os-rustpbx:`, pruned when disabled)
- [x] Dedicated non-root `_rustpbx` daemon account
- [x] Active-calls view (AMI `/ami/v1/calls` over localhost) + version display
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

## TrueNAS / Docker

Also packaged as a TrueNAS SCALE app in [`truenas-packages`](https://github.com/hongkongkiwi-selfhosted/truenas-packages/tree/main/apps/rustpbx), using the upstream `ghcr.io/restsend/rustpbx` image.

## Related OPNsense Plugins

Part of the [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted) OPNsense plugin collection:

- **[`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages)** — Unified signed FreeBSD/OPNsense `pkg` repository.
- **[`os-wechat-bridge`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-wechat-bridge)** — Always-on pure-Rust WeChat (iLink) bridge with REST + SSE API.
- **[`os-authmonkey`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-authmonkey)** — Self-hosted identity provider, forward-auth SSO and OAuth 2.1 server for MCP clients.

## License

[BSD-2-Clause](LICENSE), matching OPNsense plugin conventions.
