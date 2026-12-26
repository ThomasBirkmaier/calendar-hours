#!/usr/bin/env bash
# Looks whether a check of GitHub has already passed with exactly the files of the commit that main
# got: a squash merge gives main the files of its pull request when nothing else came in between.
# Usage: tools/passed-tree.sh <name of the check>   prints passed=true or passed=false
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

repository="repos/${GITHUB_REPOSITORY:?only GitHub Actions sets it}"
commit="$(git rev-parse HEAD)"
tree="$(git rev-parse "HEAD^{tree}")"
head="$(gh api "${repository}/commits/${commit}/pulls" --jq '.[0].head.sha // empty')"
passed=false
if [[ -n "${head}" ]]; then
  checked="$(gh api "${repository}/git/commits/${head}" --jq .tree.sha)"
  results="$(gh api --method GET "${repository}/commits/${head}/check-runs" \
    --raw-field "check_name=$1" \
    --jq '.check_runs[] | select(.app.slug == "github-actions") | .conclusion')"
  if [[ "${checked}" == "${tree}" && "${results}" == success ]]; then passed=true; fi
fi
printf 'passed=%s\n' "${passed}"
