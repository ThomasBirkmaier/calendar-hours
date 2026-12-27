#!/usr/bin/env bash
# Runs the tests of all packages and the UI tests on the last commit and writes what they show into a
# new file in spec/evidence, where ReqSeq reads it. The file names the commit. A UI test that fails is
# written down as well, and then the command fails. A run that left a test out writes nothing.
# Usage: tools/evidence.sh [name of a simulator]
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"

OUT=App/.build/evidence
SOURCE="${OUT}/source"
SIMULATOR="${1:-iPhone 17}"

# Prints the identifier of the simulator with the newest system, which stands last in the list.
find_simulator() {
  xcrun simctl list devices available |
    sed -nE "s/^ *${SIMULATOR} \\(([0-9A-F-]+)\\).*/\\1/p" | tail -n 1
}

# Runs the UI tests. What failed stands in their result, so the run goes on after a failure. When the
# app does not build, Xcode still writes a result, but one without a test.
run_ui_tests() {
  local simulator
  simulator="$(find_simulator)"
  [[ -n "${simulator}" ]] || fail "there is no simulator with the name ${SIMULATOR}"
  printf 'UI tests on the %s …\n' "${SIMULATOR}"
  # The first start takes minutes on a slow Mac, and the tests do not wait so long for it.
  xcrun simctl bootstatus "${simulator}" -b >"${OUT}/simulator.log" 2>&1 ||
    fail "the simulator does not start, see ${OUT}/simulator.log"
  xcodebuild test -project "${SOURCE}/App/CalendarHours.xcodeproj" -scheme CalendarHours \
    -destination "platform=iOS Simulator,id=${simulator}" -derivedDataPath "${OUT}/build" \
    -resultBundlePath "${OUT}/ui.xcresult" -onlyUsePackageVersionsFromResolvedFile \
    >"${OUT}/ui.log" 2>&1 || passed=false
  {
    xcrun xcresulttool get test-results tests --path "${OUT}/ui.xcresult" >"${OUT}/ui.json" &&
      grep -q '"Test Case"' "${OUT}/ui.json"
  } || fail "no UI test ran, see ${OUT}/ui.log"
}

# Puts all results into one file, each with the requirement and the version that it stands for. All
# have the same time: of two results for a criterion, ReqSeq takes the later one, and of two from the
# same time the one that failed.
collect() {
  local folders folder output files=()
  folders="$(cd "${SOURCE}" && package_folders)"
  for folder in ${folders}; do files+=("${SOURCE}/${folder}/.build/tests.xml"); done
  node "${TOOLS_DIR}/evidence/junit.js" "${OUT}/ui.json" "${files[@]}" >"${OUT}/tests.xml"
  output="$(reqseq evidence enrich-junit "${OUT}/tests.xml" "commit ${commit}" \
    --date "$1" --workspace "${SOURCE}/spec" 2>&1)" ||
    fail "ReqSeq refuses the name of a test:"$'\n'"${output}"
  printf '%s\n' "${output%%;*}"
}

# Prints the number of tests with such a result in the collected file.
# Usage: count_results <failure or skipped>
count_results() {
  grep -c "<$1" "${OUT}/tests.xml" || true
}

[[ "${SYSTEM}" == Darwin ]] || fail "only a Mac can run all tests"
# The files of earlier runs change nothing that is tested.
check_committed "the tests" ':(exclude)spec/evidence'
commit="$(git rev-parse HEAD)"
passed=true

# A copy of the commit keeps out what changes while the tests run.
rm -rf "${OUT}"
mkdir -p "${SOURCE}"
git archive "${commit}" | tar -xf - -C "${SOURCE}"
CHECK_ROOT="${PWD}/${SOURCE}" "${TOOLS_DIR}/checks/packages.sh"
run_ui_tests

# ReqSeq also writes a file when it does not know a reference, so only a good one gets to its place.
moment="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
collect "${moment}"

# Of a test that did not run, the file would say nothing. Then a test of a package that stands for the
# same criterion would hide what the UI test showed the last time.
failures="$(count_results failure)"
skipped="$(count_results skipped)"
[[ "${skipped}" -eq 0 ]] || fail "a UI test was skipped, so nothing is written"
[[ "${passed}" == true || "${failures}" -gt 0 ]] ||
  fail "Xcode stopped before the end, so nothing is written, see ${OUT}/ui.log"

file="spec/evidence/${moment//:/}-${commit:0:12}.xml"
cp "${OUT}/tests.xml" "${file}"
printf 'written: %s\n' "${file}"
[[ "${failures}" -eq 0 ]] || fail "not all UI tests pass, see ${OUT}/ui.log"
