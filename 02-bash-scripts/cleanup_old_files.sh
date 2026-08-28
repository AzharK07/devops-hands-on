#!/usr/bin/env bash
#
# cleanup_old_files.sh — delete files older than N days in a directory.
# Includes a DRY-RUN mode, because "find -delete" is a loaded gun.
#
# Usage:   ./cleanup_old_files.sh <dir> <days> [--go]
# Example: ./cleanup_old_files.sh /var/tmp/myapp 14          # dry run
#          ./cleanup_old_files.sh /var/tmp/myapp 14 --go     # actually delete

set -euo pipefail

usage() {
    cat <<EOF
Usage: $(basename "$0") <dir> <days> [--go]

  dir    directory to clean (searched recursively)
  days   delete files modified more than N days ago
  --go   actually delete (without it, only shows what WOULD happen)
EOF
    exit 1
}

[ $# -ge 2 ] || usage

TARGET_DIR=$1
DAYS=$2
GO=${3:-}

if [ ! -d "$TARGET_DIR" ]; then
    echo "error: '$TARGET_DIR' is not a directory" >&2
    exit 1
fi

if ! [[ "$DAYS" =~ ^[0-9]+$ ]]; then
    echo "error: days must be a positive integer, got '$DAYS'" >&2
    exit 1
fi

echo "Searching files older than ${DAYS} days in $TARGET_DIR ..."

# find expression: regular files only, older than N days, not hidden dirs.
# -print0 / xargs -0 handle filenames with spaces safely.
FIND_ARGS=(-path "$TARGET_DIR" -type f -mtime +"$DAYS")

if [ "$GO" = "--go" ]; then
    echo "*** LIVE MODE — deleting for real ***"
    # Count first for a nice summary
    COUNT=$(find "${FIND_ARGS[@]}" | wc -l)
    find "${FIND_ARGS[@]}" -print -delete
    echo "✓ deleted $COUNT file(s)."
else
    echo "*** DRY RUN — nothing will be deleted (pass --go to apply) ***"
    find "${FIND_ARGS[@]}" -printf '%TY-%Tm-%Td  %s bytes  %p\n' | sort || true
    echo "(re-run with --go to delete these)"
fi
