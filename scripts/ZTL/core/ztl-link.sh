#!/bin/bash
# ==============================================================================
# ZTL LINK: Links two existing files
# Usage: ztl-link <source_uuid> <target_uuid>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
LINKS_FILE="$ROOT/links.txt"
INDEX_FILE="$ROOT/index.txt"

if [[ -z "$2" ]]; then
    echo "Usage: $(basename "$0") <source_uuid> <target_uuid>"
    exit 1
fi

SRC="$1"
TGT="$2"

# 1. Validation
if ! grep -q "$SRC" "$INDEX_FILE"; then
    echo "Error: Source UUID '$SRC' not found."
    exit 1
fi
if ! grep -q "$TGT" "$INDEX_FILE"; then
    echo "Error: Target UUID '$TGT' not found."
    exit 1
fi

# 2. Execution

if grep -q "^$SRC:" "$LINKS_FILE"; then
    # Source already has links, append target
    # Check for duplicates first
    if ! grep "^$SRC:" "$LINKS_FILE" | grep -q "$TGT"; then
        sed -i "/^$SRC:/ s/$/ $TGT/" "$LINKS_FILE"
        echo "Linked $SRC -> $TGT"
    else
        echo "Link $SRC -> $TGT already exists."
    fi
else
    # New link entry
    echo "$SRC: $TGT" >> "$LINKS_FILE"
    echo "Linked $SRC -> $TGT"
fi

# 3. Git Commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$LINKS_FILE"
    git -C "$ROOT" commit -m "ZTL Link: $SRC -> $TGT" >/dev/null 2>&1
fi
