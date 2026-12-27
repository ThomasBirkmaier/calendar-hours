# shellcheck shell=bash
# The releases whose text is not written. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}"

# Gives the app a version and the release a text.
# Usage: prepare_release <version of the app> <version of the text>
prepare_release() {
  local file=App/Config/Project.xcconfig
  sed "s/^MARKETING_VERSION = .*/MARKETING_VERSION = $1/" "${file}" >seed.txt
  mv seed.txt "${file}"
  append "docs/releases/$2.md" "**Seed.**"
}
accepts_after "release-notes 7.0" "a version with a text" "" prepare_release 7.0 7.0
accepts_after "release-notes 7.0-beta.2" "a version before it" "" prepare_release 7.0 7.0-beta.2
refuses_after "release-notes 7.0;" "a version that is none" "usage: tools/release-notes.sh" \
  prepare_release 7.0 7.0
refuses_after "release-notes 7.1" "a version that the app does not have" \
  "the app has another version than 7.1" prepare_release 7.0 7.1
refuses_after "release-notes 7.0" "a version without a text" "write docs/releases/7.0.md first" \
  prepare_release 7.0 7.1
shorten_history() {
  prepare_release 7.0 7.0
  git rev-parse HEAD >.git/shallow
}
refuses_after "release-notes 7.0" "a clone without the whole history" "git fetch --unshallow" \
  shorten_history
