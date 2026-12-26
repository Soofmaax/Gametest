#!/usr/bin/env bash
# Capture Godot continue de la première partie avec les commandes Android.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p builds
base="$PWD/builds/Blackout-Initiation"
"${GODOT:-godot}" --disable-vsync --fixed-fps 30 --write-movie "$base.avi" \
    --script res://tests/intro_film.gd -- --touch
ffmpeg -v warning -nostdin -y -i "$base.avi" -c:v libx264 -preset veryfast -crf 20 -pix_fmt yuv420p \
    -threads 3 -c:a aac -b:a 160k -movflags +faststart "$base.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,duration "$base.mp4"
