#!/usr/bin/env bash
# Stand-in for Vercel projects whose Root Directory is set to backend/:
# runs the real script at the top of the repo.
set -euo pipefail
export VERCEL_START_DIR="${VERCEL_START_DIR:-$PWD}"
exec bash "$(dirname "${BASH_SOURCE[0]}")/../../scripts/vercel-install.sh" "$@"
