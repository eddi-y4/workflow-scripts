#!/bin/bash
# ==============================================================================
# ZTL TAG: Tags an existing file
# Usage: ztl-tag <uuid> <tag>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
TAGS_FILE="$ROOT/tags.txt"
TAGLIST_FILE="$ROOT/taglist.txt"
FILE_TAGS_FILE="$ROOT/file-tags.txt"
INDEX_FILE="$ROOT/index.txt"

if [[ -z "$2" ]]; then
    echo "Usage: $(basename "$0") <uuid> <tag>"
    exit 1
fi

UUID="$1"
TAG="$2"

# 1. Validation
if ! grep -q "$UUID" "$INDEX_FILE"; then
    echo "Error: UUID '$UUID' not found."
    exit 1
fi

# 2. Execution

# Update taglist.txt (Add tag if it doesn't exist)
if ! grep -q "^$TAG$" "$TAGLIST_FILE"; then
    echo "$TAG" >> "$TAGLIST_FILE"
fi

# file-tags.txt
if grep -q "^$UUID:" file-tags.txt; then
    grep "^$UUID:" file-tags.txt | grep -q " $TAG" || \
    sed -i "/^$UUID:/ s/$/ $TAG/" "$FILE_TAGS_FILE"
else
    echo "$UUID: $TAG" >> "$FILE_TAGS_FILE"
fi

# Update tags.txt
if grep -q "^$TAG:" "$TAGS_FILE"; then
    # Check if UUID is already tagged to avoid duplicates
    if ! grep "^$TAG:" "$TAGS_FILE" | grep -q "$UUID"; then
        sed -i "/^$TAG:/ s/$/ $UUID/" "$TAGS_FILE"
        echo " Tag '$TAG' added to $UUID."
    else
        echo " $UUID already has tag '$TAG'."
    fi
else
    # Create new tag line
    echo "$TAG: $UUID" >> "$TAGS_FILE"
    echo "New tag '$TAG' created and added to $UUID."
fi

# 3. Git Commit
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git add "$TAGS_FILE" "$TAGLIST_FILE"
    git commit -m "ZTL Tag: Added '$TAG' to $UUID" >/dev/null 2>&1
fi
