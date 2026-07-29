#!/usr/bin/env bash
# import.sh - pipe-friendly import into .index
# Each line of input: /path/to/file|Title

set -euo pipefail
IFS=$'\n\t'

INDEX_DIR="$HOME/.index"
FILES_DIR="$INDEX_DIR/files"
LINK_DIR="$INDEX_DIR/link"
LINKS_DIR="$LINK_DIR/links"

mkdir -p "$FILES_DIR" "$LINKS_DIR"

gen_shortid() {
    uuidgen | tr '[:upper:]' '[:lower:]' | tail -c 7
}

while IFS='|' read -r SRC TITLE; do
    [[ -f "$SRC" ]] || { echo "Source file not found: $SRC" >&2; continue; }

    #EXT="${SRC##*.}"
    DATE="$(date +%Y%m%d)"
    SHORTID="$(gen_shortid)"
    FILENAME=$(echo "$SRC" | sed -E 's!.*/([^/]+)/?$!\1/!')
	FILEPATH="$FILES_DIR/$FILENAME"
    REL_PATH="files/$FILENAME"

    cp -r "$SRC" "$FILEPATH"
    ln -sf "../../$REL_PATH" "$LINKS_DIR/$SHORTID"

    # Add entry
    ./add_entry.sh "$TITLE" "$REL_PATH" "$SHORTID"

    echo "$FILEPATH"
done

