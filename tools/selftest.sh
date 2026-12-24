#!/usr/bin/env bash
# Proves that the checks work: each one refuses a tree with one mistake, for the right reason. That
# they accept the project as it is, the gate itself shows.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

SOURCE=Packages/HoursCore/Sources/HoursCore/Seed.swift
TEST=Packages/HoursCore/Tests/HoursCoreTests/SeedTests.swift
PARALLEL=4
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
count=0

# Creates the tree of a case: the project's own files as they are now, one of them with the text.
new_tree() {
  local tree="$1" file="$2" text="$3"
  mkdir -p "${tree}"
  own_files | xargs -0 tar -cf - | tar -xf - -C "${tree}"
  cp -R spec "${tree}/spec"
  mkdir -p "$(dirname "${tree}/${file}")"
  printf '%s\n' "${text}" >>"${tree}/${file}"
  git -C "${tree}" init --quiet
  git -C "${tree}" add --all --force
}

# Runs one check on a tree and writes down whether the check refused it for the given reason.
run_case() {
  local case="$1" check="$2" label="$3" reason="$4" result=accepts
  new_tree "${case}" "$5" "$6"
  CHECK_ROOT="${case}" "${TOOLS_DIR}/checks/${check}.sh" >"${case}.log" 2>&1 || result=refuses
  if [[ "${result}" == refuses ]] && grep -qF -- "${reason}" "${case}.log"; then
    printf '✓ %s refuses %s\n' "${check}" "${label}" >"${case}.good"
  else
    printf '✗ %s %s %s, reason not found: %s\n' "${check}" "${result}" "${label}" "${reason}" \
      >"${case}.bad"
    sed 's/^/    /' "${case}.log" >>"${case}.bad"
  fi
  rm -rf "${case}"
}

# Starts a case in the background as soon as fewer than PARALLEL cases run.
start_case() {
  local running
  count=$((count + 1))
  running="$(jobs -rp | wc -l)"
  while [[ "${running}" -ge "${PARALLEL}" ]]; do
    sleep 0.1
    running="$(jobs -rp | wc -l)"
  done
  run_case "${work}/$((count + 100))" "$@" &
}

# Seeds the text from standard input into a file; the check has to refuse the tree for the reason.
# Usage: refuses <check> <what is wrong> <reason in the output> <file>
refuses() {
  local text
  text="$(cat)"
  start_case "$1" "$2" "$3" "$4" "${text}"
}

# shellcheck source=tools/selftest-cases.sh
source "${TOOLS_DIR}/selftest-cases.sh"
wait

find "${work}" -name '*.good' -print0 | sort -z | xargs -0 cat
find "${work}" -name '*.bad' -print0 | sort -z | xargs -0 -r cat
good="$(find "${work}" -name '*.good' | wc -l | tr -d ' ')"
[[ "${good}" -eq "${count}" ]] || fail "only ${good} of ${count} cases went as expected"
