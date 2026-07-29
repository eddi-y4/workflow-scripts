#!/bin/bash

# --- Configuration ---
INPUT_FORMAT="x11grab"
INPUT_DEVICE=":0.0+0,0"
CAPTURE_SIZE="1440x2560"
FRAME_RATE="30"
OUTPUT_FILE="dp1_split_stitch_$(date +%Y%m%d_%H%M%S).mkv"

echo "Starting simultaneous Recording and Live Preview..."
echo "Recording to: $OUTPUT_FILE"
echo "Press 'q' in the ffplay window OR Ctrl+C in the terminal to stop."

# --- MAIN COMMAND ---
# Note: Do not add comments between lines ending with '\'

ffmpeg -f "$INPUT_FORMAT" \
       -s "$CAPTURE_SIZE" \
       -i "$INPUT_DEVICE" \
       -framerate "$FRAME_RATE" \
       -filter_complex \
       "[0:v]split=2[origtop][origbottom]; \
        [origtop]crop=iw:ih/2:0:0[top]; \
        [origbottom]crop=iw:ih/2:0:ih/2[bottom]; \
        [top][bottom]hstack,split=2[out_rec][out_view]" \
       -map "[out_rec]" \
       -c:v libx264 -crf 23 -preset veryfast \
       -r "$FRAME_RATE" \
       "$OUTPUT_FILE" \
       -map "[out_view]" \
       -f nut - | ffplay - \
       -window_title "Live Recording Preview" \
       -flags low_delay \
       -fflags nobuffer
