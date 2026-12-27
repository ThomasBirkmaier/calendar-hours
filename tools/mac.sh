#!/usr/bin/env bash
# Shows whether the app for the Mac builds, starts and passes its UI tests, on a Mac that GitHub
# lends for one run. Everything that it finds stands in its log: text, and pictures between two
# marks, see print_picture in tools/mac/shared.sh.
# Usage: tools/mac.sh
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

# The parts and how many seconds each may take, together less than 14 minutes. The tests may also
# use what the parts before them have left over, which is much after a quick build.
PARTS=(prepare:45 build:460 look:140 tests:1100 report:30)

# Prints the newest Xcode of this machine that is released. Its standard one can be older.
newest_xcode() {
  local plist version
  for plist in /Applications/Xcode*.app/Contents/version.plist; do
    [[ "${plist}" != *[Bb]eta* && "${plist}" != *Candidate* ]] || continue
    version="$(plutil -extract CFBundleShortVersionString raw "${plist}")"
    printf '%s %s\n' "${version}" "${plist%/Contents/version.plist}"
  done | sort -V | tail -n 1 | cut -d ' ' -f 2-
}

# It changes settings of the system and ends apps, which nobody wants on a Mac of their own.
[[ "${SYSTEM}" == Darwin && "${RUNNER_ENVIRONMENT:-}" == github-hosted ]] ||
  fail "this runs only on a Mac of GitHub"
xcode="$(newest_xcode)"
[[ -d "${xcode}" ]] || fail "there is no Xcode"
export DEVELOPER_DIR="${xcode}/Contents/Developer"

failed=""
times=""
left=0
for part in "${PARTS[@]}"; do
  name="${part%:*}"
  seconds="${part#*:}"
  if [[ "${name}" == tests ]]; then seconds=$((seconds + left)); fi
  start="${SECONDS}"
  result=passed
  printf '::group::%s\n' "${name}"
  "${TOOLS_DIR}/mac/limit.sh" "${seconds}" "${TOOLS_DIR}/mac/${name}.sh" "${seconds}" ||
    result=FAILED
  printf '::endgroup::\n'
  took=$((SECONDS - start))
  left=$((left + seconds - took))
  line="$(printf '%-8s %s after %s s, of at most %s s' \
    "${name}" "${result}" "${took}" "${seconds}")"
  printf '%s\n' "${line}"
  times+="${line}"$'\n'
  if [[ "${result}" == FAILED ]]; then failed+=" ${name}"; fi
done

printf '\nThe whole run took %s s:\n%s' "${SECONDS}" "${times}"
[[ -z "${failed}" ]] || fail "not everything went well:${failed}"
