#!/usr/bin/env bash
# Every Swift file passes all SwiftLint rules that .swiftlint.yml leaves on.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR}/swift-env.sh"

files="$(count_files '*.swift')"
[[ "${files}" -gt 0 ]] || exit 0
swiftlint lint --strict --quiet --no-cache --config .swiftlint.yml
