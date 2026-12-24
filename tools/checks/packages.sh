#!/usr/bin/env bash
# Every package builds without a warning, holds no unused code and passes its tests in time zones
# on both sides of UTC. The tests run every line of the packages in FULLY_COVERED.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR}/swift-env.sh"

ZONES=(Europe/Berlin America/Los_Angeles Pacific/Auckland)
FULLY_COVERED=(HoursCore)
# Only these packages need no Apple framework.
PORTABLE=(HoursCore)

contains() {
  local wanted="$1" item
  shift
  for item in "$@"; do
    if [[ "${item}" == "${wanted}" ]]; then printf 'yes'; fi
  done
}

# Every manifest ends with the strict settings, so no target escapes them.
check_manifest() {
  local lines
  lines="$(wc -l <"${TOOLS_DIR}/strict-settings.swift")"
  tail -n "${lines}" "$1/Package.swift" | cmp -s - "${TOOLS_DIR}/strict-settings.swift" ||
    fail "$1/Package.swift does not end with tools/strict-settings.swift"
}

# The analyzer reads the compiler calls of a clean build. It looks at the sources without the tests,
# so code that only a test calls counts as unused.
check_unused_code() {
  local log
  log="$(mktemp)"
  rm -rf "$1/.build/analyze"
  swift build --package-path "$1" --scratch-path "$1/.build/analyze" --verbose >"${log}" 2>&1 ||
    { grep -E '(error|warning): ' "${log}" >&2; fail "$1 does not build"; }
  swiftlint analyze --strict --quiet --config .swiftlint.yml --compiler-log-path "${log}" \
    "$1/Sources"
}

check_tests() {
  local zone
  for zone in "${ZONES[@]}"; do
    printf '  tests in %s\n' "${zone}"
    TZ="${zone}" swift test --quiet --disable-xctest --package-path "$1" --enable-code-coverage \
      --xunit-output "$1/.build/tests.xml"
  done
}

# Tests that run at the same time lose counts, so here they run one after the other.
check_coverage() {
  local report
  swift test --quiet --disable-xctest --no-parallel --package-path "$1" --enable-code-coverage
  report="$(swift test --package-path "$1" --show-codecov-path)"
  node "${TOOLS_DIR}/coverage.js" "${report}" "$1/Sources/"
}

# A test may name only acceptance criteria that exist.
check_references() {
  local results="$1/.build/tests.xml" output
  [[ -d spec ]] || return 0
  output="$(reqseq evidence enrich-junit "${results}" gate --workspace spec 2>&1)" ||
    fail "a test names an unknown acceptance criterion:"$'\n'"${output}"
}

for package in Packages/*; do
  [[ -f "${package}/Package.swift" ]] || continue
  name="${package#Packages/}"
  portable="$(contains "${name}" "${PORTABLE[@]}")"
  [[ "${SYSTEM}" == Darwin || -n "${portable}" ]] || continue
  printf '%s\n' "${name}"
  check_manifest "${package}"
  check_unused_code "${package}"
  check_tests "${package}"
  covered="$(contains "${name}" "${FULLY_COVERED[@]}")"
  if [[ -n "${covered}" ]]; then check_coverage "${package}"; fi
  check_references "${package}"
done
