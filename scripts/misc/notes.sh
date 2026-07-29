#!/bin/sh

NOTES_FILE="$HOME/Documents/notes.md"
DATE_STAMP=$(date '+%Y-%m-%d %H:%M')

# Ensure file exists
[ ! -f "$NOTES_FILE" ] && echo "# Random Notes & Ideas" > "$NOTES_FILE"

usage() {
    echo "Usage: notes [options]"
    echo "  -a \"message\"  Quick add a note"
    echo "  -l            List all notes (formatted)"
    echo "  -s \"query\"    Search notes for a keyword"
    echo "  -e            Open notes in default editor"
    echo "  -c            Clear all notes"
}

# No arguments? Show help.
if [ $# -eq 0 ]; then
    usage
    exit 1
fi

while getopts "a:ls:ec" opt; do
  case $opt in
    a)
      {
        echo ""
        echo "## $DATE_STAMP"
        echo "- $OPTARG"
        echo "---"
      } >> "$NOTES_FILE"
      echo "Note saved."
      ;;
    l)
      # Display notes but strip the horizontal rules for a cleaner terminal view
      #cat "$NOTES_FILE" | sed 's/---//g'
	  bat -p $NOTES_FILE
      ;;
    s)
      # Search for the query and show 2 lines of context around it
      grep -iC 2 "$OPTARG" "$NOTES_FILE"
      ;;
    e)
      # Use the system VISUAL or EDITOR variable, fallback to nano
      ${VISUAL:-${EDITOR:-nvim}} "$NOTES_FILE"
      ;;
    c)
      printf "Are you sure you want to clear all notes? (y/n): "
      read -r confirm
      if [ "$confirm" = "y" ]; then
          echo "# Random Notes & Ideas" > "$NOTES_FILE"
          echo "Notes cleared."
      fi
      ;;
    *)
      usage
      ;;
  esac
done
