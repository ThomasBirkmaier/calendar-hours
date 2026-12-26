#!/usr/bin/env bash
# Opens the homepage in Chromium and tries it: by finger, mouse and keys, at many sizes, with large
# type, forced colours, no motion, no script and an old browser. Takes about a minute.
# Needs Node with Playwright and its Chromium, so the gate does not run it.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
failed=0
for part in try sizes edges; do
  printf '== %s\n' "${part}"
  node "${here}/${part}.js" || failed=1
done
exit "${failed}"
