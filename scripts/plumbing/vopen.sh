#!/bin/sh

file="$1"
line="${2:-1}"

file="$(realpath "$file" 2>/dev/null)" || exit 1

if [ -n "$NVIM_SOCKET" ] && [ -S "$NVIM_SOCKET" ]; then
    nvim --server "$NVIM_SOCKET" --remote-send \
      "<Esc>:edit $file<CR>:${line}<CR>"
else
    nvim +$line "$file"
fi

