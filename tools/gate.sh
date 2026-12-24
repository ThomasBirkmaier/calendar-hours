#!/usr/bin/env bash
# Runs the checks that every change passes, at the same time, and names each one that failed.
# Usage: tools/gate.sh [--without-build | <check> …]   without an argument, all checks run
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

# These checks build the packages and the app; all others take seconds.
BUILDING=" app packages unused-code "

checks=("$@")
if [[ $# -eq 0 || "$1" == --without-build ]]; then
  checks=()
  for script in "${TOOLS_DIR}"/checks/*.sh; do
    name="${script##*/}"
    name="${name%.sh}"
    [[ $# -gt 0 && "${BUILDING}" == *" ${name} "* ]] || checks+=("${name}")
  done
fi

logs="$(mktemp -d)"
trap 'rm -rf "${logs}"' EXIT
jobs=()
for check in "${checks[@]}"; do
  "${TOOLS_DIR}/checks/${check}.sh" >"${logs}/${check}" 2>&1 &
  jobs+=("$!")
done

failed=0
for index in "${!checks[@]}"; do
  check="${checks[${index}]}"
  if wait "${jobs[${index}]}"; then
    # What a check left out stands beside its name.
    note="$(sed -n 's/^note: //p' "${logs}/${check}")"
    printf '✓ %s%s\n' "${check}" "${note:+ (${note})}"
  else
    printf '✗ %s\n' "${check}"
    sed 's/^/    /' "${logs}/${check}"
    failed=1
  fi
done
exit "${failed}"
