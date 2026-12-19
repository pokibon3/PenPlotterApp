#!/bin/sh
set -eu

STAMP=$1
REMOTE_ARCHIVE=$2
REMOTE_MANIFEST=$3
paths=""

for path in \
    home/ooe/printer_data/config/printer.cfg \
    home/ooe/mainsail/penplot.html \
    etc/default/front-button-print \
    etc/systemd/system/front-button-print.service \
    usr/local/bin/front-button-print \
    etc/systemd/system/neopixel-shutdown.service \
    usr/local/bin/neopixel-off \
    etc/systemd/system/penplotter-ap.service \
    usr/local/sbin/penplotter-ap \
    etc/NetworkManager/system-connections/fraxinus0pen-ap.nmconnection
do
    if [ -e "/$path" ]; then
        paths="$paths $path"
    fi
done

if [ -z "$paths" ]; then
    echo "No configured files were found" >&2
    exit 1
fi

# The listed paths contain no spaces and are fixed by this project.
tar -C / -czf "$REMOTE_ARCHIVE" $paths

{
    echo "created_at=$STAMP"
    echo "hostname=$(hostname)"
    echo "kernel=$(uname -r)"
    echo "klipper_info=$(curl -fsS http://127.0.0.1:7125/printer/info 2>/dev/null || true)"
    echo "active_connections:"
    nmcli -t -f NAME,TYPE,DEVICE connection show --active 2>/dev/null || true
    echo "enabled_services:"
    systemctl is-enabled front-button-print.service 2>/dev/null || true
    systemctl is-enabled neopixel-shutdown.service 2>/dev/null || true
    systemctl is-enabled penplotter-ap.service 2>/dev/null || true
} > "$REMOTE_MANIFEST"

chown "${SUDO_UID:-0}:${SUDO_GID:-0}" "$REMOTE_ARCHIVE" "$REMOTE_MANIFEST"
