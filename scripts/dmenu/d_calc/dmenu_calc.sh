#!/bin/bash

# bc needs to be installed

expression=""
history_file="/home/eddi/scripts/dmenu/d_calc/history.txt"
max_entries=100

while true; do
    # Prompt the user to enter an expression with dmenu
    expression=$(tac "$history_file" | dmenu -p "Calc (Press Tab to copy selection): " -fn "monospace:size=14")

    # If the user presses escape or enters nothing, break the loop
    [[ -z "$expression" ]] && break

    # Calculate the result using `bc`
    result=$(echo "scale=3; $expression" | bc -l 2>/dev/null)

    # Check if `bc` returned a valid result
    if [[ $? -eq 0 ]]; then
        # Append expression and result to the history file
        {
            echo "($expression)"
            echo "$result"
        } >> "$history_file"

        # Update expression for the next iteration
        expression="$result"
    fi
done

# After the loop ends, keep only the last $max_entries lines
tail -n "$max_entries" "$history_file" > "${history_file}.tmp" && mv "${history_file}.tmp" "$history_file"


