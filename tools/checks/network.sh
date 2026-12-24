#!/usr/bin/env bash
# No code opens a connection, and the app has no right to. Together with the check `imports`, which
# lists the frameworks, this is the acceptance criterion SR-9c601922b170/AK-krhk: only the settings
# leave the device, through the key-value store of the Apple Account.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

found="$(own_files '*.swift' 'App/*' | LC_ALL=C xargs -0 -r awk -f "${TOOLS_DIR}/network.awk")"
[[ -z "${found}" ]] || fail "the app opens no connection:"$'\n'"${found}"
