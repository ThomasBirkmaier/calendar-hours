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

# The machines of GitHub have less motion and no glass, unlike the Mac of most people.
show_all_effects() {
  local effect
  for effect in reduceMotion reduceTransparency; do
    defaults write com.apple.universalaccess "${effect}" -bool false || true
    printf '%s: ' "${effect}"
    defaults read com.apple.universalaccess "${effect}" || true
  done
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

# Without a certificate, the system ends an app at its start that has a right of an Apple account,
# and asks a person about the group. With invented calendars, the app needs neither of the two.
leave_out_rights() {
  local rights="${SOURCE}/App/Config/Mac.entitlements"
  /usr/libexec/PlistBuddy -c 'Delete :com.apple.security.application-groups' \
    -c 'Delete :com.apple.developer.ubiquity-kvstore-identifier' "${rights}"
  if grep 'com[.]apple[.]developer' "${rights}" >&2; then
    fail "Mac.entitlements has another right that needs an Apple account"
  fi
  change App/Config/Product.xcconfig 'REGISTER_APP_GROUPS = YES' 'REGISTER_APP_GROUPS = NO'
}

# On a Mac, XCTest taps a place and drags from it only in a Touch Bar, says its documentation, and
# an app as a whole may have no place. So the same tests click, and in the window.
let_tests_click() {
  local tests=App/CalendarHoursUITests file
  change "${tests}/InventedApp.swift" 'first[.]press(forDuration' 'first.click(forDuration'
  for file in InventedApp InventedApp+Figures HomeTests StripTouchTests SettingsTests; do
    change "${tests}/${file}.swift" '[.]tap()' '.click()'
  done
  for file in InventedApp HomeTests; do
    change "${tests}/${file}.swift" 'app[.]coordinate(' 'app.windows.firstMatch.coordinate('
  done
  # What a Mac does not show in this time, it does not show at all, and each wait costs money.
  change "${tests}/InventedApp.swift" 'patience: TimeInterval = 30' 'patience: TimeInterval = 8'
}

rm -rf "${OUT}"
mkdir -p "${SOURCE}"
git archive HEAD | tar -xf - -C "${SOURCE}"
allow_warnings
leave_out_rights
let_tests_click
printf 'In the copy that is built here:\n'
printf -- '- %s\n' 'warnings are no errors' 'the app has no group and no store in iCloud' \
  'the UI tests click where they tap on an iPhone, and wait 8 s instead of 30 s'
show_all_effects
tell_machine
