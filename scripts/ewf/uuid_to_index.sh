#!/usr/bin/env bash
# uuid_to_index.sh - map UUIDs to their index.md rows
# Usage:
#   ./uuid_to_index.sh < uuids.txt

INDEX_MD="$HOME/.index/link/index.md"

while read -r UUID; do
    # Skip empty lines
    [[ -z "$UUID" ]] && continue
    grep "|.*|.*| $UUID |" "$INDEX_MD"
done

