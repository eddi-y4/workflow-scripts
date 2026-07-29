#!/bin/bash
# ==============================================================================
# ZTL ADD TAG: Adds a unique tag to the taglist without linking to a file.
# Usage: ztl-add-tag <tag>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
TAGLIST_FILE="$ROOT/taglist.txt"

if [[ -z "$1" ]]; then
    echo "Usage: $(basename "$0") <tag>"
    exit 1
fi

TAG="$1"

# 1. Sanitize Tag (remove leading/trailing whitespace)
TAG=$(echo "$TAG" | xargs)

# 2. Execution

# Check if tag already exists in taglist.txt
if grep -q "^$TAG$" "$TAGLIST_FILE"; then
    echo "Tag '$TAG' already exists in the taglist. No action taken."
    exit 0
fi

# Add the new tag
echo "$TAG" >> "$TAGLIST_FILE"
echo "🏷️  Successfully added new tag: '$TAG'"

# 3. Git Commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$TAGLIST_FILE"
    git -C "$ROOT" commit -m "ZTL Add Tag: Created new tag '$TAG'" >/dev/null 2>&1

    if [[ $? -eq 0 ]]; then
        echo "Git Commit: Taglist update saved to history."
    fi
fi
