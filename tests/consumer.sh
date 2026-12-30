#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
repo=$PWD
compiler=${1:-clang}
work=$(mktemp -d)
cleanup() {
    if [[ -d $work/app/buck-out ]]; then
        (cd "$work/app" && ./buck2 kill) || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT

copier copy --trust --defaults --vcs-ref v0.7.2 gh:buckmod/buck2-cpp-starter "$work/app"
cd "$work/app"
mkdir -p vendor/flatbuffers/tests tests
cp -R "$repo"/{.buckconfig,.buckconfig.d,BUCK,MODULE.bzl} vendor/flatbuffers/
cp "$repo/tests/upstream.bzl" vendor/flatbuffers/tests/
./buckmod add buckmod/flatbuffers --path vendor/flatbuffers --yes
./buck2 mod check

./buck2 uquery 'attrfilter(visibility, PUBLIC, flatbuffers//:)' | sed 's/^.*://' | sort > "$work/public"
diff -u <(printf '%s\n' flatbuffers flatc headers) "$work/public"
./buck2 uquery 'kind("^cxx_test$", flatbuffers//:)' > "$work/targets"
if [[ -s $work/targets ]]; then
    echo "The consumer loaded upstream FlatBuffers tests" >&2
    exit 1
fi

cp "$repo/tests/consumer.BUCK" tests/BUCK
cp "$repo"/tests/*.{cc,cpp,cppm,fbs} tests/
./buck2 test //tests: -c "cxx.compiler=$compiler" -m no_symbols -j "${JOBS:-8}" --keep-going
