#!/bin/sh
set -eu
umask 077

REMOTE_HOST="${RETERMINAL_HOST:-ooe@192.168.1.213}"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(dirname "$SCRIPT_DIR")
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="$PROJECT_DIR/backups/reterminal-$STAMP"
REMOTE_ARCHIVE="/tmp/penplotter-backup-$STAMP.tar.gz"
REMOTE_MANIFEST="/tmp/penplotter-backup-$STAMP.manifest"
REMOTE_HELPER="/tmp/penplotter-backup-remote-$STAMP.sh"

mkdir -p "$BACKUP_DIR"

echo "Creating backup on $REMOTE_HOST ..."
scp "$SCRIPT_DIR/_backup_reterminal_remote.sh" "$REMOTE_HOST:$REMOTE_HELPER"
ssh -t "$REMOTE_HOST" \
    "sudo sh '$REMOTE_HELPER' '$STAMP' '$REMOTE_ARCHIVE' '$REMOTE_MANIFEST'"

scp "$REMOTE_HOST:$REMOTE_ARCHIVE" "$BACKUP_DIR/root.tar.gz"
scp "$REMOTE_HOST:$REMOTE_MANIFEST" "$BACKUP_DIR/manifest.txt"
ssh "$REMOTE_HOST" "rm -f '$REMOTE_ARCHIVE' '$REMOTE_MANIFEST' '$REMOTE_HELPER'"

mkdir -p "$BACKUP_DIR/root"
tar -xzf "$BACKUP_DIR/root.tar.gz" -C "$BACKUP_DIR/root"

echo "Backup saved to: $BACKUP_DIR"
echo "Restore with: scripts/restore_reterminal.sh '$BACKUP_DIR'"
