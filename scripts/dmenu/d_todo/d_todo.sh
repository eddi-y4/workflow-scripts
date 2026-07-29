#!/bin/sh

TODO_FILE="$HOME/Documents/todo.md"
# Path to your main todo script (ensure this path is correct)
TODO_SCRIPT="$HOME/scripts/misc/todo.sh" 

# 1. Get only the ACTIVE tasks for dmenu (exclude header and completed section)
# This looks for lines starting with '- [ ]' and includes their line numbers
LIST=$(grep -n "^- \[ \]" "$TODO_FILE")

# 2. Open dmenu
CHOSEN=$(echo "ADD NEW TASK\n$LIST" | dmenu -i -l 20 -p "Todo:")

[ -z "$CHOSEN" ] && exit 0

if [ "$CHOSEN" = "ADD NEW TASK" ]; then
    TASK=$(echo "" | dmenu -p "Enter new task:")
    if [ -n "$TASK" ]; then
        $TODO_SCRIPT -a "$TASK"
        $TODO_SCRIPT -w  # Update homepage
    fi
else
    # Extract the line number from grep's output (e.g., "3:- [ ] Buy milk")
    LINE_NUM=$(echo "$CHOSEN" | cut -d: -f1)
    
    ACTION=$(echo "Done\nDelete\nCancel" | dmenu -i -p "Action:")

    case "$ACTION" in
        Done)
            $TODO_SCRIPT -d "$LINE_NUM"
            $TODO_SCRIPT -w  # Update homepage
            ;;
        Delete)
            $TODO_SCRIPT -r "$LINE_NUM"
            $TODO_SCRIPT -w  # Update homepage
            ;;
        *)
            exit 0
            ;;
    esac
fi
