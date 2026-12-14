#!/bin/sh

# Query rustpbx's AMI for live calls. AMI allows localhost by default, so
# this runs against the configured HTTP bind address.

CONF=/usr/local/etc/rustpbx/config.toml
[ -r "$CONF" ] || { echo "rustpbx config not found"; exit 1; }

ADDR=$(grep -E '^http_addr' "$CONF" | head -1 | cut -d'"' -f2)
[ -n "$ADDR" ] || { echo "http_addr not set in $CONF"; exit 1; }

IP=${ADDR%%:*}
PORT=${ADDR##*:}
[ "$IP" = "0.0.0.0" ] && IP=127.0.0.1
[ "$IP" = "::" ] && IP=::1

CURL=$(command -v curl || echo /usr/local/bin/curl)
exec "$CURL" -s --max-time 5 "http://${IP}:${PORT}/ami/v1/calls"
