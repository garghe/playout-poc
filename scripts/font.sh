# Sourced by the media/test scripts: sets FONT to a bold TTF that exists on this machine
# (Linux: DejaVu via fontconfig; macOS: Arial Bold from the system fonts).
FONT=""
for f in "$(fc-match -f '%{file}' 'DejaVu Sans:bold' 2>/dev/null)" \
         /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf \
         "/System/Library/Fonts/Supplemental/Arial Bold.ttf" \
         "/Library/Fonts/Arial Bold.ttf"; do
  if [ -n "$f" ] && [ -f "$f" ]; then FONT="$f"; break; fi
done
[ -n "$FONT" ] || { echo "no usable font found for ffmpeg drawtext" >&2; exit 1; }
