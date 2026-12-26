#!/usr/bin/env bash
# The homepage keeps its own promise: it loads nothing from other hosts and keeps nothing on the
# device. Each address in it that leads to one of its own files is right.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

own_files 'site/*' | xargs -0 -r node "${TOOLS_DIR}/site/promise.js"
