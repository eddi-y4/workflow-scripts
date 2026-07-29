#!/bin/bash
# Usage: ztl-move.sh <uuid> <new_absolute_path>

UUID=$1
NEW_PATH=$2
INDEX="$ZTL_ROOT/index.txt"

if [[ -z "$UUID" || -z "$NEW_PATH" ]]; then
    echo "Usage: ztl-move <uuid> <new_path>" >&2
    exit 1
fi

# Apply the update
sed -i "s,^\(.*\) | .* | $UUID$,\1 | $NEW_PATH | $UUID," "$INDEX"

echo "Updated $UUID path to: $NEW_PATH"
