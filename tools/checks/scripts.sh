#!/usr/bin/env bash
# Every shell script passes all checks of ShellCheck, the optional ones included.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

own_files '*.sh' '.githooks/*' | xargs -0 -r shellcheck --enable=all --external-sources
