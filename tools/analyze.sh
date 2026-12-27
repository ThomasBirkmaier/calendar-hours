# shellcheck shell=bash
# Looks for code that nothing uses. Sourced after lib.sh and packages/list.sh, never run.
set -euo pipefail
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR:?lib.sh is not loaded}/swift-env.sh"

# These rules compare the files with one another, so they need all of them in one run.
COMPARING_RULES="capture_variable unused_declaration"
# Every other rule judges a file by itself and gets so many files in one run. On Linux, the analyzer
# keeps about 30 MB of each file that it has read until it ends.
FILES_IN_A_RUN=50
# A run for the other rules uses one processor.
RUNS_AT_A_TIME=2

# Prints the other rules of the analyzer that are on, one per line.
rules_for_one_file() {
  swiftlint rules --enabled --config .swiftlint.yml | awk -F ' *[|] *' -v comparing=" $1 " '
    $2 == "identifier" { for (column = 1; column <= NF; column++) if ($column == "analyzer") kind = column }
    kind && $kind == "yes" && !index(comparing, " " $2 " ") { print $2 }'
}

# Runs rules of the analyzer on Swift files. It passes over a file without a word when the log names
# no compiler call for it.
# Usage: run_rules <rules> <log of a clean build> <number of the run> <file> …
run_rules() {
  local summary="${2%.log}.$3.txt" files=$(($# - 3)) only=() rule analyzed
  for rule in $1; do only+=(--only-rule "${rule}"); done
  if ! swiftlint analyze --strict --config .swiftlint.yml --compiler-log-path "$2" "${only[@]}" \
    "${@:4}" 2>"${summary}"; then
    tail -n 1 "${summary}" >&2
    return 1
  fi
  analyzed="$(sed -n 's/^Done analyzing.* in \([0-9]*\) files*\.$/\1/p' "${summary}")"
  [[ "${analyzed}" == "${files}" ]] ||
    fail "the build log names a compiler call for ${analyzed:-no} of ${files} files"
}

# Refuses each import and each declaration that the Swift files in a folder do not use.
# Usage: analyze <folder> <log of a clean build> [<end of the names that this build leaves out>]
analyze() {
  local folder names files=() file rules first runs=() ended=0 refused=0
  # The log names the files without symbolic links.
  folder="$(pwd -P)"
  names="$(swift_files "$1" | sort)"
  while IFS= read -r file; do
    [[ -n "${3:-}" && "${file}" == *"$3" ]] || files+=("${folder}/${file}")
  done <<<"${names}"
  rules="$(rules_for_one_file "${COMPARING_RULES}")"
  [[ -n "${rules}" ]] || fail "SwiftLint does not say which rules belong to the analyzer"

  run_rules "${COMPARING_RULES}" "$2" 0 "${files[@]}" &
  runs=("$!")
  for ((first = 0; first < ${#files[@]}; first += FILES_IN_A_RUN)); do
    if ((${#runs[@]} - ended >= RUNS_AT_A_TIME)); then
      wait "${runs[ended]}" || refused=1
      ended=$((ended + 1))
    fi
    run_rules "${rules}" "$2" "${#runs[@]}" "${files[@]:first:FILES_IN_A_RUN}" &
    runs+=("$!")
  done
  for ((; ended < ${#runs[@]}; ended++)); do wait "${runs[ended]}" || refused=1; done
  [[ "${refused}" -eq 0 ]] || fail "the analyzer refuses $1"
}
