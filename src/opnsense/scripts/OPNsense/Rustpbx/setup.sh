#!/bin/sh

# dedicated, unprivileged daemon account
if ! pw groupshow _rustpbx >/dev/null 2>&1; then
    pw groupadd -n _rustpbx
fi
if ! pw usershow _rustpbx >/dev/null 2>&1; then
    pw useradd -n _rustpbx -g _rustpbx -d /var/db/rustpbx -s /usr/sbin/nologin -c "RustPBX daemon"
fi

install -d -m 0755 /usr/local/etc/rustpbx
install -d -m 0750 -o _rustpbx -g _rustpbx /var/db/rustpbx
install -d -m 0750 -o _rustpbx -g _rustpbx /var/db/rustpbx/recordings
install -d -m 0750 -o _rustpbx -g _rustpbx /var/db/rustpbx/sipflow
install -d -m 0750 -o _rustpbx -g _rustpbx /var/log/rustpbx
install -d -m 0755 /usr/local/etc/rustpbx/certs
