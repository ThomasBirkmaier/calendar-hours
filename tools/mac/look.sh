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

# Sends what a trackpad sends: a line for each event with its phase, the phase of its momentum and
# its way to the right and down.
mkdir -p "${OUT}/swipe"
cat >"${OUT}/swipe/main.swift" <<'END'
import AppKit

// Sends a swipe of one kind to a place, and tells what of it passes the system.
let arguments = CommandLine.arguments
let place = CGPoint(x: Double(arguments[1])!, y: Double(arguments[2])!)
let kind = arguments[3]
var seen = [String: Int]()

func listen(_ name: String, _ location: CGEventTapLocation) {
    let port = CGEvent.tapCreate(
        tap: location, place: .tailAppendEventTap, options: .listenOnly,
        eventsOfInterest: CGEventMask(1 << 22 | 1 << 5),
        callback: { _, type, event, info in
            let name = Unmanaged<NSString>.fromOpaque(info!).takeUnretainedValue() as String
            seen["\(name) type \(type.rawValue)", default: 0] += 1
            return Unmanaged.passUnretained(event)
        }, userInfo: Unmanaged.passRetained(name as NSString).toOpaque())
    guard let port else { return print("no tap \(name)") }
    CFRunLoopAddSource(
        CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
}

func rest(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

listen("session", .cgSessionEventTap)
listen("annotated", .cgAnnotatedSessionEventTap)
let source = CGEventSource(stateID: kind.contains("source") ? .hidSystemState : .privateState)
let tap: CGEventTapLocation = kind.contains("session") ? .cgSessionEventTap : .cghidEventTap
CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: place, mouseButton: .left)?
    .post(tap: tap)
rest(0.3)
var steps: [(phase: Int64, momentum: Int64, way: Int32)] = [(128, 0, 0), (1, 0, -6)]
steps += Array(repeating: (2, 0, -10), count: 20) + [(4, 0, 0), (0, 1, -10)]
steps += Array(repeating: (0, 2, -6), count: 12) + [(0, 3, 0)]
for step in steps {
    let isLine = kind.contains("line")
    let event = CGEvent(
        scrollWheelEvent2Source: source, units: isLine ? .line : .pixel, wheelCount: 2, wheel1: 0,
        wheel2: isLine ? step.way.signum() : step.way, wheel3: 0)!
    if kind.contains("phase") {
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value: step.phase)
        event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: step.momentum)
    }
    if kind.contains("place") { event.location = place }
    event.post(tap: tap)
    rest(0.008)
}
rest(0.3)
print("\(kind): \(seen.sorted { $0.key < $1.key })")
END
swiftc -o "${OUT}/swipe/swipe" "${OUT}/swipe/main.swift"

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

KINDS=(line pixel pixel-source pixel-session phase phase-source phase-session phase-source-place)

# Sends swipes of all kinds over a place in the window and prints what the window shows then.
# Usage: swipe <name> <left> <top>
swipe() {
  local corner kind
  for kind in "${KINDS[@]}"; do
    press 'keystroke "t" using command down'
    corner="$(ask_app 'get position of window 1')"
    : >"${OUT}/app.log"
    "${LIMIT}" 20 "${OUT}/swipe/swipe" "$((${corner%%,*} + $2))" "$((${corner##*, } + $3))" \
      "${kind}" || printf 'the swipe has failed\n'
    sleep 1
    printf '%s, %s leads to: ' "$1" "${kind}"
    ask_app 'get name of window 1'
    tr -d '\0' <"${OUT}/app.log" | sort | uniq -c | sort -rn | head -n 5
  done
}

# Sends the same to a plain window, over some heights below its top.
# Usage: plain <kind> <height> …
plain() {
  local pid corner down kind
  "${OUT}/plain/plain" "$1" 2>"${OUT}/plain/$1.log" &
  pid="$!"
  sleep 6
  corner="$(ask 'get position of window 1 of process "plain"')"
  printf '\n%s stands at %s\n' "$1" "${corner}"
  cat "${OUT}/plain/$1.log"
  for down in "${@:2}"; do
    for kind in "${KINDS[@]}"; do
      : >"${OUT}/plain/$1.log"
      "${LIMIT}" 20 "${OUT}/swipe/swipe" "$((${corner%%,*} + 200))" \
        "$((${corner##*, } + down))" "${kind}" || true
      printf '%s, %s below its top:\n' "$1" "${down}"
      tr -d '\0' <"${OUT}/plain/$1.log" | sort | uniq -c | sort -rn | head -n 6
    done
  done
  kill "${pid}"
  wait "${pid}" || true
}
plain kit 200
plain swift 100 250 400

start_app "-NSWindow Frame main" "0 0 1120 720 0 0 1120 743 "
printf 'at the start:\n'
head -n 20 "${OUT}/app.log"
swipe strip 500 640
swipe above 500 300
take after
quit_app

# What the UI tests of Xcode send.
tests=("${PWD}/${PRODUCTS}"/*.xctestrun)
"${LIMIT}" 150 xcodebuild test-without-building -xctestrun "${tests[0]}" \
  -destination 'platform=macOS,arch=arm64' -parallel-testing-enabled NO \
  -only-testing:CalendarHoursUITests/StripTouchTests/testTwoFingersMoveTheStrip \
  >"${OUT}/one.log" 2>&1 || true
grep -E 'Test Case|error: ' "${OUT}/one.log" | cut -c 1-300 || true
log show --last 3m --style compact --predicate 'subsystem == "probe"' |
  cut -c 1-200 | tail -n 60 || true
exit "${wrong}"
