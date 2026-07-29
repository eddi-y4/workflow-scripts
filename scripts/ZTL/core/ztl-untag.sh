#!/bin/bash
# ==============================================================================
# ZTL UNTAG: Removes a tag from an existing file
# Usage: ztl-untag <uuid> <tag>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
FILE_TAGS="$ROOT/file-tags.txt"
TAGS_FILE="$ROOT/tags.txt"
INDEX_FILE="$ROOT/index.txt"

if [[ -z "$2" ]]; then
    echo "Usage: $(basename "$0") <uuid> <tag>"
    exit 1
fi

UUID="$1"
TAG="$2"

# 1. Validation
if ! grep -q "^$UUID " "$INDEX_FILE" && ! grep -q "$UUID$" "$INDEX_FILE"; then
    echo "Error: UUID '$UUID' not found."
    exit 1
fi

if ! grep -q "^$UUID:" "$FILE_TAGS"; then
    echo "ℹ️  UUID '$UUID' has no tags."
    exit 0
fi

# 2. Remove from file-tags.txt (authoritative)
if grep "^$UUID:" "$FILE_TAGS" | grep -qw "$TAG"; then
    sed -i "/^$UUID:/ s/\\b$TAG\\b//g; /^$UUID:/ s/  */ /g; /^$UUID: *$/d" "$FILE_TAGS"
    echo " Removed tag '$TAG' from $UUID."
else
    echo " UUID '$UUID' does not have tag '$TAG'."
    exit 0
fi

# 3. Remove UUID from tags.txt (derived index)
if grep -q "^$TAG:" "$TAGS_FILE"; then
    sed -i "/^$TAG:/ s/\\b$UUID\\b//g; /^$TAG:/ s/  */ /g" "$TAGS_FILE"

    # Prune empty tag lines
    sed -i "/^$TAG:[[:space:]]*$/d" "$TAGS_FILE"
fi

# 4. Git Commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$FILE_TAGS" "$TAGS_FILE"
    git -C "$ROOT" commit -m "ZTL Remove Tag: '$TAG' from $UUID" >/dev/null 2>&1
fi

