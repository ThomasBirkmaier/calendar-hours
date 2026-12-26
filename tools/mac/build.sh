#!/usr/bin/env bash
# Builds the app, its widget extension and its UI tests for this Mac, signed for this Mac alone.
# Usage: tools/mac/build.sh <seconds>
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

LOG="${OUT}/build.log"

# As in the check `app`: no setting turns this warning off.
NO_INTENTS='Metadata extraction skipped, no AppIntents.framework dependency found'

# Prints each finding of the compiler once, with the line that it stands in.
# Usage: tell <error or warning>
tell() {
  local found="${OUT}/$1.txt"
  sed "s|${PWD}/${SOURCE}/||g" "${LOG}" | grep -vF "${NO_INTENTS}" |
    grep -E -A 1 "(^|[ :])$1: " | grep -vx -e -- | awk '!seen[$0]++' >"${found}" || true
  printf '%s: %s\n' "$1" "$(grep -c "$1: " "${found}" || true)"
  head -n 80 "${found}" | cut -c 1-300
}

status=0
# After an error, it goes on with what does not need the file, so that one run tells as much as
# possible.
"${LIMIT}" "$(($1 - 25))" xcodebuild build-for-testing \
  -project "${SOURCE}/App/CalendarHours.xcodeproj" -scheme CalendarHours -configuration Debug \
  -destination 'platform=macOS,arch=arm64' -derivedDataPath "${OUT}/build" \
  -onlyUsePackageVersionsFromResolvedFile -showBuildTimingSummary \
  -IDEBuildingContinueBuildingAfterErrors=YES CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- \
  DEVELOPMENT_TEAM= ENABLE_HARDENED_RUNTIME=NO COMPILER_INDEX_STORE_ENABLE=NO \
  >"${LOG}" 2>&1 || status="$?"
tell error
tell warning
if [[ "${status}" -ne 0 ]]; then
  tail -n 40 "${LOG}" | cut -c 1-300
  fail "xcodebuild ended with ${status}"
fi
sed -n '/^Build Timing Summary/,$p' "${LOG}" | head -n 30 || true

codesign --verify --deep --strict "${APP}"
for part in "${APP}" "${APP}/Contents/PlugIns/Widgets.appex"; do
  printf 'rights of %s:\n' "${part##*/}"
  codesign --display --entitlements - --xml "${part}" 2>/dev/null | plutil -convert xml1 -o - - |
    sed -n 's|.*<key>\(.*\)</key>.*|  \1|p'
done
