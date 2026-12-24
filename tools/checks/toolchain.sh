#!/usr/bin/env bash
# The compiler is the pinned one, Xcode on the Mac and the Swift toolchain elsewhere, and the
# installed tools are those of tools/pins.txt.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

if [[ "${SYSTEM}" == Darwin ]]; then
  wanted="Xcode $(<.xcode-version)"
  found="$(xcodebuild -version)"
  found="${found%%$'\n'*}"
else
  wanted="Swift version $(<.swift-version)"
  found="$(swift --version 2>/dev/null)"
  found="${found%% (*}"
fi
[[ "${found}" == "${wanted}" ]] || fail "expected ${wanted}, found: ${found}"

cmp -s tools/pins.txt "${TOOLS_STORE}/pins.txt" ||
  fail "the installed tools are not those of tools/pins.txt; run tools/install.sh"
