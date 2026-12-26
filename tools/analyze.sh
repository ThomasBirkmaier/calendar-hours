# shellcheck shell=bash
# Looks for code that nothing uses. Sourced after lib.sh and packages/list.sh, never run.
set -euo pipefail
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR:?lib.sh is not loaded}/swift-env.sh"

# These rules compare the files with one another, so they need all of them in one run.
COMPARING_RULES="capture_variable unused_declaration"
# Every other rule judges a file by itself and gets so many files in one run. On Linux, the analyzer
# keeps about 30 MB of each file that it has read until it ends.
FILES_IN_A_RUN=100

# Prints the other rules of the analyzer that are on, one per line.
rules_for_one_file() {
  swiftlint rules --enabled --config .swiftlint.yml | awk -F ' *[|] *' -v comparing=" $1 " '
    $2 == "identifier" { for (column = 1; column <= NF; column++) if ($column == "analyzer") kind = column }
    kind && $kind == "yes" && !index(comparing, " " $2 " ") { print $2 }'
}

# Runs rules of the analyzer on Swift files and sets `refused` when one of them finds something. The
# analyzer passes over a file without a word when the log names no compiler call for it.
# Usage: run_rules <rules> <log of a clean build> <file> …
run_rules() {
  local summary="${2%.log}.txt" files=$(($# - 2)) only=() rule analyzed
  for rule in $1; do only+=(--only-rule "${rule}"); done
  if ! swiftlint analyze --strict --config .swiftlint.yml --compiler-log-path "$2" "${only[@]}" \
    "${@:3}" 2>"${summary}"; then
    tail -n 1 "${summary}" >&2
    refused=1
    return
  fi
  analyzed="$(sed -n 's/^Done analyzing.* in \([0-9]*\) files*\.$/\1/p' "${summary}")"
  [[ "${analyzed}" == "${files}" ]] ||
    fail "the build log names a compiler call for ${analyzed:-no} of ${files} files"
}

# Refuses each import and each declaration that the Swift files in a folder do not use.
# Usage: analyze <folder> <log of a clean build>
analyze() {
  local names files=() file rules first refused=0
  names="$(swift_files "$1" | sort)"
  while IFS= read -r file; do files+=("${PWD}/${file}"); done <<<"${names}"
  rules="$(rules_for_one_file "${COMPARING_RULES}")"
  [[ -n "${rules}" ]] || fail "SwiftLint does not say which rules belong to the analyzer"
  run_rules "${COMPARING_RULES}" "$2" "${files[@]}"
  for ((first = 0; first < ${#files[@]}; first += FILES_IN_A_RUN)); do
    run_rules "${rules}" "$2" "${files[@]:first:FILES_IN_A_RUN}"
  done
  [[ "${refused}" -eq 0 ]] || fail "the analyzer refuses $1"
}
