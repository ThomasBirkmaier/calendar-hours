# shellcheck shell=bash
# Shared by all scripts in tools/. Sourced, never run.
# A script checks the tree in CHECK_ROOT, by default the repository it lies in.
set -euo pipefail

TOOLS_DIR="$(dirname "${BASH_SOURCE[0]}")"
TOOLS_DIR="$(cd "${TOOLS_DIR}" && pwd)"
CHECK_ROOT="${CHECK_ROOT:-$(dirname "${TOOLS_DIR}")}"
TOOLS_BIN="$(dirname "${TOOLS_DIR}")/.tools/bin"
SYSTEM="$(uname -s)"
export TOOLS_DIR CHECK_ROOT TOOLS_BIN SYSTEM
export PATH="${TOOLS_BIN}:${PATH}"
cd "${CHECK_ROOT}"

# Prints a message and ends the script as failed.
fail() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

# Lists the project's own files that match the patterns, NUL-separated. Tracked files and new
# files count; ignored files and the folders that ReqSeq writes do not.
own_files() {
  # The exclusions stand first: after a pattern that names a folder, git would list nothing.
  git ls-files -z --cached --others --exclude-standard --deduplicate -- \
    ':(exclude)reqseq-practices' ':(exclude).claude' ':(exclude).agents' ':(exclude)spec' "$@"
}

# Prints how many of the project's own files match the patterns.
count_files() {
  own_files "$@" | tr -dc '\0' | wc -c | tr -d ' '
}
