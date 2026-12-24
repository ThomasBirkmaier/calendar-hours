#!/usr/bin/env bash
# The compiler is the pinned one: Xcode on the Mac, the Swift toolchain elsewhere.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

if [[ "${SYSTEM}" == Darwin ]]; then
  wanted="Xcode $(<.xcode-version)"
  found="$(xcodebuild -version)"
else
  wanted="Swift version $(<.swift-version)"
  found="$(swift --version 2>/dev/null)"
fi
[[ "${found}" == *"${wanted}"* ]] || fail "expected ${wanted}, found: ${found%%$'\n'*}"
