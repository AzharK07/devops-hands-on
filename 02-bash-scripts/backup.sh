#!/usr/bin/env bash
#
# backup.sh — compress a directory into a timestamped tar.gz and keep
# only the newest N backups (rotation). The same pattern every ops
# team runs from cron.
#
# Usage:   ./backup.sh <source-dir> <backup-dir> [keep]
# Example: ./backup.sh ~/projects ~/backups 5
# Cron:    0 2 * * * /home/me/scripts/backup.sh /home/me/projects /home/me/backups 7

set -euo pipefail

KEEP_DEFAULT=5

usage() {
    cat <<EOF
Usage: $(basename "$0") <source-dir> <backup-dir> [keep]

  source-dir  directory to back up
  backup-dir  where archives are written
  keep        number of newest backups to keep (default: ${KEEP_DEFAULT})
EOF
    exit 1
}

[ $# -ge 2 ] || usage

SOURCE_DIR=$1
BACKUP_DIR=$2
KEEP=${3:-$KEEP_DEFAULT}

# --- Validate inputs ----------------------------------------------------
if [ ! -d "$SOURCE_DIR" ]; then
    echo "error: source directory '$SOURCE_DIR' does not exist" >&2
    exit 1
fi
if [ "$KEEP" -lt 1 ]; then
    echo "error: keep must be >= 1" >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

# --- Create the archive -------------------------------------------------
# basename without trailing slashes, timestamp to the second
NAME=$(basename "$(realpath "$SOURCE_DIR")")
STAMP=$(date '+%Y%m%d_%H%M%S')
ARCHIVE="${BACKUP_DIR}/${NAME}_${STAMP}.tar.gz"

echo "→ archiving $SOURCE_DIR ..."
tar -czf "$ARCHIVE" -C "$(dirname "$(realpath "$SOURCE_DIR")")" "$NAME"

SIZE=$(du -h "$ARCHIVE" | cut -f1)
echo "✓ created $ARCHIVE ($SIZE)"

# --- Rotate: keep newest $KEEP, delete the rest -------------------------
# ls -t sorts by mtime, newest first; tail skips the first $KEEP lines.
cd "$BACKUP_DIR"
OLDIES=$(ls -t "${NAME}_"*.tar.gz 2>/dev/null | tail -n +$((KEEP + 1)) || true)

if [ -n "$OLDIES" ]; then
    echo "→ rotating: keeping newest $KEEP, removing older ones"
    echo "$OLDIES" | while read -r old; do
        rm -f "$old"
        echo "  removed $old"
    done
else
    echo "→ rotation: nothing to delete (have ≤ $KEEP backups)"
fi

echo "✓ backup complete."
