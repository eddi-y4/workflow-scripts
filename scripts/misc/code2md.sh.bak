#!/bin/bash

file="$1"
ext="${file##*.}"

basename="${file%.*}"

newfile="${basename}.md"

#rm $newfile

cp "$file" "$newfile"


awk '
  /\/\/\\SM/ {flag=1; next}   # Start recording after //\SM
  /\/\/\\EM/ {flag=0; next}   # Stop recording at //\EM
  flag {printf "%s\n", $0}    # Print lines only when flag is 1
' $newfile > "temp"
mv temp $newfile

sed -i 's/^\t//' $newfile
sed -i '/\/\/\\DNI$/d; /^\/\/\\SM/d; /^\/\/\\EM/d' $newfile


awk '
  /^\/\/ / { 
    # Before printing current comment line, check if the previous block is all blank
    if (block_flag && blank_block) {
        # skip printing the blank block
    } else if (block_flag) {
        # print the buffered lines if not blank
        for(i in buffer) print buffer[i]
    }
    # Reset buffer and flags
    delete buffer
    buffer_idx=0
    block_flag=1
    blank_block=1
    print
    next
  }
  {
    # For lines that do not start with //, buffer them
    buffer[++buffer_idx] = $0
    if ($0 !~ /^[[:space:]]*$/) blank_block=0
  }
  END {
    # Print any remaining buffer at the end if not blank
    if (!blank_block) for(i in buffer) print buffer[i]
  }
' $newfile > "temp"
mv temp $newfile

awk -v ext="$ext" '
  /^\/\/ / {
    # Close code block if we were inside one
    if (inblock) { print "```"; inblock=0 }
    print                    # print comment line as-is
    next
  }
  {
    # Start code block if not already in one
    if (!inblock) { print "```" ext; inblock=1 }
    print
  }
  END {
    # Close code block at the end of file
    if (inblock) print "```"
  }
' $newfile > "temp"
mv temp $newfile

sed -i 's|^// ||' $newfile


