#!/usr/bin/env bash
# search_tag.sh - fuzzy search files from stdin, outputs UUID only

set -euo pipefail
IFS=$'\n\t'

INDEX_DIR="$HOME/.index"
LINK_DIR="$INDEX_DIR/link/links/"

# Read all lines from stdin
ROWS=""
while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    ROWS+="$line"$'\n'
done

if [[ -z "$ROWS" ]]; then
    echo "No input provided." >&2
    exit 1
fi

# Fuzzy search with fzf
SELECTION=$(echo "$ROWS" | fzf --ansi \
    --prompt="Search > " \
    --height 35 --border \
    --preview="awk -F'|' '{gsub(/^ +| +$/,\"\",\$4); print \"$LINK_DIR\" \$4}' <<< {} | xargs -r cat")

# Extract UUID (column 3)
if [[ -n "$SELECTION" ]]; then
    UUID=$(echo "$SELECTION" | awk -F'|' '{gsub(/^ +| +$/,"",$4); print $4}')
    echo "$UUID"
fi

