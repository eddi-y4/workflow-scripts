#!/bin/bash

# --- 1. Video Configuration ---
INPUT_FORMAT="x11grab"
INPUT_DEVICE=":0.0+0,0"     # DP-1 Offset (Top-Left)
CAPTURE_SIZE="1440x2560"    # DP-1 Resolution
FRAME_RATE="30"

# --- 2. Audio Configuration ---

# MICROPHONE (Currently set to Razer Nari Essential)
#Alternative (USB PnP Mic):"alsa_input.usb-Razer_Razer_Nari_Essential-00.mono-fallback"
MIC_DEVICE="alsa_input.usb-0c76_USB_PnP_Audio_Device-00.mono-fallback"

# DESKTOP AUDIO (Currently set to Razer Nari Essential Monitor)
# Alternative (Speakers/Built-in): "alsa_output.pci-0000_00_1b.0.analog-stereo.monitor"
DESKTOP_AUDIO_DEVICE="alsa_output.pci-0000_00_1b.0.analog-stereo.monitor"

# --- 3. Output File ---
OUTPUT_FILE="dp1_recording_$(date +%Y%m%d_%H%M%S).mkv"

echo "Starting Live Recording & Preview..."
echo "Video: $CAPTURE_SIZE"
echo "Audio Sources: Razer Mic + Razer Desktop Audio"
echo "Press 'q' in the preview window to stop."

# --- MAIN COMMAND ---

ffmpeg \
  -f "$INPUT_FORMAT" -s "$CAPTURE_SIZE" -framerate "$FRAME_RATE" -i "$INPUT_DEVICE" \
  -f pulse -i "$MIC_DEVICE" \
  -f pulse -i "$DESKTOP_AUDIO_DEVICE" \
  -filter_complex \
  "[0:v]split=2[origtop][origbottom]; \
   [origtop]crop=iw:ih/2:0:0[top]; \
   [origbottom]crop=iw:ih/2:0:ih/2[bottom]; \
   [top][bottom]hstack,split=2[v_rec][v_view]; \
   [1:a][2:a]amix=inputs=2:duration=first:dropout_transition=2,asplit=2[a_rec][a_view]" \
  -map "[v_rec]" -map "[a_rec]" \
  -c:v libx264 -crf 23 -preset veryfast -r "$FRAME_RATE" \
  -c:a aac -b:a 192k \
  "$OUTPUT_FILE" \
  -map "[v_view]" -map "[a_view]" \
  -f nut - | ffplay - \
  -window_title "Live Recording Preview" \
  -flags low_delay -fflags nobuffer
