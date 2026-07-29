#!/usr/bin/env bash

# search_tag.sh - fuzzy search files by tag, outputs UUID only

set -euo pipefail
IFS=$'\n\t'

INDEX_DIR="$HOME/.index"
TAGS_DIR="$INDEX_DIR/tags"

LINK_DIR="$HOME/.index/link/links/"

TAG="${1:-null}"
TAG_FILE="$TAGS_DIR/$TAG.md"

# Fallback to null.md if tag doesn't exist
[[ -f "$TAG_FILE" ]] || TAG_FILE="$TAGS_DIR/null.md"

# Read all lines
ROWS=$(<"$TAG_FILE")

if [[ -z "$ROWS" ]]; then
    echo "No entries found in tag '$TAG'."
    exit 1
fi

./search_index_list.sh < $TAG_FILE

# Fuzzy search with fzf
#SELECTION=$(echo "$ROWS" | fzf --ansi \
#    --prompt="Search [$TAG] > " \
#    --height 35 --border \
#    --preview="awk -F'|' '{gsub(/^ +| +$/,\"\",\$4); print \"$LINK_DIR\" \$4}' <<< {} | xargs -r cat")
#
## Extract UUID (column 3)
#if [[ -n "$SELECTION" ]]; then
#    UUID=$(echo "$SELECTION" | awk -F'|' '{gsub(/^ +| +$/,"",$4); print $4}')
#    echo "$UUID"
#fi

