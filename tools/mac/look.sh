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

[[ -d "${APP}" ]] || fail "there is no app to start"
# macOS 27 keeps the right to ask in a place that GitHub may not have been able to prepare.
answer="$(ask 'get name of first process')"
[[ -n "${answer}" ]] || go_blind

# Sends what a trackpad sends: a line for each event with its phase, the phase of its momentum and
# its way to the right and down.
mkdir -p "${OUT}/swipe"
cat >"${OUT}/swipe/main.swift" <<'END'
import AppKit

let arguments = CommandLine.arguments
let place = CGPoint(x: Double(arguments[1])!, y: Double(arguments[2])!)
print("may post: \(CGPreflightPostEventAccess())")
CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: place, mouseButton: .left)?
    .post(tap: .cghidEventTap)
usleep(300_000)
while let line = readLine() {
    let parts = line.split(separator: " ").compactMap { Int32($0) }
    let event = CGEvent(
        scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2, wheel1: parts[3],
        wheel2: parts[2], wheel3: 0)!
    event.location = place
    event.setIntegerValueField(.scrollWheelEventScrollPhase, value: Int64(parts[0]))
    event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: Int64(parts[1]))
    event.post(tap: .cghidEventTap)
    usleep(8_000)
}
END
swiftc -o "${OUT}/swipe/swipe" "${OUT}/swipe/main.swift"

# What the system says about scrolling in its own files.
sdk="$(xcrun --sdk macosx --show-sdk-path)"
kit="${sdk}/System/Library/Frameworks/AppKit.framework/Headers"
for file in NSEvent NSGestureRecognizer NSPanGestureRecognizer NSScrollView NSView NSResponder NSWindow; do
  printf '\n%s:\n' "${file}"
  grep -n -i -B 6 'macos(27\|macosx(27\|macos(26' "${kit}/${file}.h" | cut -c 1-260 | head -n 90 || true
done
printf '\nscrolling in NSGestureRecognizer:\n'
grep -n -i 'scroll' "${kit}"/NSGesture*.h "${kit}/NSPanGestureRecognizer.h" "${kit}/NSEvent.h" |
  sed "s|${kit}/||" | cut -c 1-300 | head -n 60 || true

# Two plain windows, one of AppKit alone and one of SwiftUI, that tell what comes to them.
mkdir -p "${OUT}/plain"
cat >"${OUT}/plain/main.swift" <<'END'
import SwiftUI

func tell(_ text: String) { FileHandle.standardError.write(Data((text + "\n").utf8)) }

final class Watcher: NSView {
    var name = ""
    var takes = true
    var monitor: Any?
    override func viewWillMove(toWindow next: NSWindow?) {
        super.viewWillMove(toWindow: next)
        tell("\(name) moves to window \(next?.windowNumber ?? -1)")
        guard next != nil, monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .any) { [name] event in
            if event.type == .scrollWheel {
                tell("\(name) monitor: wheel \(event.phase.rawValue) \(event.scrollingDeltaX)")
            } else if event.type != .mouseMoved {
                tell("\(name) monitor: type \(event.type.rawValue)")
            }
            return event
        }
    }
    override func hitTest(_ point: NSPoint) -> NSView? { takes ? super.hitTest(point) : nil }
    override func scrollWheel(with event: NSEvent) {
        tell("\(name) view: wheel \(event.phase.rawValue) \(event.scrollingDeltaX)")
        super.scrollWheel(with: event)
    }
}

struct Watch: NSViewRepresentable {
    let name: String
    let takes: Bool
    func makeNSView(context: Context) -> Watcher {
        let view = Watcher()
        (view.name, view.takes) = (name, takes)
        return view
    }
    func updateNSView(_: Watcher, context: Context) {}
}

