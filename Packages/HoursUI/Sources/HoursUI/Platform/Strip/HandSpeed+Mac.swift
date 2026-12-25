#if os(macOS)
    import Foundation

    /// How fast a hand moves the strip, measured over its last moments.
    struct HandSpeed {
        /// Where the strip was at a time.
        private struct Place {
            let offset: Double
            let week: Double
            let time: TimeInterval
        }

        /// The last moments that count, in seconds.
        private static let span = 0.09
        /// After a rest of so many seconds a hand gives the strip no push.
        private static let rest = 0.07
        /// The most weeks that a push leads over in a second.
        private static let mostWeeks = 90.0

        private var places: [Place] = []

        /// Notes where the strip is under the hand.
        ///
        /// - Parameters:
        ///   - offset: The offset in points.
        ///   - week: The week under the cursor.
        ///   - time: When this is so, in seconds since the start of the device.
        mutating func note(_ offset: Double, week: Double, at time: TimeInterval) {
            places.removeAll { $0.time < time - Self.span }
            places.append(Place(offset: offset, week: week, time: time))
        }

        /// Returns how many points in a second the offset changes when the hand leaves.
        func push(at time: TimeInterval) -> Double {
            let last = places.filter { $0.time >= time - Self.span }
            guard let start = last.first, let end = last.last, end.time > start.time,
                time - end.time <= Self.rest
            else { return 0 }
            let seconds = end.time - start.time
            let weeks = abs(end.week - start.week) / seconds
            let part = weeks > Self.mostWeeks ? Self.mostWeeks / weeks : 1
            return (end.offset - start.offset) / seconds * part
        }
    }
#endif
