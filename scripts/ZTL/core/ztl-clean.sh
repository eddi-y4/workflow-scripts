#!/bin/bash
set -euo pipefail

# ==============================================================================
# ZTL CLEAN
# Repairs moved files and rebuilds derived indexes.
# Interactive by design.
#
# Usage: ztl-clean.sh [--dry-run]
# ==============================================================================

ROOT="${ZTL_ROOT:-$(pwd)}"

INDEX="$ROOT/index.txt"
FILE_TAGS="$ROOT/file-tags.txt"
TAGS="$ROOT/tags.txt"
FILES_DIR="$ROOT/files"

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

log() {
	echo "[ztl-clean] $*" >&2
}

doit() {
	if $DRY_RUN; then
		echo "DRY-RUN: $*" >&2
	else
		eval "$@"
	fi
}

inode_of() {
	stat -c '%i' "$1" 2>/dev/null || return 1
}

# ------------------------------------------------------------------------------
# Phase 1: Detect moved / missing files
# ------------------------------------------------------------------------------

log "Scanning index.txt for missing paths"

while IFS='|' read -r title path uuid; do
	title="$(echo "$title" | xargs)"
	path="$(echo "$path" | xargs)"
	uuid="$(echo "$uuid" | xargs)"


	[[ -z "$uuid" ]] && continue

  # Path still valid → nothing to do
  if [[ -e "$path" ]]; then
	  continue
  fi

  anchor="$(ls "$FILES_DIR/$uuid."* 2>/dev/null | head -n 1)"

  echo
  echo "------------------------------------------------------------"
  echo "Missing file detected"
  echo "Title : $title"
  echo "UUID  : $uuid"
  echo "LINK  : $anchor"
  echo "Path  : $path"
  echo "------------------------------------------------------------"

  #anchor="$FILES_DIR/$uuid"

  if [[ ! -e "$anchor" ]]; then
	  echo "WARNING: Canonical anchor files/$uuid is missing."
	  echo "This may indicate corruption or prior manual deletion."
  else
	  inode="$(inode_of "$anchor")"
	  echo "Canonical content still exists (inode $inode)."
  fi

  echo
  echo "Choose an action:"
  echo "  [s] Search for moved file"
  echo "  [i] Ignore (leave index unchanged)"
  echo "  [d] Delete from ZTL (via ztl-rm)"
  echo

  read -r choice < /dev/tty

  case "$choice" in
	  s|S)
		  if [[ ! -e "$anchor" ]]; then
			  echo "Cannot search: missing canonical anchor."
			  continue
		  fi

		  read -rp "Search starting directory: " start < /dev/tty
		  [[ -z "$start" ]] && continue

		  echo "Searching for inode $inode under $start (excluding files/)..."

		  mapfile -t matches < <(
			  find "$start" \
				  -path "$FILES_DIR" -prune -o \
				  -inum "$inode" -print 2>/dev/null
			  )

			  if [[ "${#matches[@]}" -eq 0 ]]; then
				  echo "No matching file found."
				  continue
			  fi

			  echo
			  echo "Matches found:"
			  for i in "${!matches[@]}"; do
				  printf "  [%d] %s\n" "$i" "${matches[$i]}"
			  done

			  read -rp "Select number to use (or empty to cancel): " sel < /dev/tty
			  [[ -z "$sel" ]] && continue
			  [[ ! "$sel" =~ ^[0-9]+$ ]] && continue
			  [[ "$sel" -ge "${#matches[@]}" ]] && continue

				  newpath="${matches[$sel]}"

				  echo
				  echo "Update index and relink symlink to:"
				  echo "  $newpath"
				  read -rp "Confirm? [y/N] " confirm < /dev/tty

				  if [[ "$confirm" =~ ^[yY]$ ]]; then
					  # Update index.txt
					  # TODO call scripts withput havinf to use paths
					  ~/scripts/ZTL/core/ztl-move.sh $uuid $newpath
		# Relink symlink
		link="$FILES_DIR/$uuid"
		doit "rm -f '$link'"
		doit "ln -s '$newpath' '$link'"

		log "Updated path and relinked files/$uuid"
				  fi
				  ;;
			  d|D)
				  read -rp "Really delete UUID $uuid from ZTL? [y/N] " confirm < /dev/tty
				  if [[ "$confirm" =~ ^[yY]$ ]]; then
					  ~/scripts/ZTL/core/ztl-rm.sh $uuid
				  fi
				  ;;
			  *)
				  log "Ignoring $uuid"
				  ;;
		  esac

	  done < "$INDEX"

# ------------------------------------------------------------------------------
# Phase 2: Rebuild tags.txt from file-tags.txt
# ------------------------------------------------------------------------------

log "Rebuilding tags.txt from file-tags.txt"

if $DRY_RUN; then
	echo "DRY-RUN: rebuild $TAGS" >&2
else
	awk -F':' '
	{
		uuid=$1
		for (i=2; i<=NF; i++) {
			split($i, tags, " ")
			for (t in tags)
				if (tags[t] != "")
					map[tags[t]] = map[tags[t]] " " uuid
				}
		}
	END {
		for (tag in map)
			print tag ":" map[tag]
		}
	' "$FILE_TAGS" | sort > "$TAGS"
				fi

				log "ztl-clean complete"