struct Plain: App {
    var body: some Scene {
        WindowGroup("Plain") {
            VStack(spacing: 0) {
                Color.clear.contentShape(.rect).background { Watch(name: "behind", takes: false) }
                    .frame(width: 400, height: 150)
                Watch(name: "front", takes: true).frame(width: 400, height: 150)
                ScrollView(.horizontal) { Color.red.frame(width: 4_000, height: 150) }
                    .frame(width: 400, height: 150)
                    .onScrollGeometryChange(for: Double.self) {
                        $0.contentOffset.x
                    } action: { tell("list at \($1)") }
            }
        }
    }
}

NSApplication.shared.setActivationPolicy(.regular)
if CommandLine.arguments.contains("kit") {
    let place = NSRect(x: 100, y: 200, width: 400, height: 450)
    let window = NSWindow(contentRect: place, styleMask: [.titled], backing: .buffered, defer: false)
    let view = Watcher(frame: place)
    view.name = "kit"
    window.contentView = view
    window.makeKeyAndOrderFront(nil)
    NSApplication.shared.activate()
    NSApplication.shared.run()
} else {
    Plain.main()
}
END
swiftc -swift-version 5 -o "${OUT}/plain/plain" "${OUT}/plain/main.swift"

# Prints the rest of a swipe to the left behind its first events.
rest() {
  local count
  for ((count = 0; count < 20; count++)); do printf '2 0 -10 0\n'; done
  printf '4 0 0 0\n0 1 -10 0\n'
  for ((count = 0; count < 12; count++)); do printf '0 2 -6 0\n'; done
  printf '0 3 0 0\n'
}

# Sends a swipe over a place in the window and prints what the window shows then.
# Usage: swipe <name> <left> <top> <first events>
swipe() {
  local corner
  press 'keystroke "t" using command down'
  corner="$(ask_app 'get position of window 1')"
  : >"${OUT}/app.log"
  printf '%s, before: ' "$1"
  ask_app 'get name of window 1'
  printf '%s\n' "${@:4}" >"${OUT}/swipe/events"
  rest >>"${OUT}/swipe/events"
  "${LIMIT}" 20 "${OUT}/swipe/swipe" "$((${corner%%,*} + $2))" "$((${corner##*, } + $3))" \
    <"${OUT}/swipe/events" || printf 'the swipe has failed\n'
  sleep 2
  printf '%s, after: ' "$1"
  ask_app 'get name of window 1'
  tr -d '\0' <"${OUT}/app.log" | head -n 12
}

# Sends the same to a plain window, over some heights below its top.
# Usage: plain <kind> <height> …
plain() {
  local pid corner down
  "${OUT}/plain/plain" "$1" 2>"${OUT}/plain/$1.log" &
  pid="$!"
  sleep 5
  corner="$(ask 'get position of window 1 of process "plain"')"
  printf '\n%s stands at %s\n' "$1" "${corner}"
  cat "${OUT}/plain/$1.log"
  printf '%s\n' '128 0 0 0' '1 0 -6 0' >"${OUT}/swipe/events"
  rest >>"${OUT}/swipe/events"
  for down in "${@:2}"; do
    : >"${OUT}/plain/$1.log"
    "${LIMIT}" 20 "${OUT}/swipe/swipe" "$((${corner%%,*} + 200))" "$((${corner##*, } + down))" \
      <"${OUT}/swipe/events" || true
    sleep 1
    printf '%s, %s below its top:\n' "$1" "${down}"
    tr -d '\0' <"${OUT}/plain/$1.log" | sort | uniq -c | sort -rn | head -n 14
  done
  kill "${pid}"
}
plain kit 200
plain swift 100 250 400

start_app "-NSWindow Frame main" "0 0 1120 720 0 0 1120 743 "
printf 'at the start:\n'
head -n 20 "${OUT}/app.log"
take week-light
swipe ideal 500 640 '128 0 0 0' '1 0 -6 0'
swipe above 500 300 '128 0 0 0' '1 0 -6 0'
take after
quit_app
exit "${wrong}"
