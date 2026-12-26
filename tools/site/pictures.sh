#!/usr/bin/env bash
# Makes every picture of the homepage from the pictures of the app, then the one for links to it.
# Usage: tools/site/pictures.sh <checkout of the branch "pictures"> [name of a picture …]
# Needs Python with Pillow, and Node with Playwright and its Chromium.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
python3 -I "${here}/make-pictures.py" "$@"
node "${here}/make-share.js"
