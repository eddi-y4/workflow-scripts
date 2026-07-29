#!/bin/bash
# ==============================================================================
# ZTL RM TAG: Removes a tag from all files and deletes it entirely
# Usage: ztl-rm-tag <tag>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
FILE_TAGS="$ROOT/file-tags.txt"
TAGS_FILE="$ROOT/tags.txt"
TAGLIST_FILE="$ROOT/taglist.txt"

if [[ -z "$1" ]]; then
    echo "Usage: $(basename "$0") <tag>"
    exit 1
fi

TAG="$1"

# 1. Validation
if ! grep -q "^$TAG$" "$TAGLIST_FILE" 2>/dev/null; then
    echo "ℹ️  Tag '$TAG' does not exist. Nothing to do."
    exit 0
fi

echo "⚠️  Removing tag '$TAG' from all files and deleting it."
read -p "Continue? [y/N] " -r CONFIRM
[[ ! "$CONFIRM" =~ ^[Yy]$ ]] && exit 1

# 2. Remove tag from file-tags.txt (authoritative)
# - remove the word
# - normalize spacing
# - delete empty UUID lines
sed -i "
    s/\\b$TAG\\b//g;
    s/  */ /g;
    s/: $/:/;
    /^.*: *$/d
" "$FILE_TAGS"

# 3. Remove tag from tags.txt entirely
sed -i "/^$TAG:/d" "$TAGS_FILE"

# 4. Remove tag from taglist.txt
sed -i "/^$TAG$/d" "$TAGLIST_FILE"

echo "Tag '$TAG' fully removed from ZTL."

# 5. Git Commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$FILE_TAGS" "$TAGS_FILE" "$TAGLIST_FILE"
    git -C "$ROOT" commit -m "ZTL Remove Tag Global: '$TAG'" >/dev/null 2>&1
fi

