#if os(macOS)
    import CoreGraphics
    import Foundation

    /// Counts the way of a pressed pointer once it has gone a little.
    struct PointerWay {
        /// How far the pointer goes, in points, before it moves something.
        ///
        /// Otherwise each click of an unsteady hand would.
        private static let slack = 4.0

        /// When the pointer was where it is, in seconds since the start of the device.
        private(set) var time: TimeInterval = 0
        private var start = CGPoint.zero
        /// Where the pointer was last, or nil until it has gone far enough.
        private var last: CGPoint?
        private var way = 0.0

        /// Whether the pointer has gone far enough to move something.
        var hasBegun: Bool { last != nil }

        /// Begins anew where the pointer has come down.
        mutating func press(at place: CGPoint) {
            self = Self()
            start = place
        }

        /// Follows the pointer.
        ///
        /// The way until it moves something does not count, so nothing jumps under it.
        mutating func go(to place: CGPoint, at time: TimeInterval) {
            let isFar = hypot(place.x - start.x, place.y - start.y) >= Self.slack
            guard hasBegun || isFar else { return }
            way += place.x - (last ?? place).x
            last = place
            self.time = time
        }

        /// Returns how far the pointer has gone to the right since the last call, in points.
        mutating func take() -> Double {
            defer { way = 0 }
            return way
        }
    }
#endif
