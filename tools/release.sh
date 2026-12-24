#!/usr/bin/env bash
# Makes the app for the iPhone as TestFlight takes it, from the newest state of the main branch, and
# uploads it only when asked. TestFlight gives the build to nobody outside of the team.
# Usage: tools/release.sh [--upload]
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

OUT=App/.build/release
# Where the tools of Apple look for keys, too.
ACCESS="${HOME}/.appstoreconnect"

# A build comes from the newest state that everybody can read on the main branch.
check_state() {
  local changes newest
  changes="$(git status --porcelain --untracked-files=normal)"
  [[ -z "${changes}" ]] || fail "commit or remove these changes before a release:"$'\n'"${changes}"
  git fetch --quiet origin main
  newest="$(git rev-parse FETCH_HEAD)"
  [[ "${commit}" == "${newest}" ]] ||
    fail "a release needs the newest main branch: git switch --detach origin/main"
}

# The checks on GitHub ran on another system than this one.
check_results() {
  local results
  results="$(gh api "repos/{owner}/{repo}/commits/${commit}/check-runs" \
    --jq '.check_runs[] | "\(.name): \(.conclusion // .status)"')"
  [[ -n "${results}" ]] || fail "GitHub has not checked this commit"
  if grep -v ': success$' <<<"${results}" >&2; then fail "GitHub has not passed this commit"; fi
}

# Every commit on the main branch raises the number, and the same commit always has the same one. So
# it needs no memory, and Apple refuses a second upload of the same state.
build_number() {
  local shallow
  shallow="$(git rev-parse --is-shallow-repository)"
  [[ "${shallow}" == false ]] ||
    fail "fetch the whole history, it gives the build its number: git fetch --unshallow"
  git rev-list --count HEAD
}

# Prints a value for the access to App Store Connect, from the environment or from a file with lines
# like ASC_KEY_ID=… next to the keys.
credential() {
  local value="${!1:-}"
  if [[ -z "${value}" ]]; then
    value="$(sed -n "s/^$1=//p" "${ACCESS}"/*.env | tr -d "\"' ")"
  fi
  [[ "${value}" =~ ^[0-9A-Za-z-]+$ ]] || fail "set $1, or write it once into ${ACCESS}/<name>.env"
  printf '%s\n' "${value}"
}

# Runs a step of Xcode, signed in with the key, so that Apple signs the app and no certificate has
# to lie on this Mac. The log names the key but does not hold it.
# Usage: signed <name of the step> <argument of xcodebuild> …
signed() {
  local log="${OUT}/$1.log"
  printf '%s …\n' "$1"
  shift
  xcodebuild "$@" -allowProvisioningUpdates -authenticationKeyPath "${key}" \
    -authenticationKeyID "${key_id}" -authenticationKeyIssuerID "${issuer}" >"${log}" 2>&1 && return
  grep 'error: ' "${log}" >&2 || tail -n 20 "${log}" >&2
  fail "Xcode did not finish, see ${log}"
}

[[ "${SYSTEM}" == Darwin ]] || fail "only a Mac can build the app"
[[ $# -eq 0 || "$*" == --upload ]] || fail "usage: tools/release.sh [--upload]"
commit="$(git rev-parse HEAD)"
check_state
check_results
number="$(build_number)"
key_id="$(credential ASC_KEY_ID)"
issuer="$(credential ASC_ISSUER_ID)"
key="${ACCESS}/private_keys/AuthKey_${key_id}.p8"
[[ -f "${key}" ]] || fail "there is no key of this ID in ${ACCESS}/private_keys"
"${TOOLS_DIR}/gate.sh"

# Xcode takes in whole folders. A copy of the commit alone keeps out what Git ignores, such as a
# key, and what has changed while the gate ran.
rm -rf "${OUT}"
mkdir -p "${OUT}/source"
git archive "${commit}" | tar -xf - -C "${OUT}/source"
signed archive archive -project "${OUT}/source/App/CalendarHours.xcodeproj" -scheme CalendarHours \
  -configuration Release -destination generic/platform=iOS -derivedDataPath "${OUT}/build" \
  -archivePath "${OUT}/CalendarHours.xcarchive" -onlyUsePackageVersionsFromResolvedFile \
  CURRENT_PROJECT_VERSION="${number}"
signed export -exportArchive -archivePath "${OUT}/CalendarHours.xcarchive" \
  -exportOptionsPlist "${OUT}/source/App/Config/ExportOptions.plist" -exportPath "${OUT}/export"
app="${OUT}/export/Calendar Hours.ipa"
printf 'build %s of %s: %s\n' "${number}" "${commit}" "${app}"

if [[ "$*" == --upload ]]; then
  xcrun altool --upload-package "${app}" --wait --api-key "${key_id}" --api-issuer "${issuer}"
else
  printf 'not uploaded: tools/release.sh --upload does that\n'
fi
