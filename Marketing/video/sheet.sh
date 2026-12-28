#!/bin/sh
# Contact sheet of stills: sh sheet.sh episode-2.json out.png 0.5 3.4 ...
set -e
ep=$1; out=$2; shift 2
dir=$(mktemp -d); STILLS=$dir node make.js "$ep" "$@"
i=0; for t in "$@"; do mv "$dir/still-$t.png" "$dir/$(printf %03d $i).png"; i=$((i+1)); done
rows=$(( (i + 5) / 6 ))
ffmpeg -y -loglevel error -i "$dir/%03d.png" -vf "scale=330:-1,tile=6x$rows" -frames:v 1 "$out"
rm -r "$dir"
