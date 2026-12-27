#!/usr/bin/env bash
# Takes the pictures of the iPhone for the App Store, and the same ones of the iPhone that folds.
# Only for one run on a Mac of GitHub.
# Usage: tools/mac/phone.sh <seconds>
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

wrong=0

# Prints the identifier of an iPhone of the newest system, whose list comes last.
newest() {
  xcrun simctl list devices available |
    sed -nE "s/^ *$1 \\(([0-9A-F-]+)\\).*/\\1/p" | tail -n 1
}

# Takes all pictures on one iPhone.
# Usage: shoot <name of the iPhone> <beginning of the names of its pictures> <seconds>
shoot() {
  local phone log="${OUT}/$2.log" found="${OUT}/$2" status=0 file name size
  phone="$(newest "$1")"
  xcrun simctl boot "${phone}" || true
  xcrun simctl bootstatus "${phone}" -b | tail -n 2
  xcrun simctl status_bar "${phone}" override --time 9:41 --batteryState discharging \
    --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4 --operatorName ''
  # XCUIDevice has no effect on the look here.
  xcrun simctl ui "${phone}" appearance dark
  "${LIMIT}" "$3" xcodebuild test -project "${SOURCE}/App/CalendarHours.xcodeproj" \
    -scheme CalendarHours -destination "platform=iOS Simulator,id=${phone}" \
    -derivedDataPath "${OUT}/phone-build" -resultBundlePath "${OUT}/$2.xcresult" \
    -onlyUsePackageVersionsFromResolvedFile -parallel-testing-enabled NO \
    -only-testing:CalendarHoursUITests/StorePictureTests/testDark >"${log}" 2>&1 || status="$?"
  printf '%s ended with %s\n' "$1" "${status}"
  if [[ "${status}" -ne 0 ]]; then wrong=1; fi
  grep -E '^Test Case .* (passed|failed)|error: ' "${log}" | cut -c 1-300 | head -n 40 ||
    tail -n 40 "${log}"
  xcrun xcresulttool export attachments --path "${OUT}/$2.xcresult" --output-path "${found}"
  jq -r '.[].attachments[] | "\(.exportedFileName) \(.suggestedHumanReadableName)"' \
    "${found}/manifest.json" | grep -E ' [0-9]-.*png$' | while read -r file name; do
    size="$(wc -c <"${found}/${file}" | tr -d ' ')"
    printf 'picture-begin %s-%s.png %s 0\n' "$2" "${name%%_*}" "${size}"
    base64 <"${found}/${file}" | tr -d '\n' | fold -w 2000
    printf '\npicture-end %s-%s.png\n' "$2" "${name%%_*}"
  done
  xcrun simctl shutdown "${phone}"
}

xcrun simctl list runtimes | grep iOS || true
shoot "iPhone 18 Pro Max" phone "$(($1 * 6 / 10))"
# What a test can do with the iPhone that folds.
duo="$(newest 'iPhone Duo')"
xcrun simctl boot "${duo}" || true
xcrun simctl help 2>&1 | head -n 80
xcrun simctl help ui 2>&1 | head -n 60
xcrun simctl io "${duo}" enumerate 2>&1 | head -n 80
exit "${wrong}"
