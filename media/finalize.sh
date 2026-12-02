#!/bin/bash
# Del master (1280x800, 24 fps) saca los ficheros finales. El último fotograma es igual al primero,
# así que se descarta para que el bucle no tenga un fotograma repetido.
set -euo pipefail
cd "$(dirname "$0")"
FF=tools/ffmpeg/ffmpeg; FP=tools/ffmpeg/ffprobe
M=work/master.mp4; O=out
mkdir -p $O; rm -f $O/hyades-demo.*
DUR=$($FP -v error -show_entries format=duration -of csv=p=0 $M)
N24=$(python3 -c "print(round($DUR*24)-1)")
N15=$(python3 -c "print(round($DUR*15)-1)")
N12=$(python3 -c "print(round($DUR*12)-1)")
echo "duración master: $DUR s (frames 24/15/12: $N24/$N15/$N12)"

# MP4 para iPhone: H.264 high, level 4.0, yuv420p, faststart, sin audio
$FF -y -v error -i $M -frames:v $N24 -c:v libx264 -profile:v high -level 4.0 -pix_fmt yuv420p \
  -crf 26 -preset slow -movflags +faststart -an -r 24 $O/hyades-demo.mp4

# Póster: primer fotograma
$FF -y -v error -ss 22 -i $M -vf "scale=1280:800" -frames:v 1 $O/hyades-demo-poster.png

# AVIF animado (1280x800, 15 fps)
$FF -y -v error -i $M -vf "fps=15,format=yuv420p" -frames:v $N15 -f yuv4mpegpipe work/loop15.y4m
tools/libavif/avifenc -j all -s 5 -q 80 --fps 15 work/loop15.y4m $O/hyades-demo.avif >/dev/null 2>&1
rm -f work/loop15.y4m

# WebP animado de reserva (960x600, 12 fps)
$FF -y -v error -i $M -vf "fps=12,scale=960:600:flags=lanczos" -frames:v $N12 \
  -c:v libwebp_anim -lossless 0 -q:v 70 -compression_level 6 -loop 0 -an $O/hyades-demo.webp

ls -l $O | awk 'NR>1{print $5, $9}'
