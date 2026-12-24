#!/usr/bin/env bash
# The requirements and the practices are complete and consistent.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

for workspace in spec reqseq-practices; do
  reqseq workspace check --workspace "${workspace}" --severity warning --json |
    node "${TOOLS_DIR}/requirements.js"
done
