#!/usr/bin/env bash

set -euo pipefail
IFS=$'\n\t'

INDEX_DIR="$HOME/.index"
FILES_DIR="$INDEX_DIR/files"
LINK_DIR="$INDEX_DIR/link"
LINKS_DIR="$LINK_DIR/links"
INDEX_MD="$LINK_DIR/index.md"
LINKS_TXT="$LINK_DIR/links.txt"
TASKS_DIR="$INDEX_DIR/tasks"
TAGS_DIR="$INDEX_DIR/tags"
NULL_TAG="$TAGS_DIR/null.md"
TEMPLATES_DIR="$INDEX_DIR/templates"
TASK_TEMPLATE="$TEMPLATES_DIR/tasks.md"

# Create directories
mkdir -p "$FILES_DIR" \
         "$LINKS_DIR" \
         "$TASKS_DIR" \
         "$TAGS_DIR" \
         "$TEMPLATES_DIR"

# Initialize index.md
cat > "$INDEX_MD" <<'EOF'
| Title | Path | UUID |
|-------|------|------|
EOF

# Initialize links.txt (empty)
: > "$LINKS_TXT"

# Initialize null.md
touch $NULL_TAG

# Initialize task template
cat > "$TASK_TEMPLATE" <<'EOF'
# Title
---

## Description
One-sentence heading.

---

## Subtasks 
- [ ] Subtask 1

---

## Status
- Progress: Not Started  
- Urgency: GREEN  
- Date Assigned:   
- Due Date:  

---

## Associations
- Tags  
  - 
- Links  
  - 
```bash
```
EOF

echo "Initialized .index structure:"
echo "  $FILES_DIR"
echo "  $LINK_DIR"
echo "  $LINKS_DIR"
echo "  $INDEX_MD"
echo "  $LINKS_TXT"
echo "  $TASKS_DIR"
echo "  $TAGS_DIR"
echo "  $NULL_TAG"
echo "  $TEMPLATES_DIR"
echo "  $TASK_TEMPLATE"

git init $INDEX_DIR
