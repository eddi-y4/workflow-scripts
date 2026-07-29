#!/usr/bin/env bash
# link.sh - link files by UUID, pipe-friendly with safeguards
# Usage:
#   ./link.sh <id1> <id2>
#   echo "id1 id2" | ./link.sh

set -euo pipefail
IFS=$'\n\t'

LINKS_TXT="$HOME/.index/link/links.txt"
INDEX_MD="$HOME/.index/link/index.md"

# Ensure links.txt exists
[[ -f "$LINKS_TXT" ]] || touch "$LINKS_TXT"

link_ids() {
    local ID1="$1"
    local ID2="$2"

    # Skip self-links
    if [[ "$ID1" == "$ID2" ]]; then
        echo "Skipping link: a file cannot link to itself ($ID1)" >&2
        return
    fi

    # Ensure both IDs exist in index.md
    if ! grep -q " $ID1 " "$INDEX_MD"; then
        echo "Error: $ID1 not found in index.md" >&2
        return
    fi
    if ! grep -q " $ID2 " "$INDEX_MD"; then
        echo "Error: $ID2 not found in index.md" >&2
        return
    fi

    # Update line in links.txt
    if grep -q "^$ID1:" "$LINKS_TXT"; then
        # Already linked?
        if grep "^$ID1:" "$LINKS_TXT" | grep -qw "$ID2"; then
            echo "Skipping link: $ID1 already linked to $ID2"
        else
            sed -i.bak "/^$ID1:/ s/\$/ $ID2/" "$LINKS_TXT"
            echo "Linked $ID1 -> $ID2"
        fi
    else
        echo "$ID1 -> $ID2" >> "$LINKS_TXT"
        echo "Created new link: $ID1 -> $ID2"
    fi
}

# Read from command-line args or stdin
if [[ $# -eq 2 ]]; then
    link_ids "$1" "$2"
else
    while read -r line; do
        [[ -z "$line" || "$line" =~ ^# ]] && continue
        ID1=$(awk '{print $1}' <<< "$line")
        ID2=$(awk '{print $2}' <<< "$line")
        link_ids "$ID1" "$ID2"
    done
fi

