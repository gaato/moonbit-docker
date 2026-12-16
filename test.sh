#!/usr/bin/env bash
# Smoke test: ./test.sh IMAGE
#
# Only exit codes are checked. The project comes from `moon new`, so the test
# does not break when upstream changes the template or the package format.
set -euo pipefail

image=${1:?usage: $0 IMAGE}
engine=${ENGINE:-$(command -v podman || command -v docker)}

# Arbitrary non-root UID: MOON_HOME must stay usable without owning it.
"$engine" run --rm --user 12345:12345 -e HOME=/tmp "$image" bash -euxc '
  cd /tmp
  moon new hello
  cd hello
  # The RC2 template has no tests. Exercise the runner on actual test code.
  echo "test \"container smoke\" { assert_eq(\"MoonBit\".length(), 7) }" > cmd/main/container_test.mbt
  moon check
  moon test
  moon test --target wasm
  moon run cmd/main
  moon run --target native cmd/main
  moon build --target native --release
  moon build --target js --release
  # Running the js output spawns the node supplied by the base image.
  moon run --target js cmd/main
  moon build --target wasm --release
'
