#!/usr/bin/env bash
# link.sh - link files by UUID, pipe-friendly with safeguards
# Usage:
#   ./link.sh <id1> <id2>
#   echo "id1 id2" | ./link.sh

set -euo pipefail
IFS=$'\n\t'

TAGS_TXT="$HOME/.index/tags/tagidx/tags.txt"
TAGS_LIST="$HOME/.index/tags/tagidx/taglist.txt"
INDEX_MD="$HOME/.index/link/index.md"

# Ensure links.txt exists
[[ -f "$TAGS_TXT" ]] || touch "$TAGS_TXT"

link_ids() {
    local ID1="$1"
    local TAG="$2"

    # Ensure both IDs exist in index.md
    if ! grep -q " $ID1 " "$INDEX_MD"; then
        echo "Error: $ID1 not found in index.md" >&2
        return
    fi
    if ! grep -q " $TAG " "$TAGS_LIST"; then
        echo "Error: $TAG not found in " >&2
        return
    fi

    # Update line in links.txt
    if grep -q "^$ID1:" "$TAGS_TXT"; then
        # Already linked?
        if grep "^$ID1:" "$TAGS_TXT" | grep -qw "$TAG"; then
            echo "Skipping tag: $ID1 already linked to $TAG"
        else
            sed -i.bak "/^$ID1:/ s/\$/ $TAG/" "$TAGS_TXT"
            echo "Linked $ID1: $TAG"
        fi
    else
        echo "$ID1 -> $TAG" >> "$TAGS_TXT"
        echo "Tagged file $ID1 -> $TAG"
    fi
}

# Read from command-line args or stdin
if [[ $# -eq 2 ]]; then
    link_ids "$1" "$2"
else
    while read -r line; do
        [[ -z "$line" || "$line" =~ ^# ]] && continue
        ID1=$(awk '{print $1}' <<< "$line")
        TAG=$(awk '{print $2}' <<< "$line")
        link_ids "$ID1" "$TAG"
    done
fi

