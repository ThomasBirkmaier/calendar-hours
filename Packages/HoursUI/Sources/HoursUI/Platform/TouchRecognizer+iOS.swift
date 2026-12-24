#if os(iOS)
    import UIKit

    /// Tells when the first finger comes down and when the last one leaves.
    ///
    /// It begins with the touch itself, while the gestures of the system wait for a movement. It
    /// takes nothing away from others, and no other recogniser ends it.
    final class TouchRecognizer: UIGestureRecognizer {
        /// A finger that has gone further than this, in points, does not tap.
        private static let slack = 10.0

        /// When the first finger came down, in seconds since the device has started.
        private(set) var start: TimeInterval = 0
        /// Where the finger tapped in the window, or nil when it did something else.
        private(set) var tap: CGPoint?

        private var fingers: Set<UITouch> = []

        /// Creates the recogniser, which leaves every touch to the views as well.
        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesEnded = false
        }

        override func touchesBegan(_ touches: Set<UITouch>, with _: UIEvent) {
            fingers.formUnion(touches)
            tap = fingers.count == 1 ? touches.first?.location(in: nil) : nil
            guard state == .possible else { return }
            start = touches.first?.timestamp ?? ProcessInfo.processInfo.systemUptime
            state = .began
        }

        override func touchesMoved(_ touches: Set<UITouch>, with _: UIEvent) {
            guard let tap, let point = touches.first?.location(in: nil) else { return }
            if hypot(point.x - tap.x, point.y - tap.y) > Self.slack { self.tap = nil }
        }

        override func touchesEnded(_ touches: Set<UITouch>, with _: UIEvent) {
            fingers.subtract(touches)
            if fingers.isEmpty { state = .ended }
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with _: UIEvent) {
            fingers.subtract(touches)
            tap = nil
            if fingers.isEmpty { state = .cancelled }
        }

        override func reset() {
            super.reset()
            fingers = []
        }

        override func canPrevent(_: UIGestureRecognizer) -> Bool { false }

        override func canBePrevented(by _: UIGestureRecognizer) -> Bool { false }

        deinit {
            // Nothing has to be given back.
        }
    }
#endif
