#!/usr/bin/env bash
# Tests and pictures of the large widget, for one look on a Mac of GitHub. Never goes to main.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"
set +e

DEVELOPER_DIR="/Applications/Xcode_$(<.xcode-version).app/Contents/Developer"
export DEVELOPER_DIR PICTURES=/tmp/pictures
PACKAGE=Packages/HoursUI
mkdir -p "${PICTURES}"

# Prints a file as text between two marks.
show() {
  local name="${1##*/}" size
  size="$(wc -c <"$1" | tr -d ' ')"
  printf 'file-begin %s %s\n' "${name}" "${size}"
  base64 <"$1" | tr -d '\n' | fold -w 4000
  printf '\nfile-end %s\n' "${name}"
}

build_app() {
  xcodebuild build -project App/CalendarHours.xcodeproj -scheme CalendarHours \
    -configuration Debug -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath /tmp/ios ONLY_ACTIVE_ARCH=YES ARCHS=arm64 \
    -onlyUsePackageVersionsFromResolvedFile >/tmp/ios.log 2>&1
  printf 'the app for the iPhone ended with %s\n' "$?" >/tmp/ios.end
}

test_package() {
  swift test --skip-build --disable-xctest --no-parallel --package-path "${PACKAGE}" \
    --filter 'Others|Voice' >/tmp/test.log 2>&1
  printf '=== tests ended with %s after %s s\n' "$?" "${SECONDS}"
  grep -E '✘|recorded an issue|Test run|failed|error:' /tmp/test.log | cut -c 1-900 | head -150
}

build_app &
app=$!
swift build --build-tests --package-path "${PACKAGE}" >/tmp/build.log 2>&1
code=$?
grep -E -B 6 -A 6 'error: |warning: ' /tmp/build.log | grep -v SwiftCompile | awk '!seen[$0]++' | cut -c 1-500 | head -200
printf '=== package ended with %s after %s s\n' "${code}" "${SECONDS}"
if ((code == 0)); then test_package; fi
# How the line stands with the correction, without it, and as it was before the dots.
file="${PACKAGE}/Sources/HoursUI/Home/Others/OthersRow.swift"
try_line() {
  printf '=== %s\n' "$1"
  swift build --build-tests --package-path "${PACKAGE}" 2>&1 | tail -1
  swift test --skip-build --disable-xctest --no-parallel --package-path "${PACKAGE}" --filter 'OthersLine' 2>&1 | grep -E '✘|recorded|Test run|error:' | cut -c 1-500
}
awk '/Without this the stack/ {skip = 2} skip > 0 {skip--; next} {print}' "${file}" >/tmp/row.swift
cp /tmp/row.swift "${file}"
try_line now
git checkout -q "${file}"
wait "${app}"
cat /tmp/ios.end
grep -E 'error:|warning:' /tmp/ios.log | sort -u | head -60
for file in "${PICTURES}"/*; do show "${file}"; done
printf '=== end after %s s\n' "${SECONDS}"
