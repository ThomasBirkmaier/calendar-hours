#!/usr/bin/env bash
# Gives a Mac of GitHub motion and glass. It has less of both, unlike the Mac of most people, and
# some tests look at a movement.
# Usage: tools/mac/effects.sh
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

[[ "${SYSTEM}" == Darwin && "${RUNNER_ENVIRONMENT:-}" == github-hosted ]] ||
  fail "this changes settings only on a Mac of GitHub"
for effect in reduceMotion reduceTransparency; do
  defaults write com.apple.universalaccess "${effect}" -bool false || true
  printf '%s: ' "${effect}"
  defaults read com.apple.universalaccess "${effect}" || true
done
