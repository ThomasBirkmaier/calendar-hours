#!/usr/bin/env bash
# Every workflow is valid and free of unsafe patterns such as unpinned actions or broad rights.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

# Nothing would read the shell code in an action, which actionlint passes over.
actions="$(own_files ':(glob)**/action.yml' ':(glob)**/action.yaml' | tr '\0' ' ')"
[[ -z "${actions}" ]] || fail "write these steps into a workflow or a script: ${actions}"

own_files '.github/workflows/*.yml' '.github/workflows/*.yaml' | xargs -0 -r actionlint
zizmor --offline --no-progress --persona=auditor --strict-collection .github
