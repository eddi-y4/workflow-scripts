#!/usr/bin/env bash

TARGET_DIR="${1:-.}"

# ANSI Colors
YELLOW=$'\e[1;33m'
RED=$'\e[1;31m'
BRIGHT_RED=$'\e[91m'
MAGENTA=$'\e[1;35m'
BLUE=$'\e[1;34m'
CYAN=$'\e[1;36m'
RESET=$'\e[0m'

# Strip comment syntax
strip_comments() {
    sed -E \
        -e 's/^[^:]+:[0-9]+:[[:space:]]*(\/\/|\/\*|\*|#)[[:space:]]*(.*)$/\1 \2/' \
        -e 's/^[[:space:]]+//' \
        -e 's/\*\/[[:space:]]*$//'
}

# Colorize keywords
colorize() {
    sed -E \
        -e "s/TODO/${YELLOW}TODO${RESET}/g" \
        -e "s/FIXME/${RED}FIXME${RESET}/g" \
        -e "s/FIX/${RED}FIX${RESET}/g" \
        -e "s/BUG/${BRIGHT_RED}BUG${RESET}/g" \
        -e "s/HACK/${MAGENTA}HACK${RESET}/g" \
        -e "s/NOTE/${BLUE}NOTE${RESET}/g" \
        -e "s/XXX/${CYAN}XXX${RESET}/g"
}

echo "Scanning '$TARGET_DIR' for developer notes..."
echo

grep -RIn \
    --include="*.c" --include="*.h" \
    --include="*.cpp" --include="*.hpp" \
    --include="*.py" --include="*.js" \
    --include="*.ts" --include="*.rs" \
    --include="*.go" --include="*.java" \
    --include="*.lua" --include="*.sh" \
    --include="*.txt" \
    -E "TODO|FIX|FIXME|BUG|HACK|NOTE|XXX" "$TARGET_DIR" \
    | sed -E 's/^([^:]+:[0-9]+:)[[:space:]]*(\/\/|\/\*|\*|#)[[:space:]]*(.*)$/\1 \3/' \
    | colorize\
	| grep -v "/nob.h"

