#!/usr/bin/env bash
# Vercel build step: build the web app into app/build/web.
#
# Project environment variables (Vercel › Settings › Environment Variables):
#   REVIEW_SERVER   https address of the DriveAssist review server. Without
#                   it the site gives on-device feedback only.
set -euo pipefail

# Work from the repo root, whatever folder Vercel starts in.
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# .tools/bin holds the unzip stand-in when the machine has no unzip.
export PATH="$PWD/.flutter/bin:$PWD/.tools/bin:$PATH"
cd app
flutter pub get
flutter test
flutter build web --release --dart-define=REVIEW_SERVER="${REVIEW_SERVER:-}"
