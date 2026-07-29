#!/usr/bin/env bash
# get_link_line.sh - get the line in links.txt starting with a given UUID
# Usage:
#   ./get_link_line.sh <uuid>
#   echo "<uuid>" | ./get_link_line.sh

set -euo pipefail
IFS=$'\n\t'

LINKS_TXT="$HOME/.index/link/links.txt"

# Ensure links.txt exists
[[ -f "$LINKS_TXT" ]] || { echo "links.txt not found" >&2; exit 1; }

# Read UUID from argument or stdin
if [[ $# -eq 1 ]]; then
    UUID="$1"
else
    read -r UUID
fi

# Print the line starting with UUID
grep "^$UUID:" "$LINKS_TXT" | tr ' ' '\n' | tail -n +2

