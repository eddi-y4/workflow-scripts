#!/usr/bin/env bash
# search_links.sh - fuzzy search UUIDs in links.txt
# Usage:
#   ./search_links.sh <uuid_or_partial>
#   echo "<uuid_or_partial>" | ./search_links.sh

set -euo pipefail
IFS=$'\n\t'

LINKS_TXT="$HOME/.index/link/links.txt"

# Read input UUID from argument or stdin
if [[ $# -eq 1 ]]; then
    INPUT="$1"
else
    read -r INPUT
fi

# Ensure links.txt exists
[[ -f "$LINKS_TXT" ]] || { echo "links.txt not found" >&2; exit 1; }

# Get matching lines (case-insensitive, partial match)
MATCHES=$(grep -i "$INPUT" "$LINKS_TXT")

if [[ -z "$MATCHES" ]]; then
    echo "No matches found for '$INPUT'."
    exit 1
fi

# Fuzzy search with fzf
SELECTION=$(echo "$MATCHES" | fzf --ansi --prompt="Select UUID > " --height 15 --border)

# Output only the UUID (first column)
if [[ -n "$SELECTION" ]]; then
    UUID=$(awk '{print $1}' <<< "$SELECTION")
    echo "$UUID"
fi

