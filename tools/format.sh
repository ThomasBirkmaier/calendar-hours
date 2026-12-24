#!/usr/bin/env bash
# Lays out every Swift file as the gate wants it.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

own_files '*.swift' | xargs -0 -r swift format format --in-place --parallel
