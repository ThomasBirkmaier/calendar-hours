#!/usr/bin/env bash
# Prints the text of a release: what people notice, as docs/releases tells it, and folded below it
# every change on the main branch since the release before, sorted by the kind that it names.
# Usage: tools/release-notes.sh <version>, such as 1.0, or 1.0-beta.1 for one before it
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

REPOSITORY=https://github.com/ThomasBirkmaier/calendar-hours

KNOWN="feat fix docs perf refactor test build ci chore"

# Prints a heading and the changes of these kinds, if there are any. Without a kind, it prints those that
# name none that is known, as they are.
# Usage: list <heading> [kind] …
list() {
  local heading="$1"
  shift
  awk -v heading="${heading}" -v kinds=" $* " -v known=" ${KNOWN} " '
    /^$/ { next }
    {
      kind = $0
      if (!sub(/[(!:].*/, "", kind) || index(known, " " kind " ") == 0) kind = ""
      if (kind == "" ? kinds != "  " : index(kinds, " " kind " ") == 0) next
      text = kind == "" ? $0 : substr($0, index($0, ": ") + 2)
      # Nothing in a change may call a person or open a tag of HTML.
      gsub(/`/, "", text)
      gsub(/&/, "\\&amp;", text)
      gsub(/</, "\\&lt;", text)
      gsub(/@[A-Za-z0-9_.\/-]+/, "`&`", text)
      if (!found++) printf "### %s\n\n", heading
      printf "- %s%s\n", toupper(substr(text, 1, 1)), substr(text, 2)
    }
    END { if (found) print "" }
  ' <<<"${changes}"
}

version="${1:-}"
[[ "${version}" =~ ^([0-9]+(\.[0-9]+){1,2})(-beta\.[0-9]+)?$ ]] ||
  fail "usage: tools/release-notes.sh <version>, such as 1.0 or 1.0-beta.1"
grep -qx "MARKETING_VERSION = ${BASH_REMATCH[1]}" App/Config/Project.xcconfig ||
  fail "the app has another version than ${version}, see App/Config/Project.xcconfig"
summary="docs/releases/${version}.md"
[[ -f "${summary}" ]] || fail "write ${summary} first, docs/releases/README.md says how"
shallow="$(git rev-parse --is-shallow-repository)"
[[ "${shallow}" == false ]] ||
  fail "fetch the whole history, it holds the changes: git fetch --unshallow --tags"

# A release that is out already gets the same text again, whatever came after it.
end=HEAD
if git rev-parse --quiet --verify "refs/tags/v${version}" >/dev/null; then end="v${version}"; fi
before="$(git describe --tags --abbrev=0 --match 'v[0-9]*' --exclude "v${version}" "${end}" \
  2>/dev/null || true)"
changes="$(git log --first-parent --format=%s "${before:+${before}..}${end}")"

cat "${summary}"
printf '\n<details><summary>Technical changes%s</summary>\n\n' "${before:+ since ${before}}"
list "New" feat
list "Fixes" fix
list "Requirements and texts" docs
list "Behind the scenes" perf refactor test build ci chore
list "Other"
if [[ -n "${before}" ]]; then
  printf 'Full list: %s/compare/%s...v%s\n\n' "${REPOSITORY}" "${before}" "${version}"
fi
printf '</details>\n'
