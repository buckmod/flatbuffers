#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
buck=(./buck2 --isolation-dir "$compiler")
"${buck[@]}" mod check
"${buck[@]}" test //:flattests //:flattests_cpp17 -c "cxx.compiler=$compiler" -j "${JOBS:-8}" --keep-going
