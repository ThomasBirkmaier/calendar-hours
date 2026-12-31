#!/usr/bin/env bash
# Takes the pictures of the iPhone for the App Store.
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

# Takes the pictures of one look on one iPhone.
# Usage: shoot <name of the iPhone> <light or dark> <seconds> <name of the test>
shoot() {
  local phone log="${OUT}/$2.log" found="${OUT}/$2" status=0 file name size
  phone="$(newest "$1")"
  xcrun simctl boot "${phone}" || true
  xcrun simctl bootstatus "${phone}" -b | tail -n 2
  xcrun simctl status_bar "${phone}" override --time 9:41 --batteryState discharging \
    --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4 --operatorName ''
  # XCUIDevice has no effect on the look here.
  xcrun simctl ui "${phone}" appearance "$2"
  "${LIMIT}" "$3" xcodebuild test -project "${SOURCE}/App/CalendarHours.xcodeproj" \
    -scheme CalendarHours -destination "platform=iOS Simulator,id=${phone}" \
    -derivedDataPath "${OUT}/phone-build" -resultBundlePath "${OUT}/$2.xcresult" \
    -onlyUsePackageVersionsFromResolvedFile -parallel-testing-enabled NO \
    "-only-testing:CalendarHoursUITests/StorePictureTests/$4" >"${log}" 2>&1 || status="$?"
  printf '%s ended with %s\n' "$1" "${status}"
  if [[ "${status}" -ne 0 ]]; then wrong=1; fi
  grep -E '^Test Case .* (passed|failed)|error: ' "${log}" | cut -c 1-300 | head -n 40 ||
    tail -n 40 "${log}"
  xcrun xcresulttool export attachments --path "${OUT}/$2.xcresult" --output-path "${found}"
  jq -r '.[].attachments[] | "\(.exportedFileName) \(.suggestedHumanReadableName)"' \
    "${found}/manifest.json" | grep -E ' [0-9]-.*png$' | while read -r file name; do
    size="$(wc -c <"${found}/${file}" | tr -d ' ')"
    printf 'picture-begin phone-%s.png %s 0\n' "${name%%_*}" "${size}"
    base64 <"${found}/${file}" | tr -d '\n' | fold -w 2000
    printf '\npicture-end phone-%s.png\n' "${name%%_*}"
  done
  xcrun simctl shutdown "${phone}"
}

xcrun simctl list runtimes | grep iOS || true
shoot "iPhone 18 Pro Max" light "$(($1 * 6 / 10))" testLight
shoot "iPhone 18 Pro Max" dark "$(($1 * 3 / 10))" testDark
exit "${wrong}"
