#!/usr/bin/env bash
# Runs the checks that every change passes, at the same time, and names each one that failed.
# Usage: tools/gate.sh [check …]   without a name, all checks run
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

checks=("$@")
if [[ ${#checks[@]} -eq 0 ]]; then
  for script in "${TOOLS_DIR}"/checks/*.sh; do
    name="${script##*/}"
    checks+=("${name%.sh}")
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
    printf '✓ %s\n' "${check}"
  else
    printf '✗ %s\n' "${check}"
    sed 's/^/    /' "${logs}/${check}"
    failed=1
  fi
done
exit "${failed}"
