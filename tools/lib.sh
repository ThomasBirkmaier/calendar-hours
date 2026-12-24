# shellcheck shell=bash
# Shared by all scripts in tools/. Sourced, never run.
# A script checks the tree in CHECK_ROOT, by default the repository it lies in.
set -euo pipefail

# Git hands a hook the place of its repository; here CHECK_ROOT alone says which one is meant.
git_variables="$(git rev-parse --local-env-vars)"
for variable in ${git_variables}; do
  unset "${variable}"
done

TOOLS_DIR="$(dirname "${BASH_SOURCE[0]}")"
TOOLS_DIR="$(cd "${TOOLS_DIR}" && pwd)"
CHECK_ROOT="${CHECK_ROOT:-$(dirname "${TOOLS_DIR}")}"
TOOLS_STORE="$(dirname "${TOOLS_DIR}")/.tools"
TOOLS_BIN="${TOOLS_STORE}/bin"
SYSTEM="$(uname -s)"
export TOOLS_DIR CHECK_ROOT TOOLS_STORE TOOLS_BIN SYSTEM
export PATH="${TOOLS_BIN}:${PATH}"
cd "${CHECK_ROOT}"

# Prints a message and ends the script as failed.
fail() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

# Refuses a state that differs from the last commit.
# Usage: check_committed <what needs the commit> [pattern of git for files that do not count]
check_committed() {
  local changes
  changes="$(git status --porcelain --untracked-files=normal -- . "${@:2}")"
  [[ -z "${changes}" ]] || fail "commit or remove these changes before $1:"$'\n'"${changes}"
}

# Lists the files that match the patterns, NUL-separated: tracked files and new ones, as far as they
# are on disk. Ignored files do not count.
project_files() {
  local file
  git ls-files -z --cached --others --exclude-standard --deduplicate -- "$@" |
    while IFS= read -r -d '' file; do
      if [[ -f "${file}" ]]; then printf '%s\0' "${file}"; fi
    done
}

# Lists the project files that people write: all but those that ReqSeq writes.
own_files() {
  # The exclusions stand first: after a pattern that names a folder, git would list nothing.
  project_files ':(exclude)reqseq-practices' ':(exclude)spec' \
    ':(exclude,glob).*/skills/following-practices/**' \
    ':(exclude,glob).*/skills/managing-requirements/**' "$@"
}

# Copies the files that standard input names, NUL-separated, into a folder.
copy_files() {
  tar --null -cf - -T - | tar -xf - -C "$1"
}

# Makes a folder a repository with everything in it staged, so the checks can read it.
track_files() {
  git -C "$1" init --quiet
  git -C "$1" add --all --force
}
