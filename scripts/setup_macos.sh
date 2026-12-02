#!/usr/bin/env bash
# One-time native setup on macOS (no Docker): Homebrew packages, Python venv,
# sample media and the UI build. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

command -v brew >/dev/null || { echo "Homebrew is required: see https://brew.sh"; exit 1; }

echo "==> Installing Homebrew packages (GStreamer with plugins + Python bindings, ffmpeg, Node)"
brew install gstreamer pygobject3 ffmpeg node

echo "==> Finding a Homebrew Python that can load GStreamer"
PY=""
for v in 3.14 3.13 3.12; do
  p="$(brew --prefix)/opt/python@$v/bin/python$v"
  if [ -x "$p" ] && "$p" -c "import gi; gi.require_version('Gst','1.0'); gi.require_version('GstMpegts','1.0'); from gi.repository import Gst" 2>/dev/null; then
    PY="$p"; break
  fi
done
if [ -z "$PY" ]; then
  echo "No Homebrew Python could import GStreamer (gi / Gst / GstMpegts)."
  echo "Try: brew reinstall gstreamer pygobject3   then run this script again."
  exit 1
fi
echo "    using $PY"

echo "==> Creating .venv (with access to the Homebrew GStreamer bindings)"
"$PY" -m venv --system-site-packages .venv
.venv/bin/pip install -q --upgrade pip
.venv/bin/pip install -q -r backend/requirements.txt

echo "==> Checking every GStreamer element the playout needs"
(cd backend && ../.venv/bin/python -c "from playout.engine.gst import check_elements; check_elements(); print('    all elements present')")

echo "==> Sample media"
scripts/make_sample_media.sh

echo "==> Building the UI"
(cd ui && npm ci --no-audit --no-fund && npm run build)

echo
echo "Done. Start it with:  scripts/run_local.sh"
