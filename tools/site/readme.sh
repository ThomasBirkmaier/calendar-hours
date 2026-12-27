#!/usr/bin/env bash
# Makes the pictures of README.md from the homepage as it is in site/. Takes half a minute.
# Needs Node with Playwright and its Chromium, and Python with Pillow.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
frames="$(mktemp -d)"
trap 'rm -rf "${frames}"' EXIT
node "${here}/readme-frames.js" "${frames}"
python3 -I "${here}/readme-pictures.py" "${frames}"
