#!/usr/bin/env bash
# Makes the app for the iPhone and the Mac as TestFlight takes it, from the newest state of the main
# branch, and uploads it only when asked. TestFlight gives a build to the testers of the own team
# alone, until somebody chooses it for others or for the App Store by hand.
# With the name of a system, it makes only that app, so that a failed upload can be repeated.
# Usage: tools/release.sh [--upload] [iOS|macOS]
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

OUT=App/.build/release
# Where the tools of Apple look for keys, too.
ACCESS="${HOME}/.appstoreconnect"

# A build comes from the newest state that everybody can read on the main branch.
check_state() {
  local newest
  check_committed "a release"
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

# The self-test runs only on a commit that changes the gate, so its last run speaks for this one too.
check_selftest() {
  local result
  result="$(gh run list --workflow selftest.yml --branch main --event push --limit 1 \
    --json conclusion,status --jq '.[] | if .conclusion == "" then .status else .conclusion end')"
  [[ "${result}" == success ]] ||
    fail "the last self-test on the main branch has not passed: ${result:-it never ran}"
}

# TestFlight takes a build without evidence, but none that contradicts it. A requirement that no longer
# holds is left out, because no run of the tests can renew its evidence.
check_evidence() {
  local files open
  files="$(git ls-files -- 'spec/evidence/*.xml')"
  if [[ -z "${files}" ]]; then
    printf 'there is no evidence yet, TestFlight takes the build without it\n'
    return
  fi
  open="$(reqseq evidence status --workspace spec \
    --where '{"all": [{"not": {"invalid": true}}, {"verification": ["failed", "outdated"]}]}')"
  grep -qx 'total: 0' <<<"${open}" ||
    fail "tools/evidence.sh is due, the last evidence failed or is outdated:"$'\n'"${open}"
}

# The settings lead to the privacy policy, and App Review looks for the way. Without an address the word
# does nothing, and no other check notices.
check_policy() {
  grep -A 1 '<key>PrivacyPolicy</key>' App/Config/App-Info.plist | grep -q '<string>https://' ||
    fail "PrivacyPolicy in App/Config/App-Info.plist needs the address of the privacy policy"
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

# Prints a setting that all targets have in common.
setting() {
  sed -n "s/^$1 = //p" "${OUT}/source/App/Config/Project.xcconfig"
}

# Gives the app for the Mac its rights. Xcode would do so only for a Mac that is registered at Apple.
# The export keeps the rights and puts the signature of Apple in the place of this one.
give_rights() {
  local app="$1/Products/Applications/Calendar Hours.app" rights="${OUT}/Mac.entitlements"
  local team identifier part
  team="$(setting DEVELOPMENT_TEAM)"
  identifier="$(setting APP_IDENTIFIER)"
  sed -e "s/[$](TeamIdentifierPrefix)/${team}./" -e "s/[$](APP_IDENTIFIER)/${identifier}/" \
    "${OUT}/source/App/Config/Mac.entitlements" >"${rights}"
  if grep '[$](' "${rights}" >&2; then
    fail "give_rights in tools/release.sh does not know this variable of Mac.entitlements"
  fi
  for part in "${app}/Contents/PlugIns/Widgets.appex" "${app}"; do
    codesign --force --sign - --options runtime --entitlements "${rights}" "${part}"
  done
}

# Makes the app for a system from the copy of the commit.
make_app() {
  local signs=YES
  [[ "$1" == iOS ]] || signs=NO
  signed "archive-$1" archive -project "${OUT}/source/App/CalendarHours.xcodeproj" \
    -scheme CalendarHours -configuration Release -destination "generic/platform=$1" \
    -derivedDataPath "${OUT}/build-$1" -archivePath "${OUT}/$1.xcarchive" \
    -onlyUsePackageVersionsFromResolvedFile CURRENT_PROJECT_VERSION="${number}" \
    CODE_SIGNING_ALLOWED="${signs}"
  [[ "${signs}" == YES ]] || give_rights "${OUT}/$1.xcarchive"
  signed "export-$1" -exportArchive -archivePath "${OUT}/$1.xcarchive" \
    -exportOptionsPlist "${OUT}/source/App/Config/ExportOptions.plist" -exportPath "${OUT}/$1"
}

# Prints the file that Xcode has made for a system: an archive for the iPhone, an installer for the
# Mac.
product() {
  local file
  file="$(find "${OUT}/$1" -name '*.ipa' -o -name '*.pkg')"
  [[ -f "${file}" ]] || fail "Xcode made no app for $1, see ${OUT}/export-$1.log"
  printf '%s\n' "${file}"
}

[[ "${SYSTEM}" == Darwin ]] || fail "only a Mac can build the app"
uploads=false
if [[ "${1:-}" == --upload ]]; then
  uploads=true
  shift
fi
case "$*" in
  '') systems=(iOS macOS) ;;
  iOS | macOS) systems=("$1") ;;
  *) fail "usage: tools/release.sh [--upload] [iOS|macOS]" ;;
esac
commit="$(git rev-parse HEAD)"
check_state
check_results
check_selftest
if [[ "${uploads}" == true ]]; then
  check_evidence
  check_policy
fi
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
for system in "${systems[@]}"; do
  make_app "${system}"
  file="$(product "${system}")"
  printf 'build %s of %s: %s\n' "${number}" "${commit}" "${file}"
done

# Nothing is uploaded before all apps are made.
if [[ "${uploads}" == false ]]; then
  printf 'not uploaded: tools/release.sh --upload does that\n'
  exit
fi
failed=()
for system in "${systems[@]}"; do
  file="$(product "${system}")"
  xcrun altool --upload-package "${file}" --wait --api-key "${key_id}" --api-issuer "${issuer}" ||
    failed+=("${system}")
done
[[ "${#failed[@]}" -eq 0 ]] || fail "the upload failed for ${failed[*]}"
