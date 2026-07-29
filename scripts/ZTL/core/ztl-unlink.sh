#!/bin/bash
# ==============================================================================
# ZTL UNLINK: Remove directed links between UUIDs
# Usage: ztl-unlink <from_uuid> <to_uuid> [to_uuid ...]
# ==============================================================================

ROOT="${ZTL_ROOT:-.}"
LINKS="$ROOT/links.txt"

FROM="$1"
shift

if [[ -z "$FROM" ]]; then
    echo "Usage: $(basename "$0") <from_uuid> <to_uuid> [to_uuid ...]" >&2
    exit 1
fi

# Collect targets: args or stdin
if [[ "$#" -gt 0 ]]; then
    TARGETS=("$@")
else
    mapfile -t TARGETS
fi

if [[ "${#TARGETS[@]}" -eq 0 ]]; then
    echo "Error: No target UUIDs provided." >&2
    exit 1
fi

# Ensure FROM exists
if ! grep -q "^$FROM:" "$LINKS" 2>/dev/null; then
    echo "No outgoing links from $FROM (nothing to unlink)."
    exit 0
fi

# Build removal set
REMOVE_REGEX=$(printf '|%s' "${TARGETS[@]}")
REMOVE_REGEX="${REMOVE_REGEX:1}"

# Rewrite links.txt atomically
awk -v from="$FROM" -v rm="^(""$REMOVE_REGEX""$)" '
BEGIN { OFS=" " }
{
    split($0, parts, ":")
    src = parts[1]

    if (src != from) {
        print $0
        next
    }

    split(parts[2], links, " ")
    kept = ""

    for (i in links) {
        if (links[i] != "" && links[i] !~ rm) {
            kept = kept " " links[i]
        }
    }

    if (kept != "") {
        print src ":" kept
    }
}
' "$LINKS" > "$LINKS.tmp" && mv "$LINKS.tmp" "$LINKS"

echo "Unlinked from $FROM:"
for t in "${TARGETS[@]}"; do
    echo "  → $t"
done

# Git commit
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" add "$LINKS"
    git -C "$ROOT" commit -m "ZTL Unlink: $FROM" >/dev/null 2>&1
fi

