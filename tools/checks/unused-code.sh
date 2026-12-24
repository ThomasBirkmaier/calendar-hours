#!/usr/bin/env bash
# The sources of every package use each import and each declaration that is not public. A use in a
# test does not count.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR}/swift-env.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"

# Writes the compiler calls of a clean build into a log.
log_build() {
  rm -rf "$1/.build/analyze"
  mkdir -p "$1/.build"
  swift build --package-path "$1" --scratch-path "$1/.build/analyze" --force-resolved-versions \
    --verbose >"$2" 2>&1 && return
  grep 'error: ' "$2" >&2 || cat "$2" >&2
  fail "$1 does not build"
}

# The analyzer passes over a file without a word when the log names no compiler call for it.
check_unused_code() {
  local log="$1/.build/analyze.log" summary="$1/.build/analyze.txt" files analyzed
  log_build "$1" "${log}"
  swiftlint analyze --strict --config .swiftlint.yml --compiler-log-path "${log}" "$1/Sources" \
    2>"${summary}" || { tail -n 1 "${summary}" >&2; fail "the analyzer refuses $1"; }
  files="$(swift_files "$1/Sources" | wc -l | tr -d ' ')"
  analyzed="$(sed -n 's/^Done analyzing.* in \([0-9]*\) files*\.$/\1/p' "${summary}")"
  [[ "${analyzed}" == "${files}" ]] ||
    fail "$1: the build log names a compiler call for ${analyzed:-no} of ${files} files"
}

each_package check_unused_code
