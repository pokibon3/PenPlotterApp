#!/bin/sh
set -eu

STAMP=$1
REMOTE_ARCHIVE=$2
SAFETY_DIR="/home/ooe/printer_data/config/restore-safety-$STAMP"
mkdir -p "$SAFETY_DIR"

for path in \
    /home/ooe/printer_data/config/printer.cfg \
    /etc/default/front-button-print \
    /etc/systemd/system/front-button-print.service \
    /usr/local/bin/front-button-print \
    /etc/systemd/system/neopixel-shutdown.service \
    /usr/local/bin/neopixel-off \
    /etc/systemd/system/penplotter-ap.service \
    /usr/local/sbin/penplotter-ap \
    /etc/NetworkManager/system-connections/fraxinus0pen-ap.nmconnection
do
    if [ -e "$path" ]; then
        safe_name=$(printf '%s' "$path" | tr '/' '_')
        cp -a "$path" "$SAFETY_DIR/$safe_name"
    fi
done

tar -xzf "$REMOTE_ARCHIVE" -C /
rm -f "$REMOTE_ARCHIVE"
systemctl daemon-reload
nmcli connection reload

for service in front-button-print.service neopixel-shutdown.service penplotter-ap.service; do
    if [ -f "/etc/systemd/system/$service" ]; then
        systemctl enable "$service"
        systemctl restart "$service"
    fi
done

curl -fsS -X POST http://127.0.0.1:7125/printer/restart >/dev/null
echo "Restore completed. Previous target files: $SAFETY_DIR"
