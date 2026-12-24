#!/usr/bin/env bash
# No source file has more than 300 lines, in whatever language. SwiftLint counts the Swift files.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

LIMIT=300
found="$(own_files '*.sh' '*.yml' '*.js' '*.css' '*.html' '*.md' '.githooks/*' |
  xargs -0 -r awk -v limit="${LIMIT}" 'FNR == limit + 1 { print FILENAME }')"
[[ -z "${found}" ]] || fail "more than ${LIMIT} lines:"$'\n'"${found}"
