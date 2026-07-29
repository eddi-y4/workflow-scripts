#!/bin/bash

# ==============================================================================
# ZTL ADD: Adds a file to the Zettelkasten-like system (Updated v2)
# Usage: ztl-add <filename> [optional title] [optional tags (comma separated)]
# ==============================================================================

# 1. Configuration
ROOT="${ZTL_ROOT:-.}"
FILES_DIR="$ROOT/files"
INDEX_FILE="$ROOT/index.txt"
TAGS_FILE="$ROOT/tags.txt"
TAGLIST_FILE="$ROOT/taglist.txt" # New file for a list of all tags

DELIMITER=" | " # Using pipe surrounded by spaces for better readability

# 2. Dependency & Setup Check
if [[ ! -d "$FILES_DIR" ]]; then
    echo "Creating files directory: $FILES_DIR"
    mkdir -p "$FILES_DIR"
fi

# Ensure necessary files exist
touch "$INDEX_FILE" "$TAGS_FILE" "$TAGLIST_FILE"

if [[ -z "$1" ]]; then
    echo "Usage: $(basename "$0") <file_path> [title] [tag1, tag2...]"
    exit 1
fi

TARGET_FILE="$1"
USER_TITLE="$2"
USER_TAGS="$3"

# Check if file exists
if [[ ! -f "$TARGET_FILE" ]]; then
    echo "Error: File '$TARGET_FILE' not found."
    exit 1
fi

# 3. Data Generation

# Get Absolute Path
ABS_PATH=$(readlink -f "$TARGET_FILE")

# Generate UUID (10 characters of hex)
# We use the system uuidgen, remove hyphens, and take the first 10 hex characters.
UUID=$(uuidgen | tr -d '-' | head -c 10)

# Determine Title
if [[ -n "$USER_TITLE" ]]; then
    TITLE="$USER_TITLE"
else
    # Get filename without path and extension
    FILENAME=$(basename -- "$TARGET_FILE")
    TITLE="${FILENAME%.*}"
fi

# Determine File Extension
# Get the part after the last dot. E.g., for 'file.tar.gz', EXT='gz'
# Use bash string manipulation for simplicity
EXT="${ABS_PATH##*.}"

# Sanitize Title (Strip newlines and pipe characters which would break the format)
SAFE_TITLE=$(echo "$TITLE" | tr -d '\n|')

# 4. Execution

# Hard Link Filename: uuid.ext (e.g., a1b2c3d4e5.pdf)
LINK_PATH="$FILES_DIR/$UUID"

# Create Hard Link
ln "$ABS_PATH" "$LINK_PATH.$EXT" 2>/dev/null

# Create Symbolic Links
ln -s "$ABS_PATH" "$LINK_PATH" 2>/dev/null


if [[ $? -ne 0 ]]; then
    echo "Error: Could not create hard link. This usually means the ZTL root"
    echo "and the file are on different filesystems (partitions)."
    exit 1
fi

# Update Index
# Format: Title | /path/to/file | uuid
INDEX_ENTRY="$SAFE_TITLE$DELIMITER$ABS_PATH$DELIMITER$UUID"
echo "$INDEX_ENTRY" >> "$INDEX_FILE"

# Initialize empty tag line if tags provided
CLEAN_TAGS=$(echo "$USER_TAGS" | tr ',' ' ' | xargs)
echo "$UUID: $CLEAN_TAGS" >> "$ROOT/file-tags.txt"

# Process Tags (if provided)
if [[ -n "$USER_TAGS" ]]; then
    IFS=',' read -ra TAG_ARRAY <<< "$USER_TAGS"
    for tag in "${TAG_ARRAY[@]}"; do
        # Trim whitespace
        tag=$(echo "$tag" | xargs)
        
        # 4a. Update tags.txt (tag-to-uuid mapping)
        if grep -q "^$tag:" "$TAGS_FILE"; then
            # Append UUID to the existing line
            # Note: Using sed with -i (in-place) works well but requires care with quoting
            sed -i "/^$tag:/ s/$/ $UUID/" "$TAGS_FILE"
        else
            # Create new tag line
            echo "$tag: $UUID" >> "$TAGS_FILE"
        fi

        # 4b. Update taglist.txt (list of unique tags)
        if ! grep -q "^$tag$" "$TAGLIST_FILE"; then
            echo "$tag" >> "$TAGLIST_FILE"
        fi
    done
fi

echo "File added successfully."
echo "UUID:  $UUID"
echo "Title: $TITLE"
echo "Link:  $LINK_PATH"


