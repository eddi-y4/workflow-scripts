#!/bin/sh

# Directory for screenshots
dir="$HOME/Images/screenshots"
mkdir -p "$dir"   # create if it doesn't exist

# Default filename
filename=$(date +'%Y-%m-%d_%H-%M-%S.png')

# Ask user for name
#input=$(echo "" | dmenu -p "Screenshot name (default: $filename):")
#[ -n "$input" ] && filename="$input"

# Ask for type
mode=$(printf "full\nwindow\nregion" | dmenu -p "Screenshot type:")

# Full path
path="$dir/$filename"

case "$mode" in
  full)
    import -window root "$path"
    ;;
  window)
    import "$path"
    ;;
  region)
    import "$path"
    ;;
  *)
    exit 1
    ;;
esac

herbe "Screenshot saved to $path"

