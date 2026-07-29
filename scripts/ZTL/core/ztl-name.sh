#!/bin/bash
# ==============================================================================
# ZTL NAME: Change the title of a file (UUID-preserving rename)
# Usage: ztl-name <uuid> <new title>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
INDEX="$ROOT/index.txt"

UUID="$1"
shift
NEW_TITLE="$*"

if [[ -z "$UUID" || -z "$NEW_TITLE" ]]; then
    echo "Usage: $(basename "$0") <uuid> <new title>" >&2
    exit 1
fi

# Ensure UUID exists
LINE=$(grep " | $UUID$" "$INDEX")
if [[ -z "$LINE" ]]; then
    echo "Error: UUID not found: $UUID" >&2
    exit 1
fi

OLD_TITLE=$(echo "$LINE" | awk -F' \\| ' '{print $1}')
PATH_FIELD=$(echo "$LINE" | awk -F' \\| ' '{print $2}')

# Update index.txt atomically
awk -F' \\| ' -v uuid="$UUID" -v title="$NEW_TITLE" '
BEGIN { OFS=" | " }
{
    if ($3 == uuid) {
        print title, $2, $3
    } else {
        print $0
    }
}
' "$INDEX" > "$INDEX.tmp" && mv "$INDEX.tmp" "$INDEX"

echo "  Renamed:"
echo "  UUID : $UUID"
echo "  From : $OLD_TITLE"
echo "  To   : $NEW_TITLE"

# Git commit if applicable
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$INDEX"
    git -C "$ROOT" commit -m "ZTL Rename Title: $UUID" >/dev/null 2>&1
fi

