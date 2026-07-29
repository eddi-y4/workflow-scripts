#!/bin/bash

filename="${1:-$(cat)}"

[[ -e "$filename" ]] && { echo "$filename"; exit 0; }

# If it's file:line
if [[ "$filename" =~ ^(.+):([0-9]+)$ ]]; then
	filename=${BASH_REMATCH[1]}
    LINE=":${BASH_REMATCH[2]}"
fi

pattern="$(echo "$filename" | sed 's/^[[:space:].\/]*//' | sed 's:/$::' | tr -d ' '| tr -cd '\0-\177')"
echo "$(~/scripts/plumbing/files.sh | grep -m1 "$pattern")$LINE"
