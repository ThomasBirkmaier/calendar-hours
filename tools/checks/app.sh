#!/usr/bin/env bash
# The app, its widget extension and its UI tests build for iPhone and Mac without a warning, and the
# compiler gets the strict settings for each of them. The packages that need Apple frameworks are
# part of the app, so this is also their build for the iPhone. The UI tests do not run here.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"

PROJECT=App/CalendarHours.xcodeproj
PLATFORMS=(iOS macOS)

if [[ "${SYSTEM}" != Darwin ]]; then
  printf 'note: skipped here\n'
  exit
fi

# Xcode writes the project in one form, so a change of it shows only what is new.
check_form() {
  xcrun xcprojformatter --input "${PWD}/${PROJECT}" | cmp -s - "${PROJECT}/project.xcproj" ||
    fail "write the project in Xcode's form: xcrun xcprojformatter --update \"\${PWD}/${PROJECT}\""
}

# Xcode looks for App Intents in every target and warns when one cannot have any, as the UI tests. No
# setting turns that off.
NO_INTENTS='warning: Metadata extraction skipped, no AppIntents.framework dependency found$'

# A build from the start, as a step that does not run again does not repeat its warnings.
build() {
  local log="App/.build/$1.log" findings="App/.build/$1.txt" built=1
  rm -rf "App/.build/$1"
  xcodebuild build-for-testing -project "${PROJECT}" -scheme CalendarHours \
    -destination "generic/platform=$1" -derivedDataPath "App/.build/$1" \
    -onlyUsePackageVersionsFromResolvedFile CODE_SIGNING_ALLOWED=NO >"${log}" 2>&1 || built=0
  grep -vE "${NO_INTENTS}" "${log}" | grep -E -A 1 '(error|warning): ' >"${findings}" ||
    [[ "${built}" -eq 1 ]] || cp "${log}" "${findings}"
  [[ "${built}" -eq 1 && ! -s "${findings}" ]] && return
  cat "${findings}" >&2
  fail "the app does not build for $1 without a warning"
}

# Prints the options of the compiler that the strict settings of a package stand for. A line that
# this does not know stays as it is, and no call of the compiler holds it.
strict_options() {
  grep '^        [.]' "${TOOLS_DIR}/strict-settings.swift" | sed -E \
    -e 's/^ *[.]swiftLanguageMode\([.]v(.*)\),$/-swift-version \1/' \
    -e 's/^ *[.]treatAllWarnings\(as: [.]error\),$/-warnings-as-errors/' \
    -e 's/^ *[.]strictMemorySafety\(\),$/-strict-memory-safety/' \
    -e 's/^ *[.]enableUpcomingFeature\("(.*)"\),$/-enable-upcoming-feature \1/'
}

# Prints the modules that have to be in the app: its targets and the packages that only a Mac builds.
modules() {
  local folder
  for folder in App/*/*.swift; do basename "$(dirname "${folder}")"; done | sort -u
  tr ' ' '\n' <<<"${APPLE_ONLY}"
}

check_options() {
  local log="App/.build/$1.log" module call option
  for module in ${2}; do
    call="$(grep -m 1 -E "builtin-SwiftDriver -- .* -module-name ${module} " "${log}")" ||
      fail "the app for $1 does not contain ${module}"
    while IFS= read -r option; do
      [[ "${call} " == *" ${option} "* ]] || fail "${module} for $1 is built without ${option}"
    done <<<"${3}"
    [[ ! "${call}" =~ \ (-suppress-warnings|-no-warnings-as-errors|-Wwarning)\  ]] ||
      fail "${module} for $1 is built with ${BASH_REMATCH[1]}"
  done
}

# The files of the app use each import and each declaration, as those of the packages do.
check_unused_code() {
  local summary=App/.build/analyze.txt
  swiftlint analyze --strict --config .swiftlint.yml --compiler-log-path App/.build/iOS.log App \
    2>"${summary}" || { tail -n 1 "${summary}" >&2; fail "the analyzer refuses the app"; }
}

check_form
mkdir -p App/.build
jobs=()
for platform in "${PLATFORMS[@]}"; do
  build "${platform}" &
  jobs+=("$!")
done
failed=0
for job in "${jobs[@]}"; do wait "${job}" || failed=1; done
[[ "${failed}" -eq 0 ]] || exit 1

options="$(strict_options)"
modules="$(modules)"
for platform in "${PLATFORMS[@]}"; do check_options "${platform}" "${modules}" "${options}"; done
check_unused_code
