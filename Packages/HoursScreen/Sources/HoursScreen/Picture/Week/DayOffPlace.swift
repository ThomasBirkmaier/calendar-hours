/// The place in the row of a day for a dot and the name behind it.
///
/// They stand at the start of the times when the day holds no event. Otherwise they stand together
/// behind the last event, or before the first one when only there is room for both.
struct DayOffPlace {
    /// The middle of the dot, or nil when there is no room for it.
    private let dot: Double?
    /// The name behind it, or nil when all of its forms are too long.
    let note: DayNote?

    /// Creates the place.
    ///
    /// - Parameters:
    ///   - names: The name in ever shorter forms.
    ///   - events: Where the events of the day lie.
    ///   - times: Where the times of the week begin and end.
    ///   - ruler: Tells the widths of the names.
    init(
        _ names: [String],
        beside events: [ClosedRange<Double>],
        in times: ClosedRange<Double>,
        _ ruler: Ruler,
    ) {
        typealias Time = Design.DayTime
        let (radius, air) = (Design.DayLine.dot, Time.dotAir)
        guard let first = events.map(\.lowerBound).min(), let last = events.map(\.upperBound).max()
        else {
            let start = times.lowerBound + Time.dotHead
            dot = start
            note = Self.note(names, behind: start, before: times.upperBound, ruler)
            return
        }
        let behind = last + air
        let start = times.lowerBound + radius
        if let name = Self.note(names, behind: behind, before: times.upperBound, ruler) {
            (dot, note) = (behind, name)
        } else if let text = Self.note(names, behind: start, before: first - air, ruler)?.text {
            let left = first - air - text.width
            (dot, note) = (left - Time.nameHead, DayNote(text: text, left: left))
        } else {
            dot = behind + radius <= times.upperBound ? behind : nil
            note = nil
        }
    }

    /// Returns the longest form of the name that has room between a dot and an end.
    private static func note(
        _ names: [String],
        behind dot: Double,
        before end: Double,
        _ ruler: Ruler,
    ) -> DayNote? {
        let left = dot + Design.DayTime.nameHead
        return ruler.first(of: names, Design.Text.note, in: end - left)
            .map { DayNote(text: $0, left: left) }
    }

    /// Returns the dot that has a place in the line of the week.
    func dot(line: Double) -> DayOffDot {
        // Without room in the row it goes away beside its place in the line.
        DayOffDot(line: line, row: dot ?? line, inRow: dot == nil ? 0 : 1)
    }
}
