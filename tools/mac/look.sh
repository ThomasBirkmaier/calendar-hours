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

# Prints a file as it is, for a picture in all its pixels.
# Usage: hand_out <name> <file>
hand_out() {
  local bytes sum
  bytes="$(wc -c <"$2" | tr -d ' ')"
  sum="$(cksum <"$2" | cut -d ' ' -f 1)"
  printf 'picture-begin %s.png %s %s\n' "$1" "${bytes}" "${sum}"
  base64 <"$2" | tr -d '\n' | fold -w 2000
  printf '\npicture-end %s.png\n' "$1"
}

# Takes the front window of the app with its shadow, as far as it lies in the usual layer.
# Usage: snap <name> [which of the windows, counted from the front]
snap() {
  local file="${OUT}/$1.png" number
  check_alive "before the picture $1"
  "${OUT}/windows" | sed "s/^/$1: /"
  number="$("${OUT}/windows" | awk -v which="${2:-1}" '
    $2 == 0 && ++seen == which { print $1; exit }')"
  "${LIMIT}" 10 screencapture -x -l "${number}" "${file}" || return 0
  sips -g pixelWidth -g pixelHeight "${file}" | tail -n 2
  hand_out "$1" "${file}"
}

# Goes through what the window shows in one look.
# Usage: go_through <name of the look>
go_through() {
  snap "week-$1"
  press 'keystroke "2" using command down'
  snap "month-$1"
  press 'keystroke "3" using command down'
  snap "year-$1"
  press 'keystroke "1" using command down'
}

"${TOOLS_DIR}/mac/helpers.sh"
"${OUT}/display" &
display="$!"
sleep 8
system_profiler SPDisplaysDataType || true
start_app -settings complete
ask_app 'set position of window 1 to {160, 60}'
ask_app 'set size of window 1 to {1120, 772}'
sleep 2
take screen-light all
go_through light
press 'keystroke "," using command down'
snap settings-light
snap behind-light 2
take settings-screen all
press 'keystroke "w" using command down'
ask 'tell appearance preferences to set dark mode to true'
sleep 2
go_through dark
quit_app
kill "${display}"
exit "${wrong}"
