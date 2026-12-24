#!/usr/bin/env bash
# Every workflow is valid and free of unsafe patterns such as unpinned actions or broad rights.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

files="$(count_files '.github/*')"
[[ "${files}" -gt 0 ]] || exit 0
own_files '.github/workflows/*.yml' | xargs -0 -r actionlint
zizmor --offline --no-progress --persona=auditor --strict-collection .github
