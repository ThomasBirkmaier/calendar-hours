#if os(iOS)
    import QuartzCore

    extension CADisplayLink {
        /// Returns a link that calls a method at each refresh of the display.
        static func main(_ target: Any, _ selector: Selector) -> CADisplayLink? {
            CADisplayLink(target: target, selector: selector)
        }
    }
#endif
