#!/bin/sh
# Build os-rustpbx as a package using a fresh opnsense/plugins checkout.
#
# Requires FreeBSD (or bmake on another platform):
#   ./build.sh [repo-dir] [plugins-checkout-dir]
set -e

REPO=$(cd "$(dirname "$0")" && pwd)
PLUGINS=${2:-"${TMPDIR:-/tmp}/opnsense-plugins-$$"}

if [ ! -d "$PLUGINS/Mk" ]; then
    git clone --depth 1 https://github.com/opnsense/plugins "$PLUGINS"
fi

rm -rf "$PLUGINS/net/rustpbx"
mkdir -p "$PLUGINS/net"
cp -a "$REPO" "$PLUGINS/net/rustpbx"
rm -rf "$PLUGINS/net/rustpbx/.git"

make -C "$PLUGINS/net/rustpbx" package

echo ">>> Package(s):"
find "$PLUGINS/net/rustpbx/work/pkg" -type f -name '*.pkg' 2>/dev/null || true
