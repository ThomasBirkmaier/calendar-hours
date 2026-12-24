#!/usr/bin/env bash
# Every Swift Testing test holds at least one expectation; without one it passes whatever happens.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

found="$(own_files '*.swift' | xargs -0 -r awk -f "${TOOLS_DIR}/assertions.awk")"
[[ -z "${found}" ]] || fail "test without an expectation:"$'\n'"${found}"
