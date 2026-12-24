#!/usr/bin/env bash
# No text file holds the marks that Git leaves where a merge found a conflict.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

found="$(own_files '*' |
  LC_ALL=C xargs -0 -r awk '/^(<<<<<<<|>>>>>>>) / { print FILENAME ":" FNR }')"
[[ -z "${found}" ]] || fail "solve the conflict:"$'\n'"${found}"
