#!/bin/sh

NOTES_FILE="$HOME/Documents/notes.md"
DATE=$(date '+%Y-%m-%d %H:%M')

# Ensure file exists
if [ ! -f "$NOTES_FILE" ]; then
    echo "# Random Notes & Ideas" > "$NOTES_FILE"
fi

# 1. Main Menu
# Options: Add a quick note, or View the file
OPTIONS="ADD NOTE\nVIEW NOTES\nCLEAR ALL"
CHOSEN=$(echo "$OPTIONS" | dmenu -i -p "Notes:")

[ -z "$CHOSEN" ] && exit 0

case "$CHOSEN" in
    "ADD NOTE")
        # Prompt for the note content
        NOTE_CONTENT=$(echo "" | dmenu -p "Note:")
        
        if [ -n "$NOTE_CONTENT" ]; then
            {
                echo ""
                echo "## $DATE"
                echo "- $NOTE_CONTENT"
                echo "---"
            } >> "$NOTES_FILE"
            herbe "Note Saved" "$NOTE_CONTENT"
        fi
        ;;
    "OPEN NOTES")
        # Opens the note file in your default terminal editor or a GUI editor
        # Change 'st -e nvim' to 'code', 'gedit', or your preferred editor
        st -e nvim "$NOTES_FILE"
        ;;
    "CLEAR ALL")
        CONFIRM=$(echo "No\nYes" | dmenu -i -p "Delete all notes?")
        if [ "$CONFIRM" = "Yes" ]; then
            echo "# Random Notes & Ideas" > "$NOTES_FILE"
            herbe "Notes Cleared"
        fi
        ;;
esac
