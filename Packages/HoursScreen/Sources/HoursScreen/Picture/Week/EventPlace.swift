/// Where an event lies in the row of its day, for a pointer.
struct EventPlace: Hashable, Sendable {
    let event: DayEvent
    /// From its start to its end.
    let span: ClosedRange<Double>

    /// Returns how far a place lies beside the event, or 0 for one in it.
    func distance(to left: Double) -> Double {
        max(span.lowerBound - left, left - span.upperBound, 0)
    }
}

extension WeekDrawing {
    /// Returns the event at a spot, or nil where none is.
    ///
    /// Where the days always stand, it is found in the whole height of its row. Of several that
    /// cover each other it is the shorter one, which would never be found otherwise. In the column
    /// a row stands for its day as a whole, so there is none.
    public func event(at spot: Spot) -> DayEvent? {
        let near = rows.first { $0.box.contains(spot) }?.events
            .map { (event: $0, distance: $0.distance(to: spot.left)) }
            .filter { $0.distance <= Design.Reading.reach }
        return near?
            .min { ($0.distance, $0.event.span.length) < ($1.distance, $1.event.span.length) }?
            .event.event
    }
}
