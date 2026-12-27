#if os(macOS)
    import AppKit
    import os

    /// Sees every turn of a wheel and every swipe of two fingers in its window.
    ///
    /// The system gives them to the view under the pointer, but a swipe moves the strip from
    /// everywhere in the window.
    final class WheelView: NSView {
        private let report: (Swipe) -> Void
        private var reader = SwipeReader()
        private var monitor: Any?
        private var all: Any?
        private weak var home: NSWindow?

        /// Creates the view, which lies where the strip is.
        ///
        /// - Parameter report: Takes a part of a swipe or a turn that means the strip.
        init(report: @escaping (Swipe) -> Void) {
            self.report = report
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder _: NSCoder) { nil }

        private static func tell(_ text: String) {
            FileHandle.standardError.write(Data((text + "\n").utf8))
            Logger(subsystem: "probe", category: "wheel").notice("\(text, privacy: .public)")
        }

        override func viewWillMove(toWindow next: NSWindow?) {
            super.viewWillMove(toWindow: next)
            endWatch()
            home = next
            Self.tell("moves to window \(next?.windowNumber ?? -1)")
            guard next != nil else { return }
            let kind = NSEvent.EventTypeMask.scrollWheel
            monitor = NSEvent.addLocalMonitorForEvents(matching: kind) { [weak self] event in
                Self.tell("monitor, view is there: \(self != nil)")
                return self?.take(event) == true ? nil : event
            }
            all = NSEvent.addLocalMonitorForEvents(matching: .any) { event in
                if event.type != .mouseMoved { Self.tell("event of type \(event.type.rawValue)") }
                return event
            }
        }

        /// Leaves the pointer to what lies above and below this view.
        override func hitTest(_: NSPoint) -> NSView? { nil }

        /// Hands an event of its window on, and returns whether it was meant for the strip.
        func take(_ event: NSEvent) -> Bool {
            let seen =
                "\(event.phase.rawValue) \(event.momentumPhase.rawValue) \(event.scrollingDeltaX) "
                + "\(event.scrollingDeltaY) \(event.windowNumber) \(home?.windowNumber ?? -1)"
            Self.tell(seen)
            guard event.windowNumber == home?.windowNumber else { return false }
            let isOverStrip = bounds.contains(convert(event.locationInWindow, from: nil))
            let swipes = reader.read(WheelTurn(event), isOverStrip: isOverStrip)
            swipes.forEach(report)
            return !swipes.isEmpty
        }

        private func endWatch() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            if let all { NSEvent.removeMonitor(all) }
            all = nil
        }

        isolated deinit {
            endWatch()
        }
    }
#endif
