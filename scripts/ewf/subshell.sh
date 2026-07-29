#!/bin/bash
# Lightweight sub-user shell

#print menu

# Allowed commands
COMMANDS=()  # customize

# Restricted directory (project folder)
#cd "$(dirname "$0")" || exit

while true; do
    read -rp "ext> " cmd args
    if [[ "$cmd" == "exit" ]]; then
        break
    fi
    # Only allow commands in COMMANDS
    if [[ " ${COMMANDS[*]} " == *" $cmd "* ]]; then
        $cmd $args
    else
        echo "Command not allowed"
    fi
done

