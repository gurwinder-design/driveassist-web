#!/usr/bin/env bash
# Vercel install step: Vercel's build image has no Flutter, so fetch the
# pinned version (the same one the app is developed with).
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"

# Flutter unpacks its Dart SDK with unzip.
if ! command -v unzip >/dev/null 2>&1; then
  dnf install -y unzip >/dev/null
fi

if [ ! -x .flutter/bin/flutter ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git .flutter
fi

.flutter/bin/flutter config --no-analytics >/dev/null
.flutter/bin/flutter --version
