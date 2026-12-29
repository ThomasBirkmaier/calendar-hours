import HoursCore

/// What a finger above the strip holds.
struct Grip: Hashable {
    /// What goes with the finger.
    enum Part: Hashable {
        /// The week that opens and closes.
        case opening
        /// The strip on its way to the next period of a length.
        case time(Period.Unit)
        /// A whole year on the strip, which gives way to the next one.
        case years
    }

    let part: Part
    /// Where the number that follows the finger stood when the finger took hold of it.
    let from: Double
    /// The rest of a movement that the finger took over, in weeks or in years.
    let rest: Double
    /// How far the finger goes until the number has changed by 1, in points.
    let length: Double
    /// How far the finger has gone, in points.
    var way = 0.0

    /// Whether it leads through time, as a hand on the strip does.
    var goesThroughTime: Bool { part != .opening }
    /// The numbers that follow the finger.
    var parts: [Pose.Part] {
        switch part {
        case .opening: [.opening]
        case .time: [.week]
        case .years: Pose.Part.year
        }
    }

    /// The week or the year that the strip has reached with the finger.
    ///
    /// It follows the finger for one of them and only a little further.
    var place: Double {
        let count = way / length
        let more = max(abs(count) - 1, 0)
        let far = min(abs(count), 1) + Design.Touch.give * more / (1 + more)
        return from + (count < 0 ? far : -far) + rest * max(1 - abs(count), 0)
    }
}
