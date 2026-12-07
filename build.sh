#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
command -v cmake >/dev/null 2>&1 || {
    printf '%s\n' 'Error: CMake is required.' >&2
    exit 127
}

for bits in 32 64; do
    cmake -S "$ROOT" -B "$ROOT/build/$bits" \
        -DCMAKE_CXX_FLAGS="-m$bits" -DCMAKE_C_FLAGS="-m$bits"
    cmake --build "$ROOT/build/$bits" --parallel
    test -f "$ROOT/build/$bits/lib/lib${bits}Creamlinux.so" || {
        printf 'Error: expected %s-bit build output is missing.\n' "$bits" >&2
        exit 1
    }
done

mkdir -p "$ROOT/output"
cp "$ROOT/build/32/lib/lib32Creamlinux.so" "$ROOT/output/"
cp "$ROOT/build/64/lib/lib64Creamlinux.so" "$ROOT/output/"
cp "$ROOT/package/cream.sh" "$ROOT/package/cream_api.ini" "$ROOT/output/"
printf 'Build complete: %s\n' "$ROOT/output"
