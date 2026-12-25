#!/usr/bin/env bash
# Every package builds without a warning and passes its tests in time zones on both sides of UTC.
# In each zone, all tests run and evaluate their expectations, and those of some packages run every
# line.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"

ZONES=(Europe/Berlin America/Los_Angeles Pacific/Auckland)

# Tests that run at the same time would lose counts, and a line that ran could look like one that no
# test runs. A build does not notice that this option is new, so it has a folder of its own.
COUNT_ALL=(-Xswiftc -Xllvm -Xswiftc -instrprof-atomic-counter-update-all)

# The compiler turns its own warnings into errors; those of SwiftPM stand at the start of a line.
# Without the last option, SwiftPM would write a missing or outdated Package.resolved itself.
build() {
  local log="$1/.build/gate.log"
  mkdir -p "$1/.build"
  if ! swift build --package-path "$1" --scratch-path "$1/.build/gate" --build-tests \
    --enable-code-coverage "${COUNT_ALL[@]}" --force-resolved-versions >"${log}" 2>&1 ||
    grep -q '^warning: ' "${log}"; then
    grep -E -A 1 '(error|warning): ' "${log}" >&2 || cat "${log}" >&2
    fail "$1 does not build without a warning"
  fi
}

# Runs the tests in a time zone. An issue that a test records as a warning, as a known one or after
# its end can leave the run green.
run_tests() {
  local log="$1/.build/tests.log" options=(--quiet)
  if [[ " ${ONE_BY_ONE} " == *" ${1##*/} "* ]]; then options+=(--no-parallel); fi
  if ! TZ="$2" swift test --skip-build "${options[@]}" --disable-xctest --package-path "$1" \
    --scratch-path "$1/.build/gate" --enable-code-coverage \
    --xunit-output "$1/.build/tests.xml" >"${log}" 2>&1 ||
    grep -qE ' recorded an? ' "${log}"; then
    cat "${log}" >&2
    fail "the tests of $1 fail or record an issue"
  fi
}

# A test that was skipped, had no case or was not found leaves the run green, so the tests that ran
# have to be those that the sources hold.
check_all_ran() {
  local results="$1/.build/tests.xml" written ran skipped
  written="$({ grep -rhE --include='*.swift' '^ *@Test([^A-Za-z]|$)' "$1/Tests" || true; } |
    wc -l | tr -d ' ')"
  ran="$(grep -c '<testcase ' "${results}" || true)"
  skipped="$(grep -B 1 '<skipped' "${results}" || true)"
  [[ -z "${skipped}" ]] || fail "$1 skipped tests:"$'\n'"${skipped}"
  [[ "${ran}" -gt 0 && "${ran}" -eq "${written}" ]] ||
    fail "$1 holds ${written} tests, but ${ran} ran"
}

check_coverage() {
  node "${TOOLS_DIR}/packages/expectations.js" "$2" "$1/Tests"
  if [[ " ${FULLY_COVERED} " == *" ${1##*/} "* ]]; then
    node "${TOOLS_DIR}/packages/coverage.js" "$2" "$1/Sources"
  fi
}

# A test may name only acceptance criteria that exist. An & in a name breaks the results that Swift
# writes.
check_references() {
  local output
  output="$(reqseq evidence enrich-junit "$1/.build/tests.xml" gate --workspace spec \
    --output "$1/.build/references.xml" 2>&1)" ||
    fail "ReqSeq refuses the name of a test:"$'\n'"${output}"
}

check_package() {
  local zone report
  build "$1"
  report="$(swift test --package-path "$1" --scratch-path "$1/.build/gate" --show-codecov-path)"
  for zone in "${ZONES[@]}"; do
    printf '  tests in %s\n' "${zone}"
    rm -f "$1/.build/tests.xml" "${report}"
    run_tests "$1" "${zone}"
    check_all_ran "$1"
    check_coverage "$1" "${report}"
  done
  check_references "$1"
}

each_package check_package
