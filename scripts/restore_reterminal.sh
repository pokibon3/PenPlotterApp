#!/bin/sh
set -eu
umask 077

REMOTE_HOST="${RETERMINAL_HOST:-ooe@192.168.1.213}"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(dirname "$SCRIPT_DIR")

if [ "$#" -gt 1 ]; then
    echo "usage: $0 [backup-directory]" >&2
    exit 2
fi

if [ "$#" -eq 1 ]; then
    BACKUP_DIR=$1
else
    BACKUP_DIR=$(find "$PROJECT_DIR/backups" -maxdepth 1 -type d -name 'reterminal-*' | sort | tail -n 1)
fi

if [ -z "${BACKUP_DIR:-}" ] || [ ! -f "$BACKUP_DIR/root.tar.gz" ]; then
    echo "Backup archive not found: ${BACKUP_DIR:-<none>}" >&2
    exit 1
fi

STAMP=$(date +%Y%m%d-%H%M%S)
REMOTE_ARCHIVE="/tmp/penplotter-restore-$STAMP.tar.gz"
REMOTE_HELPER="/tmp/penplotter-restore-remote-$STAMP.sh"

echo "Backup: $BACKUP_DIR"
echo "Target: $REMOTE_HOST"
echo "The target files will be overwritten after a device-side safety backup."
printf "Type RESTORE to continue: "
read answer
if [ "$answer" != "RESTORE" ]; then
    echo "Cancelled"
    exit 1
fi

scp "$BACKUP_DIR/root.tar.gz" "$REMOTE_HOST:$REMOTE_ARCHIVE"
scp "$SCRIPT_DIR/_restore_reterminal_remote.sh" "$REMOTE_HOST:$REMOTE_HELPER"
ssh -t "$REMOTE_HOST" "sudo sh '$REMOTE_HELPER' '$STAMP' '$REMOTE_ARCHIVE'"
ssh "$REMOTE_HOST" "rm -f '$REMOTE_HELPER'"

echo "Restore completed from: $BACKUP_DIR"
