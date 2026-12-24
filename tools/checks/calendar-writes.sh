#!/usr/bin/env bash
# No code creates, changes or deletes a calendar event, which is the acceptance criterion
# SR-c8bce72a41d5/AK-k7ch, and nothing asks for an access that only serves to add events.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

found="$(own_files '*.swift' '*.xcconfig' '*.plist' |
  LC_ALL=C xargs -0 -r awk -f "${TOOLS_DIR}/calendar-writes.awk")"
[[ -z "${found}" ]] || fail "the app only reads the calendars:"$'\n'"${found}"
