#!/usr/bin/env bash
# Every Swift file passes all SwiftLint rules that .swiftlint.yml leaves on. A .swiftlint.yml in the
# test folder of a package adds to it.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/swift-env.sh
source "${TOOLS_DIR}/swift-env.sh"

# Named one by one, so that neither a build that runs at the same time nor `excluded` changes them.
own_files '*.swift' | xargs -0 -r swiftlint lint --strict --quiet --no-cache
