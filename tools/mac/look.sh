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
  pgrep -x "${NAME}" >/dev/null && return
  printf 'the app is gone: %s\n' "$1"
  wrong=1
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
  open --stderr "${PWD}/${OUT}/app.log" "${APP}" --args -invented "${TODAY}" -AppleLocale en_GB "$@"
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
  fi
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

[[ -d "${APP}" ]] || fail "there is no app to start"
# macOS 27 keeps the right to ask in a place that GitHub may not have been able to prepare.
answer="$(ask 'get name of first process')"
[[ -n "${answer}" ]] || fail "the system does not answer"

# Sends what two real fingers and their momentum have sent, or drags with the button of a mouse.
mkdir -p "${OUT}/swipe"
cat >"${OUT}/swipe/main.swift" <<'END'
import AppKit

let arguments = CommandLine.arguments
let place = CGPoint(x: Double(arguments[1])!, y: Double(arguments[2])!)
let source = CGEventSource(stateID: .hidSystemState)

func rest(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

func mouse(_ type: CGEventType, _ way: Double) {
    let spot = CGPoint(x: place.x + way, y: place.y)
    CGEvent(mouseEventSource: source, mouseType: type, mouseCursorPosition: spot, mouseButton: .left)?
        .post(tap: .cghidEventTap)
}

func scroll(_ phase: Int64, _ momentum: Int64, _ right: Int32, _ down: Int32) {
    let event = CGEvent(
        scrollWheelEvent2Source: source, units: .pixel, wheelCount: 2, wheel1: down, wheel2: right,
        wheel3: 0)!
    event.setIntegerValueField(.scrollWheelEventScrollPhase, value: phase)
    event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: momentum)
    event.post(tap: .cghidEventTap)
    rest(0.008)
}

mouse(.mouseMoved, 0)
rest(0.3)
if arguments[3] == "drag" {
    mouse(.leftMouseDown, 0)
    rest(0.05)
    for step in 1...30 {
        mouse(.leftMouseDragged, Double(step) * -10)
        rest(0.008)
    }
    mouse(.leftMouseUp, -300)
} else if arguments[3] == "click" {
    mouse(.leftMouseDown, 0)
    rest(0.05)
    mouse(.leftMouseUp, 0)
} else {
    let fingers: [(Int32, Int32)] = [
        (-1, 0), (-2, 0), (-2, 0), (-4, 0), (-4, 1), (-6, 1), (-8, 2), (-11, 3), (-16, 4), (-21, 6),
        (-27, 9), (-36, 13), (-26, 12), (-23, 8),
    ]
    scroll(128, 0, 0, 0)
    rest(0.03)
    for (index, way) in fingers.enumerated() { scroll(index == 0 ? 1 : 2, 0, way.0, way.1) }
    scroll(4, 0, 0, 0)
    for (index, way) in stride(from: Int32(-41), to: 0, by: 1).enumerated() {
        scroll(0, index == 0 ? 1 : 2, way, 0)
    }
    scroll(0, 3, 0, 0)
}
rest(1)
END
swiftc -o "${OUT}/swipe/swipe" "${OUT}/swipe/main.swift"

# Prints the names of the windows of the app with their places.
tell_windows() {
  printf 'windows: '
  ask_app 'get {name, position, size} of windows'
}

# Closes the window of the settings by its button, because a key would go to the window in front.
close_settings() {
  ask_app 'click button 1 of (first window whose name contains "ettings")'
}

# Lets a hand do something over the strip of the window with the figures and prints what comes of
# it: what the monitor sees, what the reader makes of it and where the hand leads the strip.
# Usage: act <name> <drag, click or swipe>
act() {
  local corner
  : >"${OUT}/app.log"
  corner="$(ask_app 'get position of (first window whose name contains "eek")')"
  "${LIMIT}" 20 "${OUT}/swipe/swipe" "$((${corner%%,*} + 400))" "$((${corner##*, } + 640))" "$2" ||
    printf 'the hand has failed\n'
  sleep 1
  printf '\n%s, %s over %s leads to: ' "$1" "$2" "${corner}"
  tell_windows
  tr -d '\0' <"${OUT}/app.log" | cut -c 1-160 >"${OUT}/act.log"
  grep -c '^turn' "${OUT}/act.log" || true
  grep -v '^turn' "${OUT}/act.log" | head -n 4 || true
  grep '^hand' "${OUT}/act.log" | tail -n 2 || true
}

wide=("-NSWindow Frame main" "0 0 1120 720 0 0 1120 743 ")

printf '\n== the first start with the calendars of this Mac\n'
open --stderr "${PWD}/${OUT}/app.log" "${APP}" --args -AppleLocale en_GB "${wide[@]}"
sleep 6
"${LIMIT}" 20 "${OUT}/swipe/swipe" 76 446 click || printf 'the hand has failed\n'
sleep 3
take asks all
ask 'get name of every process whose (count of windows) > 0'
for process in UserNotificationCenter CoreServicesUIAgent; do
  printf '%s: ' "${process}"
  ask "get {name, position, size} of windows of process \"${process}\""
  ask "get {name, position, size} of buttons of windows of process \"${process}\""
done
ask 'click button "Allow Full Access" of window 1 of process "UserNotificationCenter"'
sleep 4
take allowed all
cat "${OUT}/app.log"
tell_windows
act 'after the question of the system' swipe
act 'after the question of the system' drag
act 'after the question of the system' swipe
close_settings
sleep 1
tell_windows
act 'after the settings' swipe
act 'after the settings' drag
take real all
pkill -x "${NAME}" || true
sleep 2

printf '\n== the second start with them\n'
open --stderr "${PWD}/${OUT}/app.log" "${APP}" --args -AppleLocale en_GB "${wide[@]}"
sleep 6
cat "${OUT}/app.log"
tell_windows
act 'at the second start' swipe
take second all
pkill -x "${NAME}" || true
printf '\n== the first start with invented calendars\n'
start_app -settings empty "${wide[@]}"
cat "${OUT}/app.log"
tell_windows
take first all
act 'with the settings open' swipe
close_settings
sleep 1
act 'after the settings' swipe
act 'after the settings' click
act 'after the settings' swipe
act 'after the settings' drag
act 'after the settings' swipe
take later all
quit_app

exit "${wrong}"
