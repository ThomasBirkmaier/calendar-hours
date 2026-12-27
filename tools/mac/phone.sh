#!/usr/bin/env bash
# Takes the pictures of the iPhone for the App Store. Only for one run on a Mac of GitHub.
# Usage: tools/mac/phone.sh <seconds>
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

PHONE="iPhone 17 Pro Max"
FOUND="${OUT}/phone"

xcrun simctl list devices available | grep iPhone || true
xcrun simctl boot "${PHONE}" || true
xcrun simctl bootstatus "${PHONE}" -b | tail -n 2
xcrun simctl status_bar "${PHONE}" override --time 9:41 --batteryState discharging \
  --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4 --operatorName ''
status=0
"${LIMIT}" "$(($1 - 200))" xcodebuild test -project "${SOURCE}/App/CalendarHours.xcodeproj" \
  -scheme CalendarHours -destination "platform=iOS Simulator,name=${PHONE}" \
  -derivedDataPath "${OUT}/phone-build" -resultBundlePath "${OUT}/phone.xcresult" \
  -onlyUsePackageVersionsFromResolvedFile -parallel-testing-enabled NO \
  -only-testing:CalendarHoursUITests/StorePictureTests >"${OUT}/phone.log" 2>&1 || status="$?"
grep -E '^Test Case .* (passed|failed)|error: ' "${OUT}/phone.log" | cut -c 1-300 | head -n 40 ||
  tail -n 40 "${OUT}/phone.log"
xcrun xcresulttool export attachments --path "${OUT}/phone.xcresult" --output-path "${FOUND}"
jq -r '.[].attachments[] | "\(.exportedFileName) \(.suggestedHumanReadableName)"' \
  "${FOUND}/manifest.json" | grep -E ' [0-9]-.*png$' | while read -r file name; do
  size="$(wc -c <"${FOUND}/${file}" | tr -d ' ')"
  printf 'picture-begin phone-%s.png %s 0\n' "${name%%_*}" "${size}"
  base64 <"${FOUND}/${file}" | tr -d '\n' | fold -w 2000
  printf '\npicture-end phone-%s.png\n' "${name%%_*}"
done
[[ "${status}" -eq 0 ]] || fail "xcodebuild ended with ${status}"
