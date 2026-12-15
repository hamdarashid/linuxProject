#!/usr/bin/env bash

# Create website backups and retain only the latest three archives.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

BACKUP_DIR="$HOME/backups"
TIMESTAMP="$(date '+%Y%m%d_%H%M%S')"

if [[ ! -d "$PROJECT_DIR/site" ]]; then
    echo "ERROR: Website directory does not exist." >&2
    exit 2
fi

if ! command -v tar >/dev/null 2>&1; then
    echo "ERROR: tar is not installed." >&2
    exit 2
fi

if ! mkdir -p "$BACKUP_DIR"; then
    echo "ERROR: Cannot create backup directory." >&2
    exit 2
fi

BACKUP_FILE="$BACKUP_DIR/site-$TIMESTAMP.tar.gz"

if ! tar -czf "$BACKUP_FILE" -C "$PROJECT_DIR" site; then
    echo "ERROR: Backup creation failed." >&2
    rm -f "$BACKUP_FILE"
    exit 3
fi

if ! tar -tzf "$BACKUP_FILE" >/dev/null; then
    echo "ERROR: Backup verification failed." >&2
    rm -f "$BACKUP_FILE"
    exit 3
fi

mapfile -t OLD_BACKUPS < <(
    find "$BACKUP_DIR" -maxdepth 1 -type f \
        -name 'site-*.tar.gz' -printf '%T@ %p\n' |
        sort -nr |
        tail -n +4 |
        cut -d' ' -f2-
)

for OLD_BACKUP in "${OLD_BACKUPS[@]}"; do
    rm -f -- "$OLD_BACKUP"
done

echo "SUCCESS: Backup created: $BACKUP_FILE"
exit 0
