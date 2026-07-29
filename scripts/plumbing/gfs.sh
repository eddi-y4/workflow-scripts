#!/bin/sh

tmux show-buffer | ~/scripts/plumbing/glob_file.sh #|tr '\n' ' '
