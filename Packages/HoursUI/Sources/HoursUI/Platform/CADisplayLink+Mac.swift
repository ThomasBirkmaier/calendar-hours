#if os(macOS)
    import AppKit
    import QuartzCore

    extension CADisplayLink {
        /// Returns a link that calls a method at each refresh of the display with the focus, or
        /// nil when there is no display.
        static func main(_ target: Any, _ selector: Selector) -> CADisplayLink? {
            NSScreen.main?.displayLink(target: target, selector: selector)
        }
    }
#endif
