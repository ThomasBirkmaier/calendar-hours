#!/usr/bin/env bash
# Runs the UI tests on an iPhone of the simulator and takes pictures of the app in several sizes of
# text, for one run on a Mac of GitHub. Never goes to main.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"
# Whatever fails, the next step still tells something.
set +e

[[ "${SYSTEM}" == Darwin && "${RUNNER_ENVIRONMENT:-}" == github-hosted ]] ||
  fail "this runs only on a Mac of GitHub"
DEVELOPER_DIR="/Applications/Xcode_$(<.xcode-version).app/Contents/Developer"
export DEVELOPER_DIR

WORK=App/.build/phone
RESULT='^Test Case .* (passed|failed|skipped)|error: |Executed [0-9]+ test|^stopped, '
LOOK=Packages/HoursUI/Sources/HoursUI/Look/Look.swift
failed=""

step() {
  printf '=== %s s: %s\n' "${SECONDS}" "$1"
}

# Prints the identifier of an iPhone with the newest system, which stands last in the list.
find_phone() {
  xcrun simctl list devices available | sed -nE "s/^ *$1 \\(([0-9A-F-]+)\\).*/\\1/p" | tail -n 1
}

# Builds the app, a second time when the tool that makes the icon has crashed.
# Usage: build <name of the log>
build() {
  local code
  for _ in 1 2; do
    "${LIMIT}" 1500 xcodebuild build-for-testing \
      -project App/CalendarHours.xcodeproj -scheme CalendarHours -configuration Debug \
      -destination "platform=iOS Simulator,id=${PHONE}" \
      -derivedDataPath "${WORK}/build" -onlyUsePackageVersionsFromResolvedFile \
      -IDEBuildingContinueBuildingAfterErrors=YES COMPILER_INDEX_STORE_ENABLE=NO \
      >"${WORK}/$1.log" 2>&1
    code="$?"
    if [[ "${code}" -eq 0 ]] || grep -q '[.]swift:.* error: ' "${WORK}/$1.log"; then break; fi
    tail -n 20 "${WORK}/$1.log" | cut -c 1-400
  done
  step "$1 ended with ${code}"
  grep -E -A 2 '(error|warning): ' "${WORK}/$1.log" | sed "s|${PWD}/||g" | awk '!seen[$0]++' |
    cut -c 1-400 | head -n 90
  return "${code}"
}

# Runs all UI tests of the iPhone.
run_tests() {
  local tests=("${WORK}/build/Build/Products"/*.xctestrun) status
  "${LIMIT}" 2100 xcodebuild test-without-building -xctestrun "${tests[0]}" \
    -destination "platform=iOS Simulator,id=${PHONE}" -parallel-testing-enabled NO \
    -resultBundlePath "${WORK}/ui.xcresult" -collect-test-diagnostics never \
    >"${WORK}/ui.log" 2>&1
  status="$?"
  step "the tests ended with ${status}"
  grep -E "${RESULT}" "${WORK}/ui.log" | sed "s|${PWD}/||g" | cut -c 1-900 | head -n 150
  [[ "${status}" -eq 0 ]] || failed+=" tests"
}

# Lets the app also tell how much the system scales a length of 1 and one of 1,000.
add_probe() {
  python3 - "${LOOK}" <<'PY'
import sys

path = sys.argv[1]
text = open(path).read()
text = text.replace("import SwiftUI", "import Foundation\nimport SwiftUI", 1)
text = text.replace(
    "    @ScaledMetric\n    private var text",
    "    @ScaledMetric\n    private var short = 1.0\n    @ScaledMetric\n    private var text",
    1,
)
text = text.replace(
    "            .environment(\\.textScale, text / TextScale.length)\n",
    "            .environment(\\.textScale, text / TextScale.length)\n"
    "            .onAppear {\n"
    "                let line = \"probe short \\(short) text \\(text)\\n\"\n"
    "                FileHandle.standardError.write(Data(line.utf8))\n"
    "            }\n",
    1,
)
open(path, "w").write(text)
PY
}

# Takes pictures of the app in the given sizes of text.
# Usage: look <identifier of an iPhone> <name> <size> …
look() {
  local phone="$1" name="$2" size
  shift 2
  for size in "$@"; do
    xcrun simctl terminate "${phone}" "${BUNDLE}" >/dev/null 2>&1
    : >"${PWD}/${WORK}/probe.txt"
    "${LIMIT}" 60 xcrun simctl launch "--stderr=${PWD}/${WORK}/probe.txt" "${phone}" "${BUNDLE}" \
      -invented 2026-10-14 -AppleLocale en_GB \
      -UIPreferredContentSizeCategoryName "UICTContentSizeCategory${size}"
    sleep 8
    printf '%s %s: ' "${name}" "${size}"
    grep probe "${WORK}/probe.txt" | sort -u
    xcrun simctl io "${phone}" screenshot "${WORK}/${name}-${size}.png" >/dev/null 2>&1
    show_picture "${name}-${size}" "${WORK}/${name}-${size}.png"
  done
}

mkdir -p "${OUT}" "${WORK}"
PHONE="$(find_phone 'iPhone 17')"
LARGE="$(find_phone 'iPhone 17 Pro Max')"
[[ -n "${PHONE}" ]] || fail "there is no iPhone 17"
"${LIMIT}" 1500 xcrun simctl bootstatus "${PHONE}" -b >"${WORK}/boot.log" 2>&1 &
boot="$!"

step "the build"
build first
code="$?"
[[ "${code}" -eq 0 ]] || exit 1
wait "${boot}"
step "the tests"
run_tests

step "the pictures"
add_probe
build second
code="$?"
if [[ "${code}" -eq 0 ]]; then
  app="${WORK}/build/Build/Products/Debug-iphonesimulator/Calendar Hours.app"
  BUNDLE="$(plutil -extract CFBundleIdentifier raw "${app}/Info.plist")"
  xcrun simctl install "${PHONE}" "${app}"
  look "${PHONE}" iphone17 L XL XXL
  if [[ -n "${LARGE}" ]]; then
    xcrun simctl shutdown "${PHONE}"
    "${LIMIT}" 600 xcrun simctl bootstatus "${LARGE}" -b >"${WORK}/large.log" 2>&1
    xcrun simctl install "${LARGE}" "${app}"
    look "${LARGE}" promax XL
  fi
else
  failed+=" pictures"
fi
step "the end; not passed:${failed:- none}"
[[ -z "${failed}" ]]
