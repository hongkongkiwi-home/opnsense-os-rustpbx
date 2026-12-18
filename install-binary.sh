#!/bin/sh
# Install (or update) the rustpbx binary on an OPNsense firewall from the
# GitHub releases of this repository. Run as root on the firewall:
#
#   sh install-binary.sh            # latest release
#   sh install-binary.sh v0.2.0     # a specific tag
set -e

REPO="hongkongkiwi-selfhosted/opnsense-os-rustpbx"
ASSET="rustpbx-freebsd14-amd64"

if [ "$1" = "" ] || [ "$1" = "latest" ]; then
    URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
else
    URL="https://github.com/${REPO}/releases/download/${1}/${ASSET}"
fi

echo "Fetching ${URL}"
fetch -o /tmp/rustpbx "${URL}"
install -m 0755 /tmp/rustpbx /usr/local/bin/rustpbx
rm -f /tmp/rustpbx

/usr/local/bin/rustpbx --version 2>/dev/null || true
echo "Installed /usr/local/bin/rustpbx. Configure the service under Services -> RustPBX."
