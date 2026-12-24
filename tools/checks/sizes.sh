#!/usr/bin/env bash
# No text file has more than 300 lines, in whatever language.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

LIMIT=300
# SwiftPM and Xcode write these files.
DATA=(':(exclude)*Package.resolved' ':(exclude)*.pbxproj' ':(exclude)*.xcstrings')

found="$(own_files "${DATA[@]}" | LC_ALL=C xargs -0 -r grep -HIc '' |
  awk -F : -v limit="${LIMIT}" '$NF > limit')"
[[ -z "${found}" ]] || fail "more than ${LIMIT} lines:"$'\n'"${found}"
