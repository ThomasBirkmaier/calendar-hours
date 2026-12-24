#!/usr/bin/env bash
# Every Swift Testing test holds at least one expectation of its own; without one it passes
# whatever happens. A test that names an acceptance criterion does so in the form that ReqSeq reads.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

found="$(own_files '*.swift' | xargs -0 -r awk -f "${TOOLS_DIR}/assertions.awk")"
[[ -z "${found}" ]] || fail "these tests need a change:"$'\n'"${found}"
