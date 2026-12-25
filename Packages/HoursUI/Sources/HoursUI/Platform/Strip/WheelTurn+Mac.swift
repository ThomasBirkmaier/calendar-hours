#if os(macOS)
    import AppKit

    /// What one event of a trackpad, a mouse with a surface to touch or a wheel says.
    struct WheelTurn {
        /// How far the content goes, to the right and down for positive numbers.
        let way: CGVector
        /// Whether the way is one in points, and not one in notches of a wheel.
        let isPrecise: Bool
        /// Whether two fingers have just come down.
        let isFirst: Bool
        /// Whether the fingers have left and only their momentum moves on.
        let isMomentum: Bool
        /// When it happened, in seconds since the start of the device.
        let time: TimeInterval
    }

    extension WheelTurn {
        /// Creates what an event of the system says.
        init(_ event: NSEvent) {
            self.init(
                way: CGVector(dx: event.scrollingDeltaX, dy: event.scrollingDeltaY),
                isPrecise: event.hasPreciseScrollingDeltas,
                isFirst: !event.phase.isDisjoint(with: [.mayBegin, .began]),
                isMomentum: !event.momentumPhase.isEmpty,
                time: event.timestamp,
            )
        }
    }
#endif
