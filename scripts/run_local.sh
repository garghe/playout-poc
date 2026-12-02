#!/usr/bin/env bash
# Runs the playout natively (no Docker) plus the test SRT feeds, like docker compose does.
#   scripts/run_local.sh            server + test feeds (LIVE-1/2/3)
#   FEEDS=0 scripts/run_local.sh    server only
# Stop with Ctrl-C (stops everything it started).
set -u
cd "$(dirname "$0")/.."
[ -x .venv/bin/python ] || { echo "Run the setup first (scripts/setup_macos.sh on a Mac)"; exit 1; }
[ -d ui/dist ] || { echo "UI not built: (cd ui && npm ci && npm run build)"; exit 1; }

trap 'kill 0' INT TERM EXIT
(cd backend && exec ../.venv/bin/python -m playout) &
if [ "${FEEDS:-1}" = "1" ]; then
  # give the server a few seconds to open its SRT inputs; the feeds retry anyway
  (sleep 6; exec scripts/test_feeds.sh) &
fi
sleep 3
echo
echo "  UI:   http://127.0.0.1:8080"
echo "  SRT:  srt://127.0.0.1:9000"
echo "  HLS:  http://127.0.0.1:8080/hls/master.m3u8"
echo "  (Ctrl-C to stop)"
echo
wait
