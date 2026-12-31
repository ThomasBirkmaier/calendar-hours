# shellcheck shell=bash
# The mistakes in the history, the requirements, the tools and the hooks that have to be refused.
# Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${SYSTEM:?}"

# The token and the comment stand in pieces, or the checks would refuse this file.
token="ghp_$(printf 'aB3dE5fG7hJ9%.0s' 1 2 3)"
allow=allow

refuses secrets "a token in a file that is not staged" $'gitleaks dir\nseed.txt' seed.txt \
  <<<"key = \"${token}\""
stage_token() {
  append seed.txt "key = \"${token}\""
  git add seed.txt
  rm seed.txt
}
refuses_after secrets "a token that is only staged" $'gitleaks git --pre-commit\nseed.txt' \
  stage_token
commit_token() {
  append seed.txt "key = \"${token}\" # gitleaks:${allow}"
  git add seed.txt
  save "test: add a token"
  git rm --quiet seed.txt
  save "test: remove it"
}
refuses_after secrets "a token that a later commit removed" \
  $'gitleaks git . --log-opts\nseed.txt' commit_token
# Two branches with a commit each that the other one does not hold.
split_history() {
  git checkout --quiet -b seed
  save "test: change the branch"
  git checkout --quiet -
  save "test: change the main line"
}
merge_token() {
  split_history
  git merge --quiet --no-edit seed
  append seed.txt "key = \"${token}\""
  git add seed.txt
  git commit --quiet --amend --no-edit
  git rm --quiet seed.txt
  save "test: remove the token"
}
refuses_after secrets "a token that only a merge holds" $'gitleaks git . --log-opts\nseed.txt' \
  merge_token
name_token() {
  save "test: ${token}"
}
refuses_after secrets "a token in the message of a commit" "gitleaks stdin" name_token
tag_token() {
  git tag --annotate seed --message "${token}"
}
refuses_after secrets "a token in the message of a tag" "gitleaks stdin" tag_token
break_history() {
  mkdir -p .git/refs/remotes/origin
  : >.git/refs/remotes/origin/seed
}
refuses_after secrets "a history that Git cannot read" "bad object" break_history

refuses requirements "a relation to a missing element" "relation.missing-target" \
  spec/system-requirement/SR-5eed5eed5eed.md <<'MD'
---
id: 5eed5eed-5eed-4eed-8eed-5eed5eed5eed
type: system-requirement
status: draft
title: Seed
rationale: Seed.
requirement-type: functional
acceptance-criteria:
  - { key: seed, text: Seed. }
refines:
  - { id: 5eed5eed-5eed-4eed-8eed-000000000000, version: n2:5943b620039c8f37, title: Missing }
---

The system shall seed.
MD
refuses requirements "a warning" "element.unknown-property" spec/need/N-5eed5eed5eed.md <<'MD'
---
id: 5eed5eed-5eed-4eed-8eed-5eed5eed5eed
type: need
status: draft
title: Seed
seed: true
---

Seed.
MD
# The new elements are drafts, because an approved one may not change at all.
leave_outdated_relation() {
  cat >spec/need/N-5eed5eed5eed.md <<'MD'
---
id: 5eed5eed-5eed-4eed-8eed-5eed5eed5eed
type: need
status: draft
title: Seed
---

Seed.
MD
  cat >spec/system-requirement/SR-5eed5eed5eee.md <<'MD'
---
id: 5eed5eed-5eed-4eed-8eed-5eed5eed5eee
type: system-requirement
status: draft
title: Seed
rationale: Seed.
requirement-type: functional
acceptance-criteria:
  - { key: seed, text: Seed. }
refines:
  - { id: 5eed5eed-5eed-4eed-8eed-5eed5eed5eed, version: n2:0000000000000000, title: Seed }
---

The system shall seed.
MD
}
accepts_after requirements "a relation to an element that changed" "" leave_outdated_relation
change_approved() {
  local file
  for file in spec/need/*.md; do printf '\nSeed.\n' >>"${file}"; done
}
refuses_after requirements "an approved element that changed" "element.changed-since-status" \
  change_approved

if [[ "${SYSTEM}" == Darwin ]]; then version=.xcode-version; else version=.swift-version; fi
refuses toolchain "another compiler" "error: expected" "${version}" <<<"0.0.0"
shorten_version() {
  local wanted
  wanted="$(<"${version}")"
  printf '%s\n' "${wanted%?}" >"${version}"
}
refuses_after toolchain "a version that only starts like the wanted one" "error: expected" \
  shorten_version
refuses toolchain "tools that are not installed" "run tools/install.sh" tools/pins.txt \
  <<<"seed 1.0.0 any 0 https://example.org/seed.zip"

refuses commit-msg "a message without a kind of change" "<kind>: <what it does>" seed.txt \
  <<<"Add a seed"
accepts commit-msg "a change that a rebase will melt into another" seed.txt <<<"fixup! test: seed"
accepts_after merge "the message that Git writes" "Merge made" split_history

stage_bad_line() {
  append "${SOURCE}" "// swiftlint:disable all"
  git add "${SOURCE}"
  printf '// Seed\n' >"${SOURCE}"
}
refuses_after pre-commit "a staged line that the file on disk no longer holds" \
  $'✗ suppressions\nSeed.swift:1' stage_bad_line
leave_bad_line() {
  append "${SOURCE}" "// swiftlint:disable all"
}
accepts_after pre-commit "a commit without the bad line on disk" "✓ workflows" leave_bad_line

leave_file() {
  leave_bad_line
  git config status.showUntrackedFiles no
}
refuses_after pre-push "a file that is not committed" "commit or stash these changes" leave_file
commit_bad_line() {
  leave_small_package
  leave_bad_line
  git add Packages
  save "test: add a bad line"
}
refuses_after pre-push "a commit with a finding" "✗ suppressions" commit_bad_line
commit_to_branch() {
  git checkout --quiet -b seed
  commit_bad_line
  git checkout --quiet -
}
refuses_after pre-push "a branch that is not on disk" "switch to refs/heads/seed" commit_to_branch
delete_branch() {
  git push --quiet origin HEAD:refs/heads/seed
  git config remote.origin.push :refs/heads/seed
  leave_bad_line
}
accepts_after pre-push "the deletion of a branch" "[deleted]" delete_branch
