#!/usr/bin/env bash
# Prints what the system has written down about the app: its crashes, which are refused, and the
# errors in the log.
# Usage: tools/mac/report.sh
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

# Prints why a process has crashed and the functions in which it was. The first line of such a
# report is a value of its own. A report in another form is printed as it is.
tell_crash() {
  tail -n +2 "$1" | jq -r '.usedImages as $images
    | "\(.procName) at \(.captureTime): \(.exception), \(.termination)", "\(.asi)",
      (.threads[.faultingThread].frames[:30][]
        | "  \($images[.imageIndex].name) \(.symbol // .imageOffset)")' | cut -c 1-300 ||
    head -c 4000 "$1"
}

crashes=0
for file in {"${HOME}",}/Library/Logs/DiagnosticReports/*.ips; do
  case "${file##*/}" in
    "${NAME}"* | CalendarHours* | Widgets*)
      crashes=$((crashes + 1))
      printf '%s\n' "${file##*/}"
      tell_crash "${file}"
      ;;
    *) ;;
  esac
done
printf 'crashes: %s\n' "${crashes}"

# The same error can stand there in every second, so each one is counted.
printf 'errors in the log of the system, and how often:\n'
"${LIMIT}" 20 /usr/bin/log show --last 10m --style compact --predicate \
  "process == \"${NAME}\" AND (messageType == error OR messageType == fault)" |
  sed -E 's/^[^[]*\[[0-9a-fx:]+\] //' | sort | uniq -c | sort -rn | head -n 30 |
  cut -c 1-300 || true
[[ "${crashes}" -eq 0 ]] || fail "the app has crashed"
