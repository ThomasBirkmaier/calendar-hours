# shellcheck shell=bash
# The states from which nothing may be released. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${SYSTEM:?}"

# Only a Mac can make a release.
[[ "${SYSTEM}" == Darwin ]] || return 0

# Makes the project the newest main branch, on which GitHub reports a result, and hides the keys of
# this Mac.
# Usage: publish <result of the checks> [last result of the self-test]
publish() {
  git push --quiet origin HEAD:refs/heads/main
  mkdir .git/seed
  printf 'Gate: %s\n' "$1" >.git/seed/api
  printf '%s\n' "${2-success}" >.git/seed/run
  cat >.git/seed/gh <<'BASH'
#!/usr/bin/env bash
cat "$(dirname "$0")/$1"
BASH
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
refuses_after release "a main branch whose self-test failed" "has not passed: failure" \
  publish success failure
refuses_after release "a main branch without a self-test" "has not passed: it never ran" \
  publish success ""

# Puts an address into the place of that of the privacy policy, or takes it away when none follows.
# Usage: name_policy [address]
name_policy() {
  local file=App/Config/App-Info.plist
  sed "/<key>PrivacyPolicy</{n;s|<string>.*</string>|<string>${1:-}</string>|;}" "${file}" >seed.xml
  mv seed.xml "${file}"
}
leave_policy_out() {
  rm -f spec/evidence/*.xml
  name_policy
  git add --all
  save "test: take the privacy policy away"
  publish success
}
refuses_after "release --upload" "an app without the address of its privacy policy" \
  "needs the address of the privacy policy" leave_policy_out

# Makes a main branch with evidence, or without any when nothing follows.
# Usage: publish_evidence [argument of leave_evidence] …
publish_evidence() {
  rm -f spec/evidence/*.xml
  [[ "$#" -eq 0 ]] || leave_evidence "$@"
  name_policy https://example.org/privacy
  git add --all
  save "test: replace the evidence"
  publish success
}
refuses_after "release --upload" "a requirement that changed after its test" \
  $'tools/evidence.sh is due\nSR-ed5eed\ncore (outdated' publish_evidence old
refuses_after "release --upload" "a requirement whose test failed" \
  $'tools/evidence.sh is due\nSR-ed5eed\ncore (failed' publish_evidence current "<failure/>"
refuses_after "release --upload" "a Mac without a key, not the missing evidence" \
  $'there is no evidence yet\nset ASC_KEY_ID' publish_evidence
refuses_after "release --upload" "a Mac without a key, not the good evidence" "set ASC_KEY_ID" \
  publish_evidence current
end_requirement() {
  leave_evidence current "<failure/>"
  name_policy https://example.org/privacy
  reqseq element set-status obsolete --refs SR-5eed5eed5eed --workspace spec >/dev/null
  git add --all
  save "test: end the requirement"
  publish success
}
refuses_after "release --upload" "a Mac without a key, not a requirement that has ended" \
  "set ASC_KEY_ID" end_requirement
