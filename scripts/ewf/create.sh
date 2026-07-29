#!/usr/bin/env bash
# create.sh - create a new empty file in .index/files/ and add an entry
# Usage: echo "Title" | create.sh <ext>
# or: create.sh <ext> "Title"

set -euo pipefail
IFS=$'\n\t'

INDEX_DIR="$HOME/.index"
FILES_DIR="$INDEX_DIR/files"
LINK_DIR="$INDEX_DIR/link"
LINKS_DIR="$LINK_DIR/links"

mkdir -p "$FILES_DIR" "$LINKS_DIR"

gen_shortid() {
    uuidgen | tr '[:upper:]' '[:lower:]' | tail -c 7  # last 6 chars
}

# Get title from pipe or argument
if [[ -t 0 ]]; then
    TITLE="${2:-}"
    [[ -z "$TITLE" ]] && { echo "Usage: echo 'Title' | create.sh <ext> OR create.sh <ext> 'Title'" >&2; exit 1; }
else
    read -r TITLE
fi

EXT="${1:-txt}"
DATE="$(date +%Y%m%d)"
SHORTID="$(gen_shortid)"
FILENAME="${DATE}-${SHORTID}${EXT}"
FILEPATH="$FILES_DIR/$FILENAME"
REL_PATH="files/$FILENAME"

# Create empty file
touch "$FILEPATH"

# Create symlink
ln -sf "../../$REL_PATH" "$LINKS_DIR/$SHORTID"

# Add entry
./add_entry.sh "$TITLE" "$REL_PATH" "$SHORTID"

echo "$FILEPATH"

