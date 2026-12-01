#!/bin/bash
# Une la parte de terminal (GIF de agg) y la de Grafana (webm de Playwright) con fundidos y
# deja el bucle listo: master 1280x800 → MP4 (iPhone), AVIF + WebP animados, póster PNG.
set -euo pipefail
cd "$(dirname "$0")"
FF=tools/ffmpeg/ffmpeg
W=work
O=out
mkdir -p $O

A_SEC=${A_SEC:-25.0}      # terminal
B_START=${B_START:-7.0}   # dónde empieza la parte útil del vídeo de Grafana
B_SEC=${B_SEC:-11.0}      # duración de Grafana
FADE=1.0
BG=0x05060b

$FF -y -v error -i $W/terminal.gif -frames:v 1 $W/first.png

PAD="scale=1280:800:force_original_aspect_ratio=decrease:flags=lanczos,pad=1280:800:(ow-iw)/2:(oh-ih)/2:$BG,fps=24,format=yuv420p,setsar=1"
OFF1=$(python3 -c "print($A_SEC-$FADE)")
OFF2=$(python3 -c "print($A_SEC+$B_SEC-$FADE-$FADE)")

$FF -y -v error -t $A_SEC -i $W/terminal.gif -ss $B_START -t $B_SEC -i $W/grafana.webm \
  -loop 1 -framerate 24 -t $FADE -i $W/first.png \
  -filter_complex "
    [0:v]$PAD,setpts=PTS-STARTPTS,fps=24[a];
    [1:v]scale=1280:800:flags=lanczos,fps=24,format=yuv420p,setsar=1,setpts=PTS-STARTPTS,fps=24[b];
    [2:v]$PAD,setpts=PTS-STARTPTS,fps=24[s];
    [a][b]xfade=transition=fade:duration=$FADE:offset=$OFF1,fps=24[ab];
    [ab][s]xfade=transition=fade:duration=$FADE:offset=$OFF2[v]" \
  -map "[v]" -c:v libx264 -crf 10 -preset slow -pix_fmt yuv420p -r 24 $W/master.mp4

$FF -hide_banner -i $W/master.mp4 -f null - 2>&1 | grep -E "Duration|frame=" | tail -2
