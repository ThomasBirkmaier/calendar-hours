#!/usr/bin/env bash
# Every shell script passes all checks of ShellCheck, the optional ones included.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"

# A script is known by its name or by its first line.
own_files '*' |
  LC_ALL=C xargs -0 -r awk '
    FNR == 1 && (FILENAME ~ /[.]sh$/ || /^#!.*[\/ ](ba|da|k|z)?sh( |$)/) { print FILENAME }' |
  tr '\n' '\0' | xargs -0 -r shellcheck --enable=all --external-sources
