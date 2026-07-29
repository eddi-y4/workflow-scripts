#!/bin/bash
# Usage: ./script.sh file1 file2 file3 ...
# This script extracts content between //\SM and //\EM markers from multiple files,
# processes them, and concatenates all into a single combined.md output file.

output_file="out.md"
> "$output_file"   # Empty or create the output file

for file in "$@"; do
  ext="${file##*.}"
  basename="${file%.*}"
  newfile="${basename}.md"

  # Copy the original file to a temp working file
  cp "$file" "$newfile"

  # Extract content between //\SM and //\EM
  awk '
    /\/\/\\SM/ {flag=1; next}
    /\/\/\\EM/ {flag=0; next}
    flag {printf "%s\n", $0}
  ' "$newfile" > "temp"
  mv temp "$newfile"

  # Clean up special markers and remove leading tabs
  sed -i 's/^\t//' "$newfile"
  sed -i '/\/\/\\DNI$/d; /^\/\/\\SM/d; /^\/\/\\EM/d' "$newfile"

  # Remove blank code blocks between comment lines
  awk '
    /^\/\/ / {
      if (block_flag && blank_block) {
          # skip printing the blank block
      } else if (block_flag) {
          for(i in buffer) print buffer[i]
      }
      delete buffer
      buffer_idx=0
      block_flag=1
      blank_block=1
      print
      next
    }
    {
      buffer[++buffer_idx] = $0
      if ($0 !~ /^[[:space:]]*$/) blank_block=0
    }
    END {
      if (!blank_block) for(i in buffer) print buffer[i]
    }
  ' "$newfile" > "temp"
  mv temp "$newfile"

  # Format code blocks with markdown syntax highlighting
  awk -v ext="$ext" '
    /^\/\/ / {
      if (inblock) { print "```"; inblock=0 }
      print
      next
    }
    {
      if (!inblock) { print "```" ext; inblock=1 }
      print
    }
    END {
      if (inblock) print "```"
    }
  ' "$newfile" > "temp"
  mv temp "$newfile"

  # Remove comment markers from headings
  sed -i 's|^// ||' "$newfile"

  # Append processed file to the combined output
  cat "$newfile" >> "$output_file"
  echo -e "\n\n" >> "$output_file"   # Separate files with blank lines

  # Optional: remove individual .md file after concatenation
  # rm "$newfile"

  echo "Processed: $file → $newfile (appended to $output_file)"
done

echo "All files processed and concatenated into $output_file"

