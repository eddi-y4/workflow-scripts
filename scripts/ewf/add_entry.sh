#!/usr/bin/env bash
# add_entry.sh - add a new file entry to index.md, null.md, and links.txt
# Usage: add_entry.sh "Title" "relative/path/to/file" "shortid"

set -euo pipefail

INDEX_DIR="$HOME/.index"
LINK_DIR="$INDEX_DIR/link"
LINKS_DIR="$LINK_DIR/links"
INDEX_MD="$LINK_DIR/index.md"
LINKS_TXT="$LINK_DIR/links.txt"
TAGS_DIR="$INDEX_DIR/tags"
NULL_TAG="$TAGS_DIR/null.md"

TITLE="$1"
REL_PATH="$2"
SHORTID="$3"

# Append entry to index.md
echo "| $TITLE | $REL_PATH | $SHORTID |" >> "$INDEX_MD"

# Ensure null.md exists
mkdir -p "$TAGS_DIR"
# Append entry to null.md
echo "| $TITLE | $REL_PATH | $SHORTID |" >> "$NULL_TAG"

# Ensure links.txt exists
touch "$LINKS_TXT"
echo "$SHORTID:" >> "$LINKS_TXT"

echo "Added entry: $TITLE | $REL_PATH | $SHORTID"

