#!/usr/bin/env bash
# Neither the files, staged or not, nor the history hold a credential.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

# gitleaks reports success also when it could not read everything, so whatever it says is a failure.
scan() {
  local found
  if ! found="$(gitleaks "$@" --no-banner --no-color --redact --verbose --log-level=warn \
    --ignore-gitleaks-allow 2>&1)" || [[ -n "${found}" ]]; then
    fail "gitleaks $*:"$'\n'"${found}"
  fi
}

scan_files() {
  project_files | copy_files "${files}"
  cd "${files}"
  scan dir .
}

scan_messages() {
  {
    git log --all --format=%B
    git for-each-ref --format='%(contents)' refs/tags
  } | scan stdin
}

files="$(mktemp -d)"
trap 'rm -rf "${files}"' EXIT
jobs=()
# With -m, Git also shows what a merge itself changed.
scan git . --log-opts="--all --full-history -m" &
jobs+=("$!")
scan git --pre-commit --staged . &
jobs+=("$!")
scan_files &
jobs+=("$!")
scan_messages &
jobs+=("$!")

failed=0
for job in "${jobs[@]}"; do
  wait "${job}" || failed=1
done
exit "${failed}"
