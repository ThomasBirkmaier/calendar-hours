#!/usr/bin/env bash
# Neither the files nor the history hold a credential.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

gitleaks git --no-banner --redact --log-level=warn .
gitleaks git --no-banner --redact --log-level=warn --pre-commit --staged .
