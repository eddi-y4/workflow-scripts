#!/bin/bash
# ==============================================================================
# ZTL REMOVE: Removes a file and its references
# Usage: ztl-rm <uuid>
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
FILES_DIR="$ROOT/files"
INDEX_FILE="$ROOT/index.txt"
TAGS_FILE="$ROOT/tags.txt"
FILE_TAGS_FILE="$ROOT/file-tags.txt"
LINKS_FILE="$ROOT/links.txt"

if [[ -z "$1" ]]; then
    echo "Usage: $(basename "$0") <uuid>"
    exit 1
fi

UUID="$1"

# 1. Validation
if ! grep -q "$UUID" "$INDEX_FILE"; then
    echo "Error: UUID '$UUID' not found in index."
    exit 1
fi

# 2. Execution

# Remove from Index
# We use grep -v to filter OUT the line containing the UUID and overwrite the file
grep -v "$UUID" "$INDEX_FILE" > "$INDEX_FILE.tmp" && mv "$INDEX_FILE.tmp" "$INDEX_FILE"

# Remove Symbolic and Hard Link
# Find the file in files/ that starts with the UUID (ignoring extension)
rm -f "$FILES_DIR/$UUID"
find "$FILES_DIR" -name "$UUID.*" -delete

# Remove from Tags (references in values)
# Replaces " UUID" with nothing.
sed -i "s/ $UUID//g" "$TAGS_FILE"

# Remove from Links
# 1. Remove lines where UUID is the key (uuid:)
sed -i "/^$UUID:/d" "$LINKS_FILE"
# 2. Remove references where UUID is a value ( : ... uuid)
sed -i "s/ $UUID//g" "$LINKS_FILE"

# Remove UUID tag entry
sed -i "/^$UUID:/d" "$FILE_TAGS_FILE"

echo "File $UUID removed."

# 3. Git Commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$INDEX_FILE" "$TAGS_FILE" "$LINKS_FILE"
    git -C "$ROOT" commit -m "ZTL Remove: $UUID" >/dev/null 2>&1
fi
