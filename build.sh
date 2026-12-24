#!/bin/bash

# Stamp redirect.html into every address the old site had. 404.html covers the rest.
#
# Usage: bash build.sh <out>      run from the repository root
set -euo pipefail
OUT="${1:?usage: build.sh <out>}"

mkdir -p "$OUT"
sed 's|{{path}}||' redirect.html | tee "$OUT/index.html" >"$OUT/404.html"
for dir in dodo-ios dodo-android drinkit-ios drinkit-android mydodo; do
  mkdir -p "$OUT/$dir"
  sed "s|{{path}}|$dir/|" redirect.html >"$OUT/$dir/index.html"
done
