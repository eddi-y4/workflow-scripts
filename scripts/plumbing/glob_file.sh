#!/bin/sh

#RED_BOLD='\033[1;31m'
#RESET='\033[0m'

names="${1:-$(cat)}"

# Normalize spaces → one per word, then split words into lines
printf '%s\n' "$names" \
    | tr -cd '\0-\177' | sed 's/^[[:space:].\/]*//' | sed 's:/$::' | tr -s ' ' | tr ' ' '\n' \
    | while IFS= read -r pattern
      do
          ~/scripts/plumbing/files.sh | sed '1d' | grep -m1 "$pattern"
      done

