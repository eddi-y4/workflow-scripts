#!/bin/bash
# ==============================================================================
# ZTL INIT: Initializes a new Zettelkasten-like file tracking system.
# Usage: ztl-init [directory_name]
# ==============================================================================

# 1. Configuration & Setup

# Determine the root directory
if [[ -n "$1" ]]; then
    ROOT_DIR="$1"
    if [[ -e "$ROOT_DIR" ]]; then
        echo "Error: Directory or file '$ROOT_DIR' already exists."
        exit 1
    fi
    mkdir -p "$ROOT_DIR"
    cd "$ROOT_DIR" || exit 1
else
    ROOT_DIR=$(pwd)
fi

echo "Initializing ZTL structure in: $ROOT_DIR"

# Define the necessary components
FILES_DIR="files"
METADATA_FILES=("index.txt" "links.txt" "tags.txt" "taglist.txt" "file-tags.txt")
GITIGNORE_FILE=".gitignore"

# 2. Create Directories and Files

# Create the 'files' directory for hard links
mkdir -p "$FILES_DIR"
echo " Created directory: $FILES_DIR"

# Create the core metadata files (if they don't exist)
for file in "${METADATA_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        touch "$file"
        echo " Created metadata file: $file"
    fi
done

# 3. Git Initialization

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Initializing Git repository..."
    git init >/dev/null 2>&1
    
    # Create the .gitignore file to exclude the 'files' directory
    echo "$FILES_DIR/" > "$GITIGNORE_FILE"
    echo " Created .gitignore to exclude $FILES_DIR/"

    # Initial Git commit
    git add .
    git commit -m "Initial ZTL structure setup" >/dev/null 2>&1
    echo " Initial Git commit created."
else
    echo "  Git repository already initialized here."
fi

echo ""
echo " ZTL Initialization Complete! "
echo "Your file structure is ready."
echo "You can now run your ZTL scripts from this directory."
echo "Make sure to add it to your PATH as ZTL_ROOT"
