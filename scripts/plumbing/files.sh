#!/bin/sh
#
#[[-e "$filename" ]] && { echo $filename; exit 0; }
echo ..
find . -maxdepth 3 | awk '{print gsub(/\//,"/"), $0}' | sort -n -k1,1 -k2 | cut -d' ' -f2-
find .. -maxdepth 1 -mindepth 1 
find ../.. -maxdepth 1 -mindepth 1
