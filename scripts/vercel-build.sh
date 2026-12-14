#!/usr/bin/env bash
# Vercel build step: build the web app into app/build/web.
#
# Project environment variables (Vercel › Settings › Environment Variables):
#   REVIEW_SERVER   https address of the DriveAssist review server. Without
#                   it the site gives on-device feedback only.
set -euo pipefail

START="${VERCEL_START_DIR:-$PWD}"

# Work from the repo root, whatever folder Vercel starts in.
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# .tools/bin holds the unzip stand-in when the machine has no unzip.
export PATH="$PWD/.flutter/bin:$PWD/.tools/bin:$PATH"
cd app
flutter pub get
flutter test
flutter build web --release --dart-define=REVIEW_SERVER="${REVIEW_SERVER:-}"

# If Vercel started in a subfolder, also put the site where that
# project's Output Directory (build/web or app/build/web) will look.
ROOT="$(cd .. && pwd)"
START="$(cd "$START" && pwd)"
if [ "$START" != "$ROOT" ]; then
  for out in "$START/build/web" "$START/app/build/web"; do
    if [ "$out" != "$ROOT/app/build/web" ]; then
      mkdir -p "$out" && cp -R "$ROOT/app/build/web/." "$out/"
    fi
  done
fi
