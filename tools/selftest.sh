#!/usr/bin/env bash
# Proves that the checks work: each one refuses a tree with one mistake, for the right reason. That
# they accept the project as it is, the gate itself shows.
# Usage: tools/selftest.sh [<part>/<parts>], such as 1/2 for every second case
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

export SOURCE=Packages/HoursCore/Sources/HoursCore/Seed.swift
export TEST=Packages/HoursCore/Tests/HoursCoreTests/SeedTests.swift
export MANIFEST=Packages/HoursCore/Package.swift
PARALLEL=4
[[ "${1:-1/1}" =~ ^([1-9])/([1-9])$ && "${BASH_REMATCH[1]}" -le "${BASH_REMATCH[2]}" ]] ||
  fail "\"$1\" is no part such as 1/2"
part="${BASH_REMATCH[1]}"
parts="${BASH_REMATCH[2]}"
# Xcode names a file in the temporary folder of a Mac by another path than the tools that read its log.
work="$(mktemp -d "${TOOLS_STORE}/selftest.XXXXXX")"
trap 'rm -rf "${work}"' EXIT
count=0
started=0

# Commits what is staged.
# Usage: save <message> [option of git …]
save() {
  local message="$1"
  shift
  git "$@" commit --quiet --allow-empty --message "${message}"
}

# Writes down the result of a case: as expected when the check decided so and its output names every
# line of the reason.
judge() {
  local case="$1" expected="$2" check="$3" label="$4" reason="$5" result="$6" line
  while IFS= read -r line; do
    [[ -z "${line}" ]] || grep -qF -- "${line}" "${case}.log" ||
      result="${result}, but does not say \"${line}\","
  done <<<"${reason}"
  if [[ "${result}" == "${expected}" ]]; then
    printf '✓ %s %s %s\n' "${check}" "${result}" "${label}" >"${case}.good"
    rm "${case}.bad"
  else
    printf '✗ %s %s %s\n' "${check}" "${result}" "${label}" >"${case}.bad"
    sed 's/^/    /' "${case}.log" >>"${case}.bad"
  fi
}

# Leaves one small package. It proves a check that builds as well as all packages do, whose builds take
# longer with every feature.
leave_small_package() {
  find Packages -mindepth 1 -maxdepth 1 ! -name HoursCore -exec rm -r {} +
  rm -r Packages/HoursCore/Sources/HoursCore Packages/HoursCore/Tests/HoursCoreTests
  append Packages/HoursCore/Sources/HoursCore/Core.swift 'public func core() -> Int { 1 }'
  append Packages/HoursCore/Tests/HoursCoreTests/CoreTests.swift 'import HoursCore
import Testing
@Test func number() { #expect(core() == 1) }'
}

# Changes a copy of the project with the command that follows the reason, then runs a check on it.
# The hooks and the gate itself are those of the copy, and a commit, a merge or a push calls its hook.
run_case() {
  local case="$1" expected="$2" check="$3" label="$4" reason="$5" result=accepts words
  shift 5
  printf '✗ %s: the case "%s" did not finish\n' "${check}" "${label}" >"${case}.bad"
  cp -R "${work}/project" "${case}"
  cd "${case}"
  if [[ "${check}" =~ ^(packages|unused-code|gate\ packages)$ ]]; then leave_small_package; fi
  "$@"
  case "${check}" in
    commit-msg) set -- .githooks/commit-msg seed.txt ;;
    merge) set -- git -c core.hooksPath=.githooks merge --no-edit seed ;;
    pre-commit) set -- save "test: seed" -c core.hooksPath=.githooks ;;
    pre-push) set -- git -c core.hooksPath=.githooks push origin ;;
    evidence) set -- "${TOOLS_DIR}/evidence.sh" ;;
    release*)
      read -ra words <<<"${check}"
      words[0]="${TOOLS_DIR}/${words[0]}.sh"
      set -- "${words[@]}"
      ;;
    gate\ *) set -- tools/gate.sh "${check#gate }" ;;
    *) set -- "${TOOLS_DIR}/checks/${check}.sh" ;;
  esac
  CHECK_ROOT="${case}" "$@" >"${case}.log" 2>&1 || result=refuses
  judge "${case}" "${expected}" "${check}" "${label}" "${reason}" "${result}"
  rm -rf "${case}"
}

# Starts a case in the background as soon as fewer than PARALLEL cases run. A case of another part
# only counts.
start_case() {
  local running
  count=$((count + 1))
  [[ $((count % parts + 1)) -eq "${part}" ]] || return 0
  started=$((started + 1))
  running="$(jobs -rp | wc -l)"
  while [[ "${running}" -ge "${PARALLEL}" ]]; do
    sleep 0.1
    running="$(jobs -rp | wc -l)"
  done
  run_case "${work}/$((count + 100))" "$@" &
}

append() {
  mkdir -p "$(dirname "$1")"
  printf '%s\n' "$2" >>"$1"
}

# Puts a line into the manifest, in front of the strict settings.
change_manifest() {
  awk -v line="$1" '/^for target in/ { print line } { print }' "${MANIFEST}" >seed.swift
  mv seed.swift "${MANIFEST}"
}

# Adds the text from standard input to a file; the check has to refuse the project for the reason.
# Usage: refuses <check> <what is wrong> <reasons in the output, one per line> <file>
refuses() {
  local text
  text="$(cat)"
  start_case refuses "$1" "$2" "$3" append "$4" "${text}"
}

# The same for a text that the check has to accept, though it looks like a mistake.
# Usage: accepts <check> <what is right> <file>
accepts() {
  local text
  text="$(cat)"
  start_case accepts "$1" "$2" "" append "$3" "${text}"
}

# Changes the project with a function; the check has to refuse it for the reason.
# Usage: refuses_after <check> <what is wrong> <reasons in the output, one per line> <function>
refuses_after() {
  start_case refuses "$@"
}

# The same for a change that the check has to accept; it needs no line in the output.
accepts_after() {
  start_case accepts "$@"
}

# The project as it is now, committed, with the installed tools at hand for the hooks. A push sends
# every branch to an empty repository.
mkdir "${work}/project"
project_files | copy_files "${work}/project"
track_files "${work}/project"
cd "${work}/project"
ln -s "${TOOLS_STORE}" .tools
printf '.tools\n' >>.git/info/exclude
git config user.name Seed
git config user.email seed@example.org
git config commit.gpgsign false
save "test: seed"
git init --quiet --bare .git/server
git remote add origin .git/server
git config remote.origin.push 'refs/heads/*'

for cases in "${TOOLS_DIR}"/selftest/*.sh; do
  # shellcheck source=/dev/null
  source "${cases}"
done
wait

find "${work}" -maxdepth 1 -name '*.good' -print0 | sort -z | xargs -0 cat
find "${work}" -maxdepth 1 -name '*.bad' -print0 | sort -z | xargs -0 -r cat
good="$(find "${work}" -maxdepth 1 -name '*.good' | wc -l | tr -d ' ')"
[[ "${good}" -eq "${started}" ]] || fail "only ${good} of ${started} cases went as expected"
