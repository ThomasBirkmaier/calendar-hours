#if os(macOS)
    import AppKit
    import HoursScreen

    extension SettingsSpot {
        /// Reads the place from the window with the figures of a session, or gives nil without one.
        @MainActor
        init?(_ session: Session) {
            guard let window = NSApplication.shared.figuresWindow, let screen = window.screen,
                let height = NSScreen.screens.first?.frame.maxY
            else { return nil }
            // The system tells places from below.
            func turned(_ frame: CGRect) -> CGRect {
                CGRect(origin: CGPoint(x: frame.minX, y: height - frame.maxY), size: frame.size)
            }
            let room = session.screen.room
            let content = height - window.frame.minY - window.contentLayoutRect.maxY
            figures = turned(window.frame)
            times = content + room.footOfTimes(session.screen.pose(at: session.restsFrom))
            display = turned(screen.visibleFrame)
        }
    }
#endif
