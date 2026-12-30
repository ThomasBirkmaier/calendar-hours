#!/usr/bin/env bash
# Takes the rights that need an Apple account from a copy of the project. Without a certificate, the
# system ends an app at its start that has one of them, and asks a person about the group. With invented
# calendars, the app needs none.
# Usage: tools/mac/rights.sh <folder of the copy>
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

rights="$1/App/Config/Mac.entitlements"
product="$1/App/Config/Product.xcconfig"
if [[ "$1" -ef "${PWD}" ]]; then fail "this changes only a copy"; fi
/usr/libexec/PlistBuddy -c 'Delete :com.apple.security.application-groups' \
  -c 'Delete :com.apple.developer.ubiquity-kvstore-identifier' "${rights}"
if grep 'com[.]apple[.]developer' "${rights}" >&2; then
  fail "Mac.entitlements has another right that needs an Apple account"
fi
grep -q 'REGISTER_APP_GROUPS = YES' "${product}" || fail "Product.xcconfig registers no groups"
sed 's/REGISTER_APP_GROUPS = YES/REGISTER_APP_GROUPS = NO/' "${product}" >"${product}.new"
mv "${product}.new" "${product}"
