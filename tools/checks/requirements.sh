#!/usr/bin/env bash
# The requirements and the practices are complete and consistent.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

for workspace in spec reqseq-practices; do
  [[ -d "${workspace}" ]] || continue
  reqseq workspace check --workspace "${workspace}"
done
