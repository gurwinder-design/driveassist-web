#!/usr/bin/env bash
# Vercel install step: Vercel's build image has no Flutter, so fetch the
# pinned version (the same one the app is developed with). Needs only bash
# and python3; uses git and unzip when present.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
# Work from the repo root, whatever folder Vercel starts in.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

have() { command -v "$1" >/dev/null 2>&1; }
for tool in git unzip curl python3 tar; do
  echo "tool $tool: $(command -v "$tool" || echo missing)"
done

# Flutter unpacks its Dart SDK and web tools with `unzip`. Without one,
# put a Python stand-in on the PATH (vercel-build.sh adds it too).
mkdir -p "$ROOT/.tools/bin"
export PATH="$ROOT/.tools/bin:$PATH"
if ! have unzip; then
  printf '#!/usr/bin/env bash\nexec python3 "%s/scripts/unzip.py" "$@"\n' "$ROOT" > "$ROOT/.tools/bin/unzip"
  chmod +x "$ROOT/.tools/bin/unzip"
  echo "Using the Python unzip stand-in."
fi

if [ ! -x .flutter/bin/flutter ]; then
  if have git; then
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git .flutter
  else
    echo "git missing: downloading the Flutter release archive instead (about 1.5 GB)."
    python3 - "$FLUTTER_VERSION" <<'PY'
import sys, tarfile, urllib.request
url = f"https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_{sys.argv[1]}-stable.tar.xz"
with urllib.request.urlopen(url) as r, tarfile.open(fileobj=r, mode="r|xz") as t:
    t.extractall(".")
PY
    mv flutter .flutter
  fi
fi

.flutter/bin/flutter config --no-analytics >/dev/null
.flutter/bin/flutter --version
