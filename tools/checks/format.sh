#!/usr/bin/env bash
# Every Swift file is laid out as swift-format lays it out, and breaks none of its rules.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

own_files '*.swift' | xargs -0 -r swift format lint --strict --parallel
