#!/usr/bin/env bash
# No Swift file switches a finding off, so a finding can only be solved, never hidden.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

found="$(own_files '*.swift' | xargs -0 -r awk -f "${TOOLS_DIR}/suppressions.awk")"
[[ -z "${found}" ]] || fail "solve the finding instead of hiding it:"$'\n'"${found}"
