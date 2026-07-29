#!/bin/bash

# Input string examples: 
# "src/MapGenerator.cpp:176:26:" or "src/main.c:10"

RAW_INPUT=$1

# 1. Clean the input
# Remove trailing colon if present
CLEAN_INPUT=${RAW_INPUT%:}

# 2. Extract File and Line
# Cut based on colon delimiter
FILE=$(echo "$CLEAN_INPUT" | cut -d':' -f1)
LINE=$(echo "$CLEAN_INPUT" | cut -d':' -f2)

# Verify the file actually exists to prevent errors
if [ ! -f "$FILE" ]; then
    tmux display-message "File not found: $FILE"
    exit 1
fi

# 3. Find if nvim is running in the current window
# We list panes, look for the command 'nvim', and get the pane ID
TARGET_PANE=$(tmux list-panes -F "#{pane_id} #{pane_current_command}" | grep "nvim" | awk '{print $1}' | head -n 1)

if [ -n "$TARGET_PANE" ]; then
    # --- Scenario A: Nvim is running ---
    # 1. Focus the nvim pane
    tmux select-pane -t "$TARGET_PANE"
    
    # 2. Send keys to nvim to open the file at the line
    # We send <Esc> first to ensure we aren't in insert mode
    tmux send-keys -t "$TARGET_PANE" Escape ":e +$LINE $FILE" Enter
    
    # Optional: Center the screen on that line (zz)
    tmux send-keys -t "$TARGET_PANE" "zz"
else
    # --- Scenario B: Nvim is NOT running ---
    # Open nvim with the file and line number
    tmux new-window "nvim +$LINE $FILE"
    # OR, if you want it in a split instead of a new window:
    # tmux split-window -h "nvim +$LINE $FILE"
fi
