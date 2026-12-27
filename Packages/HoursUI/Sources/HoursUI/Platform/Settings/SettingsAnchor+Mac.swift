#if os(macOS)
    import AppKit
    import Observation

    /// Holds the window of the settings where the person has put it, and its lower edge above that
    /// of the display.
    ///
    /// A question makes the window higher. It then moves up as far as it has to, and back when the
    /// question closes.
    @MainActor
    @Observable
    final class SettingsAnchor {
        private typealias Design = SettingsWindowDesign

        /// The most height of the text on the display of the window, in points.
        private(set) var highest: Double
        /// The upper edge that the person or the first place has given the window.
        @ObservationIgnored
        private var top = 0.0
        @ObservationIgnored
        private var size = CGSize.zero
        @ObservationIgnored
        private var isSettling = false
        @ObservationIgnored
        private weak var window: NSWindow?
        @ObservationIgnored
        private var tokens: [any NSObjectProtocol] = []

        /// Creates the anchor for the display that has the keys.
        init() {
            highest = Self.highest(on: NSScreen.main)
        }

        /// Returns the most height of the text on a display of a height.
        static func highest(of display: Double) -> Double {
            min(Design.highest, display * Design.partOfDisplay)
        }

        private static func highest(on screen: NSScreen?) -> Double {
            screen.map { highest(of: $0.frame.height) } ?? Design.highest
        }

        /// Holds a window from now on.
        func watch(_ window: NSWindow?) {
            end()
            guard let window else { return }
            (top, size) = (window.frame.maxY, window.frame.size)
            highest = Self.highest(on: window.screen)
            self.window = window
            tokens = [
                token(of: NSWindow.didMoveNotification) { $0.moves($1) },
                token(of: NSWindow.didResizeNotification) { $0.settle($1) },
                token(of: NSWindow.didChangeScreenNotification) { anchor, window in
                    anchor.highest = Self.highest(on: window.screen)
                },
            ]
            // It can open with all its height where there is no room for it.
            settle(window)
        }

        /// Gives the window back the place that the person has chosen, and holds it no longer.
        ///
        /// The system keeps the place, and an open question may have moved the window up.
        func end() {
            if !tokens.isEmpty, let window {
                window.setFrameTopLeftPoint(CGPoint(x: window.frame.minX, y: top))
            }
            tokens.forEach(NotificationCenter.default.removeObserver)
            tokens = []
        }

        /// Does something each time that the window reports an event, before it is drawn again.
        private func token(
            of event: Notification.Name,
            act: @escaping @MainActor (SettingsAnchor, NSWindow) -> Void,
        ) -> any NSObjectProtocol {
            let center = NotificationCenter.default
            return center.addObserver(forName: event, object: window, queue: nil) { [weak self] _ in
                // Windows report on the main thread.
                MainActor.assumeIsolated {
                    if let self, let window = self.window { act(self, window) }
                }
            }
        }

        /// Notes where the person has moved the window.
        ///
        /// A window that gets higher moves too, because the system tells places from below.
        private func moves(_ window: NSWindow) {
            if !isSettling, window.frame.size == size { top = window.frame.maxY }
        }

        /// Puts a window that has got higher or lower where it belongs.
        private func settle(_ window: NSWindow) {
            size = window.frame.size
            guard let display = window.screen?.visibleFrame else { return }
            let foot = max(top - size.height, display.minY + Design.Place.edge)
            guard foot != window.frame.minY else { return }
            isSettling = true
            window.setFrameOrigin(CGPoint(x: window.frame.minX, y: foot))
            isSettling = false
        }

        isolated deinit {
            end()
        }
    }
#endif
