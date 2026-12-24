# shellcheck shell=bash
# The states from which nothing may be released. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${SYSTEM:?}"

# Only a Mac can make a release.
[[ "${SYSTEM}" == Darwin ]] || return 0

# Makes the project the newest main branch, on which GitHub reports a result, and hides the keys of
# this Mac.
publish() {
  git push --quiet origin HEAD:refs/heads/main
  mkdir .git/seed
  printf '#!/usr/bin/env bash\nprintf "Gate: %s\\n"\n' "$1" >.git/seed/gh
  chmod +x .git/seed/gh
  PATH="${PWD}/.git/seed:${PATH}"
  HOME="${PWD}/.git/seed"
  unset ASC_KEY_ID ASC_ISSUER_ID
}
refuses_after "release tvOS" "a system that has no app" "usage: tools/release.sh" publish success
refuses_after "release iOS macOS" "two systems by name" "usage: tools/release.sh" publish success
leave_change() {
  publish success
  append seed.txt seed
}
refuses_after release "a change that is not committed" "seed.txt" leave_change
commit_change() {
  publish success
  save "test: change the main line"
}
refuses_after release "a state that is not the main branch" "needs the newest main branch" \
  commit_change
fail_on_github() {
  publish failure
}
refuses_after release "a state that GitHub refuses" $'Gate: failure\nGitHub has not passed' \
  fail_on_github
cut_history() {
  publish success
  git rev-parse HEAD >.git/shallow
}
refuses_after release "a clone without the whole history" "git fetch --unshallow" cut_history
hide_key() {
  publish success
}
refuses_after release "a Mac without a key" "set ASC_KEY_ID" hide_key
