#!/bin/bash

# --- Usage and Input Validation ---

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <input_video_file>"
    echo "Example: $0 my_original_video.mp4"
    exit 1
fi

INPUT_FILE="$1"
# Create the output filename by adding a suffix "_split_stitched"
OUTPUT_FILE="${INPUT_FILE%.*}_split_stitched.${INPUT_FILE##*.}"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found!"
    exit 1
fi

# --- FFmpeg Command Execution ---

echo "Starting video processing..."
echo "Input: $INPUT_FILE"
echo "Output: $OUTPUT_FILE"

ffmpeg -i "$INPUT_FILE" \
-filter_complex \
"[0:v]crop=iw:ih/2:0:0[top]; \
[0:v]crop=iw:ih/2:0:ih/2[bottom]; \
[top][bottom]hstack" \
-map 0:a? \
-c:v libx264 -crf 23 -preset veryfast \
"$OUTPUT_FILE"

if [ $? -eq 0 ]; then
    echo "Processing complete! Output saved to: $OUTPUT_FILE"
else
    echo "FFmpeg failed to process the video."
fi
