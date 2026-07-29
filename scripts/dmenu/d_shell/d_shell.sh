#!/bin/zsh

# Prompt user for command
CMD=$(echo "" | dmenu -p "Run command:")

# Exit if user cancels or enters nothing
[ -z "$CMD" ] && exit 0

# Run the command and capture output and error
OUTPUT=$(zsh -c "$CMD" 2>&1)

# Display output using dmenu (read-only)
echo "$OUTPUT" | dmenu -l 20 -p "Output:"
#aliases doent work
