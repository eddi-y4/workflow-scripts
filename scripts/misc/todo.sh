#!/bin/sh

# Path to your Markdown todo file
TODO_FILE="$HOME/Documents/todo.md"

# Ensure the file exists and has a header if new
if [ ! -f "$TODO_FILE" ]; then
	echo "# Tasks" > "$TODO_FILE"
fi

while getopts "a:r:d:c:wh" opt; do
	case $opt in
		a)
			# Adds a Markdown checkbox item
			sed -i "2i- [ ] $OPTARG" "$TODO_FILE"
			echo "Added: $OPTARG"
			;;
		r)
			# Removes the line (accounting for the header on line 1)
			# We add 1 to the input because Markdown files usually have a title on line 1
			sed -i "${OPTARG}d" "$TODO_FILE"
			echo "Removed item at line $OPTARG"
			;;
		d)
			# Replaces [ ] with [x] and wraps the text in ~~strikethrough~~
			#sed -i "${OPTARG}s/- \[ \] \(.*\)/- [x] ~~\1~~/" "$TODO_FILE"
			#echo "Marked item at line $OPTARG as done"
			#;;
			# 1. Capture the task text from the specific line
			TASK_TEXT=$(sed -n "${OPTARG}p" "$TODO_FILE" | sed 's/- \[ \] //')

			# 2. Delete it from the Active list
			sed -i "${OPTARG}d" "$TODO_FILE"
			
			# 3. Append it to the very end of the file under # Complete Tasks
			echo "- [x] ~~$TASK_TEXT~~" >> "$TODO_FILE"
			echo "Moved to Complete Tasks: $TASK_TEXT"
			;;
		c)
			#echo "# Tasks" > "$TODO_FILE"
			#echo "Cleared the todo list"
			echo "# Active Tasks\n\n# Complete Tasks" > "$TODO_FILE"
			echo "Cleared everything"
			;;
		w)
			# Clears the list but keeps the header
			pandoc -s $TODO_FILE -o "$HOME/Documents/todo.html"
			sed -i -e 's/#1a1a1a/TEMP/g' -e 's/#fdfdfd/#1a1a1a/g' -e 's/TEMP/#fdfdfd/g' "$HOME/Documents/todo.html"
			;;
		h)
			echo "Markdown Todo CLI Usage:"
			echo "  -a <task>: Add a new task"
			echo "  -r <line>: Remove task at line number"
			echo "  -d <line>: Mark task at line number as done (Markdown format)"
			echo "  -c:        Clear all tasks"
			echo "  -w:        Compiles to htm"
			echo "  -h:        Show this help message"
			;;
		\?)
			echo "Invalid option. Try 'todo -h'" >&2
			exit 1
			;;
	esac
done

# If no arguments are passed, display the list with line numbers
if [ $OPTIND -eq 1 ]; then
	bat -n "$TODO_FILE"
fi
