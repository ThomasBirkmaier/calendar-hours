#!/usr/bin/env bash
# The sources of every package use each import and each declaration that is not public. A use in a
# test does not count.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"
# shellcheck source=tools/analyze.sh
source "${TOOLS_DIR}/analyze.sh"

# Writes the compiler calls of a clean build into a log.
log_build() {
  rm -rf "$1/.build/analyze"
  mkdir -p "$1/.build"
  swift build --package-path "$1" --scratch-path "$1/.build/analyze" --force-resolved-versions \
    --verbose >"$2" 2>&1 && return
  grep 'error: ' "$2" >&2 || cat "$2" >&2
  fail "$1 does not build"
}

check_unused_code() {
  log_build "$1" "$1/.build/analyze.log"
  analyze "$1/Sources" "$1/.build/analyze.log"
}

each_package check_unused_code
