#!/usr/bin/env bash
# Lancer sous X11 avec les ressources déjà importées.
set -euo pipefail
cd "$(dirname "$0")/.."
line=${1:-A}
[[ "$line" == A || "$line" == B ]]
mkdir -p builds
base="$PWD/builds/Blackout-$line"
"${GODOT:-godot}" --disable-vsync --fixed-fps 20 --write-movie "$base.avi" --script res://tests/film.gd -- "$line"
ffmpeg -v warning -nostdin -y -i "$base.avi" -c:v libx264 -preset veryfast -crf 24 -pix_fmt yuv420p -threads 3 -c:a aac -b:a 160k -movflags +faststart "$base.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,duration "$base.mp4"
