#!/usr/bin/env bash
# Tells what this machine is, and makes a copy of the commit that can be built and signed here,
# without the Apple account of the project.
# Usage: tools/mac/prepare.sh
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

tell_machine() {
  sw_vers
  printf 'image %s, commit %s\n' "${ImageVersion:-unknown}" "${GITHUB_SHA:-unknown}"
  sysctl hw.ncpu hw.memsize
  df -h /
  ls -d /Applications/Xcode*.app
  printf 'used: %s\n' "${DEVELOPER_DIR:-the standard one}"
  xcodebuild -version
  xcrun swift --version 2>&1
  xcrun --sdk macosx --show-sdk-version
  system_profiler SPDisplaysDataType | grep -E 'Resolution|UI Looks' || true
  automationmodetool || true
}

# Changes a file of the copy, and refuses to go on when it does not hold what has to change.
# Usage: change <file> <text to find> <text in its place, as sed takes it>
change() {
  local file="${SOURCE}/$1"
  grep -q "$2" "${file}" || fail "$1 does not hold: $2"
  sed "s/$2/$3/g" "${file}" >"${file}.new"
  mv "${file}.new" "${file}"
}

# Another Xcode than the pinned one can warn of something else. So its warnings stand in the log,
# but end nothing.
allow_warnings() {
  local manifest
  change App/Config/Strict.xcconfig 'WARNINGS_AS_ERRORS = YES' 'WARNINGS_AS_ERRORS = NO'
  for manifest in "${SOURCE}"/Packages/*/Package.swift; do
    change "${manifest#"${SOURCE}/"}" 'treatAllWarnings(as: [.]error)' \
      'treatAllWarnings(as: .warning)'
  done
}

rm -rf "${OUT}"
mkdir -p "${SOURCE}"
git archive HEAD | tar -xf - -C "${SOURCE}"
allow_warnings
"${TOOLS_DIR}/mac/rights.sh" "${SOURCE}"
printf 'In the copy that is built here:\n'
printf -- '- %s\n' 'warnings are no errors' 'the app has no group and no store in iCloud'
"${TOOLS_DIR}/mac/effects.sh"
tell_machine
