#!/bin/sh
set -eu
cd "$(dirname "$0")"
blender -b Deadshift.blend --python-exit-code 1 -P inspect.py
frames=$(mktemp -d)
trap 'rm -f "$frames"/shift-*.png; rmdir "$frames"' EXIT
blender -b Inspect.blend -t 4 -o "$frames/shift-" -a
ffmpeg -loglevel error -y -framerate 30 -i "$frames/shift-%04d.png" -pix_fmt yuv420p -crf 17 -movflags +faststart inspections.mp4
