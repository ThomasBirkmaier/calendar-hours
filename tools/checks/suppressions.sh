#!/usr/bin/env bash
# Nothing switches a finding off, so a finding can only be solved, never hidden.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

# The only files that set the tools up. Every other one would hide findings below its folder.
CONFIGURATIONS='^([.]swift-format|[.]swiftlint[.]yml|Packages/[^/]+/Tests/[.]swiftlint[.]yml)$'

lines="$(own_files | LC_ALL=C xargs -0 -r awk -f "${TOOLS_DIR}/suppressions.awk")"
files="$(own_files '*.swiftlint.yml' '*.swift-format' '*.swift-format-ignore' '*shellcheckrc' \
  '*.gitleaks.toml' '*.gitleaksignore' 'zizmor.y*ml' '.github/zizmor.y*ml' \
  '.github/actionlint.y*ml' '*.xctestplan' | tr '\0' '\n' |
  awk -v allowed="${CONFIGURATIONS}" '$0 !~ allowed { print $0 ": sets a tool up" }')"
[[ -z "${lines}${files}" ]] ||
  fail "solve the finding instead of hiding it:"$'\n'"${lines}"$'\n'"${files}"
