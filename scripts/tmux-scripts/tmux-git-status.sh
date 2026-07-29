#!/bin/sh

# Tmux color codes
RED="#[fg=red]"
GREEN="#[fg=green]"
YELLOW="#[fg=yellow]"
BLUE="#[fg=blue]"
RESET="#[default]"

# Gruvbox colors
#RED="#[fg=167]"
#GREEN="#[fg=142]"
#YELLOW="#[fg=214]"
#BLUE="#[fg=109]"
#RESET="#[default]"

# Pane path is passed as argument from tmux
cd "$1" 2>/dev/null || exit

# Exit if not in a Git repo
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    exit
fi

# Branch name (fallback to tag or commit hash)
branch=$(git symbolic-ref --short HEAD 2>/dev/null)
if [ -z "$branch" ]; then
    branch=$(git describe --tags --always 2>/dev/null)
fi

# Ahead/Behind counts (set to 0 if no upstream)
ahead=0
behind=0
if git rev-parse --abbrev-ref @{u} >/dev/null 2>&1; then
    ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null)
    behind=$(git rev-list --count HEAD..@{u} 2>/dev/null)
fi

# File status counts
staged=$(git diff --cached --name-status 2>/dev/null | wc -l | tr -d ' ')
unstaged=$(git diff --name-status 2>/dev/null | wc -l | tr -d ' ')
untracked=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')

# Icons
branch_icon=""
ahead_icon="↑"
behind_icon="↓"
staged_icon="+"
unstaged_icon="~"
untracked_icon="?"

# Build output string
output="${BLUE}${branch_icon} ${branch}${RESET}"

if [ "$ahead" -gt 0 ]; then
    output="$output ${GREEN}${ahead_icon}${ahead}${RESET}"
fi
if [ "$behind" -gt 0 ]; then
    output="$output ${RED}${behind_icon}${behind}${RESET}"
fi
if [ "$staged" -gt 0 ]; then
    output="$output ${GREEN}${staged_icon}${staged}${RESET}"
fi
if [ "$unstaged" -gt 0 ]; then
    output="$output ${YELLOW}${unstaged_icon}${unstaged}${RESET}"
fi
if [ "$untracked" -gt 0 ]; then
    output="$output ${RED}${untracked_icon}${untracked}${RESET}"
fi

echo "$output"

