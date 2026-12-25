#!/usr/bin/env bash
# Every package gives all its targets the strict settings, the project of the app holds no settings,
# and all code lies where the other checks look. This needs no build, so it holds for every package
# on every system.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"

STRICT="${TOOLS_DIR}/strict-settings.swift"

# A name without a package would let the package that it meant escape. Spaces separate the names, so
# none can hold one.
check_names() {
  local name
  [[ "$1" != *" "* ]] || fail "the folder of a package has a space in its name:"$'\n'"$1"
  for name in ${APPLE_ONLY} ${FULLY_COVERED} ${ONE_BY_ONE}; do
    grep -qE "(^|/)${name}\$" <<<"$1" ||
      fail "tools/packages/list.sh names ${name}, but there is no such package"
  done
}

# SwiftPM prefers a manifest for one version of Swift, so nobody would read the checked one.
check_versions() {
  local found
  found="$(manifests 'Package@swift-*.swift')"
  [[ -z "${found}" ]] || fail "a manifest for one version of Swift escapes the check: ${found}"
}

# The settings stand at the end, so nothing after them takes them back. They replace only the
# settings for Swift; unsafe flags could also reach the compiler through those for the linker.
check_settings() {
  local manifest="$1/Package.swift" lines
  lines="$(wc -l <"${STRICT}" | tr -d ' ')"
  tail -n "${lines}" "${manifest}" | cmp -s - "${STRICT}" ||
    fail "${manifest} does not end with tools/strict-settings.swift"
  if grep -n unsafeFlags "${manifest}" | grep -vE '^[0-9]+: *//' >&2; then
    fail "${manifest} uses unsafe flags"
  fi
}

# A setting in the project beats the one in a file, where a reader looks for it.
check_project() {
  local project=App/CalendarHours.xcodeproj/project.xcproj
  if grep -nE '"[a-z-]*(settings|flags)"' "${project}" >&2; then
    fail "${project} holds settings, which belong into App/Config"
  fi
}

# Nothing builds or tests code in another place, and nothing checks code in another language. The app
# and its widget extension are one file each, so all that they do lies in the packages.
check_places() {
  local folder found places=(':(exclude)tools/strict-settings.swift'
    ':(exclude)App/CalendarHours/CalendarHoursApp.swift'
    ':(exclude)App/Widgets/WidgetsBundle.swift'
    ':(exclude,glob)App/CalendarHoursUITests/*.swift')
  for folder in $1; do
    places+=(":(exclude)${folder}/Package.swift"
      ":(exclude,glob)${folder}/Sources/*/**/*.swift" ":(exclude,glob)${folder}/Tests/*/**/*.swift")
  done
  found="$(own_files "${places[@]}" '*.swift' '*.[chmsCHMS]' '*.cc' '*.cpp' '*.cxx' '*.mm' '*.hpp' |
    tr '\0' '\n')"
  [[ -z "${found}" ]] ||
    fail "nothing checks code in these places:"$'\n'"${found}"
}

folders="$(package_folders)"
check_names "${folders}"
check_versions
for folder in ${folders}; do
  check_settings "${folder}"
done
check_project
check_places "${folders}"
