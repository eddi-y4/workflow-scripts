#!/bin/sh

# ============================
# Markdown Todo CLI
# ============================

# First argument is the Markdown todo file
TODO_FILE="$1"

if [ -z "$TODO_FILE" ]; then
	echo "Usage: $0 <todo.md> [options]"
	exit 1
fi

# Remove file argument so getopts sees only flags
shift

# Ensure the file exists and has headers
if [ ! -f "$TODO_FILE" ]; then
	{
		echo "# Active Tasks"
		echo ""
		echo "# Complete Tasks"
	} > "$TODO_FILE"
fi

while getopts "a:r:d:c:wh" opt; do
	case $opt in
		a)
			# Add a task under Active Tasks (after header)
			sed -i "2i- [ ] $OPTARG" "$TODO_FILE"
			echo "Added: $OPTARG"
			;;
		r)
			# Remove task at line number
			sed -i "${OPTARG}d" "$TODO_FILE"
			echo "Removed item at line $OPTARG"
			;;
		d)
			# Mark task as done:
			# 1. Capture task text
			TASK_TEXT=$(sed -n "${OPTARG}p" "$TODO_FILE" | sed 's/- \[ \] //')

			# 2. Delete from Active Tasks
			sed -i "${OPTARG}d" "$TODO_FILE"

			# 3. Append to Complete Tasks
			echo "- [x] ~~$TASK_TEXT~~" >> "$TODO_FILE"
			echo "Moved to Complete Tasks: $TASK_TEXT"
			;;
		c)
			# Clear everything but keep headers
			{
				echo "# Active Tasks"
				echo ""
				echo "# Complete Tasks"
			} > "$TODO_FILE"
			echo "Cleared everything"
			;;
		w)
			# Compile to HTML
			OUT="$HOME/Documents/todo.html"
			pandoc -s "$TODO_FILE" -o "$OUT"

			# Dark-mode color swap (hacky but effective)
			sed -i \
				-e 's/#1a1a1a/TEMP/g' \
				-e 's/#fdfdfd/#1a1a1a/g' \
				-e 's/TEMP/#fdfdfd/g' \
				"$OUT"

			echo "Wrote $OUT"
			;;
		h)
			echo "Markdown Todo CLI"
			echo ""
			echo "Usage:"
			echo "  $0 <todo.md> [options]"
			echo ""
			echo "Options:"
			echo "  -a <task>   Add a new task"
			echo "  -r <line>   Remove task at line number"
			echo "  -d <line>   Mark task at line number as done"
			echo "  -c          Clear all tasks"
			echo "  -w          Compile to HTML"
			echo "  -h          Show this help"
			;;
		\?)
			echo "Invalid option. Try '$0 <todo.md> -h'" >&2
			exit 1
			;;
	esac
done

# If no options were passed, show the list with line numbers
if [ $OPTIND -eq 1 ]; then
	bat -n "$TODO_FILE"
fi

