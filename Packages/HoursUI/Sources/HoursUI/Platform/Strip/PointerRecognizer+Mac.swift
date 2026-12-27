#if os(macOS)
    import AppKit
    import HoursScreen

    /// Follows a pressed pointer once it has gone a little way.
    ///
    /// The recogniser of the system begins with the first movement.
    final class PointerRecognizer: NSPanGestureRecognizer {
        /// The way of the pointer since it came down.
        private(set) var way = PointerWay()
        /// Takes whether the button is down, from the first moment on.
        var press: ((Bool) -> Void)?

        override func mouseDown(with event: NSEvent) {
            way.press(at: event.locationInWindow)
            press?(true)
            super.mouseDown(with: event)
        }

        override func mouseDragged(with event: NSEvent) {
            way.go(to: event.locationInWindow, at: event.timestamp)
            // Until then a click can still come of it.
            if way.hasBegun { super.mouseDragged(with: event) }
        }

        override func mouseUp(with event: NSEvent) {
            if way.hasBegun { way.go(to: event.locationInWindow, at: event.timestamp) }
            super.mouseUp(with: event)
        }

        override func reset() {
            press?(false)
            super.reset()
        }

        /// Returns the part of the way since the last one, or nil when it says nothing new.
        ///
        /// - Parameter spot: Where the pointer is, from the upper left corner of the strip.
        /// - Returns: The part.
        func takePart(at spot: Spot) -> PointerDrag? {
            Stage(state)
                .map { stage in
                    PointerDrag(stage: stage, spot: spot, way: way.take(), time: way.time)
                }
        }

        deinit {
            // Nothing has to be given back.
        }
    }
#endif
