#!/usr/bin/env bash

FLAG_FILE="/tmp/herbe_notified_today"

already_notified_today() {
    if [[ -f "$FLAG_FILE" ]]; then
        last_date=$(<"$FLAG_FILE")
        [[ "$last_date" == "$(date +%F)" ]]
    else
        return 1
    fi
}

mark_notified() {
    date +%F > "$FLAG_FILE"
}

main() {
    day=$(date +%u)   # Monday=1, Sunday=7
    hour=$(date +%H)  # 24h format

    if { [[ "$day" -eq 1 ]] || [[ "$day" -eq 3 ]]; } && [[ "$hour" -eq 13 ]]; then
        if ! already_notified_today; then
            herbe "It's between 1pm and 2pm!"
            mark_notified
        fi
    fi
}

main

