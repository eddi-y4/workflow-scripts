#!/bin/bash
# ==============================================================================
# ZTL RENAME TAG: Renames a tag everywhere
# Usage: ztl-rename-tag <old_tag> <new_tag>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
FILE_TAGS="$ROOT/file-tags.txt"
TAGS_FILE="$ROOT/tags.txt"
TAGLIST_FILE="$ROOT/taglist.txt"

if [[ -z "$2" ]]; then
    echo "Usage: $(basename "$0") <old_tag> <new_tag>"
    exit 1
fi

OLD="$1"
NEW="$2"

# 1. Validation
if ! grep -q "^$OLD$" "$TAGLIST_FILE"; then
    echo "Error: Tag '$OLD' does not exist."
    exit 1
fi

if grep -q "^$NEW$" "$TAGLIST_FILE"; then
    echo "Error: Tag '$NEW' already exists."
    exit 1
fi

echo "Renaming tag '$OLD' → '$NEW'"
read -p "Continue? [y/N] " -r CONFIRM
[[ ! "$CONFIRM" =~ ^[Yy]$ ]] && exit 1

# 2. Rename in file-tags.txt (authoritative)
sed -i "
    s/\\b$OLD\\b/$NEW/g
" "$FILE_TAGS"

# 3. Rename in tags.txt (derived index)
sed -i "
    s/^$OLD:/$NEW:/
" "$TAGS_FILE"

# 4. Rename in taglist.txt (domain)
sed -i "
    s/^$OLD$/$NEW/
" "$TAGLIST_FILE"

echo "✅ Tag renamed: '$OLD' → '$NEW'"

# 5. Git Commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$FILE_TAGS" "$TAGS_FILE" "$TAGLIST_FILE"
    git -C "$ROOT" commit -m "ZTL Rename Tag: '$OLD' → '$NEW'" >/dev/null 2>&1
fi

