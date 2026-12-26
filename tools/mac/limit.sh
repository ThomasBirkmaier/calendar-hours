#!/usr/bin/env bash
# Runs a command and ends it, with all that it has started, when its time is over. A Mac has no
# `timeout`.
# Usage: tools/mac/limit.sh <seconds> <command> …
set -euo pipefail

# Out of its time, a long command gets so many seconds to write down what it has, a short one less.
grace=15
if (($1 <= 60)); then grace=2; fi
seconds="$1"
shift

# Every job gets a group of processes of its own, and it hears an interrupt, which it would
# otherwise ignore. That is the signal at which xcodebuild still finishes its results.
set -m
"$@" </dev/null &
command="$!"
{
  sleep "$((seconds - grace))"
  printf 'stopped, because its %s s are over: %s\n' "${seconds}" "${1##*/}"
  kill -INT -- "-${command}"
  sleep "${grace}"
  kill -KILL -- "-${command}"
} >&2 2>/dev/null &
clock="$!"
disown "${clock}"

status=0
# Otherwise bash would tell of a signal that has ended it.
wait "${command}" 2>/dev/null || status="$?"
kill -KILL -- "-${clock}" "-${command}" 2>/dev/null || true
exit "${status}"
