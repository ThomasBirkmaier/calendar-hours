#!/usr/bin/env bash
# Runs the UI tests on this Mac, those that need two fingers or a home button left out.
# Usage: tools/mac/tests.sh <seconds>
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

LOG="${OUT}/tests.log"
RESULTS="${OUT}/tests.xcresult"
FOUND="${OUT}/attachments"

# Lets the tests keep pictures, no films, also when they pass: they show the window when nothing
# else could take a picture of it. The name of the target is the place of its settings in one form
# of the file, and the numbers are it in the other.
keep_pictures() {
  local place
  for place in CalendarHoursUITests TestConfigurations.0.TestTargets.0; do
    if plutil -extract "${place}" xml1 -o /dev/null "$1" >/dev/null 2>&1; then
      plutil -replace "${place}.SystemAttachmentLifetime" -string keepAlways "$1"
      plutil -replace "${place}.PreferredScreenCaptureFormat" -string screenshots "$1"
    fi
  done
}

# Prints the last picture of each test that failed. When tools/mac/look.sh could not go through the
# window, it prints the last two of every test: one of them shows what the test has opened.
show_tests() {
  local only=(--only-failures) last=1 file name number=0
  if [[ ! -f "${PICTURES}/month-light.jpg" ]]; then
    only=()
    last=2
  fi
  "${LIMIT}" 20 xcrun xcresulttool export attachments --path "${RESULTS}" --output-path "${FOUND}" \
    ${only[@]+"${only[@]}"} >/dev/null
  jq -r --argjson last "${last}" '.[] | .testIdentifier as $test
    | [.attachments | sort_by(.timestamp // 0)[].exportedFileName
        | select(test("[.](png|jpe?g|heic)$"; "i"))]
    | .[-$last:][] | "\(.) \($test)"' "${FOUND}/manifest.json" |
    head -n 12 | while read -r file name; do
    number=$((number + 1))
    printf 'test-%s is of %s\n' "${number}" "${name}"
    show_picture "test-${number}" "${FOUND}/${file}"
  done
}

units() {
  printf 'units with less motion: %s\n' "$1"
  defaults write com.apple.universalaccess reduceMotion -bool "$1"
  "${LIMIT}" 500 swift test --package-path "${SOURCE}/Packages/HoursUI" --disable-xctest \
    --filter 'ComingListTests|NoticeItemTests' 2>&1 | grep -E 'recorded an issue|↳|Test run|error:' |
    cut -c 1-300 || true
}
units false
units true
defaults write com.apple.universalaccess reduceMotion -bool false
tests=("${PWD}/${PRODUCTS}"/*.xctestrun)
[[ -f "${tests[0]}" ]] || fail "there are no tests to run"
keep_pictures "${tests[0]}"
status=0
(for _ in {1..40}; do
  pgrep -fl 'Calendar Hours.app/Contents/MacOS/Calendar' | cut -d ' ' -f 2- | cut -c 1-600
  sleep 2
done | sort | uniq -c) &
"${LIMIT}" "$(($1 - 30))" xcodebuild test-without-building -xctestrun "${tests[0]}" \
  -destination 'platform=macOS,arch=arm64' -resultBundlePath "${RESULTS}" \
  -parallel-testing-enabled NO -only-testing:CalendarHoursUITests/DiagnosisTests \
  -test-timeouts-enabled YES -default-test-execution-time-allowance 60 \
  -maximum-test-execution-time-allowance 60 -collect-test-diagnostics never \
  >"${LOG}" 2>&1 || status="$?"

RESULT='^Test Case .* (passed|failed|skipped)|error: |Executed [0-9]+ test|^stopped, '
if ! grep -E "${RESULT}" "${LOG}" |
  sed "s|${PWD}/${SOURCE}/||g" | awk '!seen[$0]++' | cut -c 1-400; then
  printf 'no test ran:\n'
  tail -n 40 "${LOG}" | cut -c 1-300
fi
show_tests &
wait "$!" || printf 'there are no further pictures of the tests\n'
if [[ "${status}" -ne 0 ]]; then
  # When the time was over, this one did not end.
  grep '^Test Case .* started' "${LOG}" | tail -n 1 || true
  fail "xcodebuild ended with ${status}"
fi
