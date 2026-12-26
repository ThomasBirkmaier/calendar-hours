#!/usr/bin/env bash
# Runs the checks that every change passes, at the same time, and names each one that failed.
# Usage: tools/gate.sh [--without-build | 1/2 | 2/2 | <check> …]
# Without an argument, all checks run. Those of 1/2 take as long as all others, which are 2/2.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

checks=("$@")
left_out=""
case "${1:-}" in
  "") left_out=" " ;;
  # These checks build the packages and the app; all others take seconds.
  --without-build) left_out=" app packages unused-code " ;;
  1/2) checks=(unused-code) ;;
  2/2) left_out=" unused-code " ;;
  *) ;; # the checks that the caller named
esac
if [[ -n "${left_out}" ]]; then
  checks=()
  for script in "${TOOLS_DIR}"/checks/*.sh; do
    name="${script##*/}"
    name="${name%.sh}"
    [[ "${left_out}" == *" ${name} "* ]] || checks+=("${name}")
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
