#!/usr/bin/env bash
# Starts the app as a person does, with invented calendars, and takes pictures of its window. The
# script goes by the menus and the keys, as they lead to the same places in a window of every size.
# Usage: tools/mac/look.sh
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

TODAY=2026-10-14
# So much of what lies around the window is in its picture, too, such as its shadow.
AROUND=24
wrong=0
# Whether the system tells where the window is and takes keys for it.
sees=true

# Asks the system for something. Without an answer, it says why, and the pictures go on.
ask() {
  "${LIMIT}" 10 osascript -e "tell application \"System Events\" to $1" || true
}

# Asks for something of the app, such as its window.
ask_app() {
  ask "tell process \"${NAME}\" to $1"
}

# Presses a key and waits until everything has come to rest.
# Usage: press <key as AppleScript names it>
press() {
  ask_app 'set frontmost to true'
  ask "$1"
  sleep 2
}

# Refuses to go on without the app.
check_alive() {
  pgrep -x "${NAME}" >/dev/null || fail "the app is gone: $1"
}

# Goes on without the answers of the system. Its question whether this script may ask lies over the
# app, so it goes.
go_blind() {
  printf 'the system does not answer, so the pictures show the whole screen\n'
  sees=false
  wrong=1
  killall UserNotificationCenter universalAccessAuthWarn 2>/dev/null || true
}

# Takes a picture of the window, or of the whole screen when asked for or when nobody tells where
# the window is.
# Usage: take <name> [all]
take() {
  local place="" file="${OUT}/$1.png"
  check_alive "before the picture $1"
  if [[ "${2:-}" != all && "${sees}" == true ]]; then
    place="$(ask_app 'get {position, size} of window 1' | awk -F ', *' -v around="${AROUND}" '
      NF == 4 {
        left = $1 > around ? $1 - around : 0
        top = $2 > around ? $2 - around : 0
        right = $1 + $3 + around
        bottom = $2 + $4 + around
        print "-R" left "," top "," (right - left) "," (bottom - top)
      }')"
  fi
  if "${LIMIT}" 10 screencapture -x "${place:--m}" "${file}"; then
    show_picture "$1" "${file}"
  else
    printf 'the system took no picture %s\n' "$1"
    wrong=1
  fi
}

# Starts the app and waits for its window with figures, which then has the name of the week.
# Usage: start_app <further option of the app> …
start_app() {
  local title="" start="${SECONDS}"
  open "${APP}" --args -invented "${TODAY}" -AppleLocale en_GB "$@"
  if [[ "${sees}" != true ]]; then
    sleep 10
    check_alive "after its start"
    return
  fi
  while [[ -z "${title}" || "${title}" == "${NAME}" ]] && ((SECONDS - start < 20)); do
    sleep 1
    title="$(ask_app 'get name of window 1' 2>/dev/null)"
  done
  printf 'after %s s, the name of the window is: %s\n' "$((SECONDS - start))" "${title:-unknown}"
  check_alive "after its start"
  sleep 2
  if [[ -z "${title}" || "${title}" == "${NAME}" ]]; then
    wrong=1
    tell_why
  fi
  if [[ -z "${title}" ]]; then go_blind; fi
}

# Says what the app does instead of showing its figures.
tell_why() {
  # Unlike before, this tells of a missing permission as well.
  ask_app 'get name of every window'
  "${LIMIT}" 10 sample "${NAME}" 1 -file "${OUT}/sample.txt" >/dev/null || return 0
  sed -n '/^Call graph/,$p' "${OUT}/sample.txt" | head -n 50 | cut -c 1-200 || true
}

# Ends the app by its own key, as far as it hears one.
quit_app() {
  if [[ "${sees}" == true ]]; then
    press 'keystroke "q" using command down'
    pgrep -x "${NAME}" >/dev/null || return 0
    printf 'the app did not end by its key\n'
    wrong=1
  fi
  pkill -x "${NAME}" || true
  sleep 1
}

# Prints all that the system knows of the strip and of the probes.
look_around() {
  cat >"${OUT}/strip.applescript" <<'SCRIPT'
tell application "System Events" to tell process "Calendar Hours"
  set found to "title " & (name of window 1)
  set all_ to entire contents of window 1
  repeat with number_ from 1 to count of all_
    set one to item number_ of all_
    set line_ to linefeed & "ELEMENT "
    repeat with name_ in {"AXRole", "AXIdentifier", "AXDescription", "AXValue", "AXValueDescription"}
      try
        set line_ to line_ & " | " & name_ & "=" & (value of attribute name_ of one as text)
      on error message_
        set line_ to line_ & " | " & name_ & "?"
      end try
    end repeat
    set done_ to ""
    try
      repeat with action_ in (every action of one)
        set done_ to done_ & " " & (name of action_)
      end repeat
    on error message_
      set done_ to message_
    end try
    set line_ to line_ & " | actions" & done_
    if done_ contains "AXIncrement" and line_ contains "AXIdentifier=strip" then
      perform action "AXIncrement" of one
      delay 2
      set line_ to line_ & " | then " & (name of window 1)
    end if
    set found to found & line_
  end repeat
  return found
end tell
SCRIPT
  "${LIMIT}" 90 osascript "${OUT}/strip.applescript" 2>&1 || true
}

[[ -d "${APP}" ]] || fail "there is no app to start"
# macOS 27 keeps the right to ask in a place that GitHub may not have been able to prepare.
answer="$(ask 'get name of first process')"
[[ -n "${answer}" ]] || go_blind
start_app
take week-light
if [[ "${sees}" == true ]]; then look_around; fi
quit_app
if [[ "${sees}" != true ]]; then
  start_app -AppleInterfaceStyle Dark
  take week-dark
  quit_app
fi
# The first start opens the settings by itself, beside the window with the figures.
start_app -settings empty
take first-start-light all
quit_app
start_app -settings empty "-NSWindow Frame main" "0 0 440 720 0 0 1120 743 "
take first-start-narrow all
quit_app
exit "${wrong}"
