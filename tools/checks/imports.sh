#!/usr/bin/env bash
# Every target declares the packages that it imports, and all of them lie in this repository. No
# software of third parties is in the app, so the acceptance criterion SR-9c601922b170/AK-sfx4 holds.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/packages/list.sh
source "${TOOLS_DIR}/packages/list.sh"

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
folders="$(package_folders)"
for folder in ${folders}; do
  swift package --package-path "${folder}" --scratch-path "${folder}/.build/manifest" \
    dump-package >"${work}/${folder##*/}.json"
done
node "${TOOLS_DIR}/packages/imports.js" App/CalendarHours.xcodeproj/project.xcproj \
  "${work}"/*.json
