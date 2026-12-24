# shellcheck shell=bash
# Looks for code that nothing uses. Sourced after lib.sh and packages/list.sh, never run.
set -euo pipefail
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR:?lib.sh is not loaded}/swift-env.sh"

# Refuses each import and each declaration that the Swift files in a folder do not use. The analyzer
# passes over a file without a word when the log names no compiler call for it.
# Usage: analyze <folder> <log of a clean build>
analyze() {
  local summary="${2%.log}.txt" files analyzed
  swiftlint analyze --strict --config .swiftlint.yml --compiler-log-path "$2" "$1" 2>"${summary}" ||
    { tail -n 1 "${summary}" >&2; fail "the analyzer refuses $1"; }
  files="$(swift_files "$1" | wc -l | tr -d ' ')"
  analyzed="$(sed -n 's/^Done analyzing.* in \([0-9]*\) files*\.$/\1/p' "${summary}")"
  [[ "${analyzed}" == "${files}" ]] ||
    fail "$1: the build log names a compiler call for ${analyzed:-no} of ${files} files"
}
