/// The place in the row of a day for a dot and the name behind it.
///
/// They stand at the start of the times when the day holds no event. Otherwise they stand together
/// behind the last event, or before the first one when only there is room for both. Without room
/// for the name, the dot stands alone beside the date.
struct DayOffPlace {
    private typealias Time = Design.DayTime

    let side: Side
    /// The middle of the dot.
    let dot: Double
    /// The name behind it, or nil when all of its forms are too long.
    let note: DayNote?

    /// Creates the place.
    ///
    /// - Parameters:
    ///   - names: The name in ever shorter forms.
    ///   - events: Where the events of the day lie.
    ///   - times: Where the times of the week begin and end.
    ///   - end: How far a name reaches at most in a row without an event.
    ///   - ruler: Tells the widths of the names.
    init(
        _ names: [String],
        beside events: [ClosedRange<Double>],
        in times: ClosedRange<Double>,
        until end: Double,
        _ ruler: Ruler,
    ) {
        let air = Time.dotAir
        guard let first = events.map(\.lowerBound).min(), let last = events.map(\.upperBound).max()
        else {
            side = .start
            dot = times.lowerBound + Time.dotHead
            note = Self.note(names, behind: dot, before: end, ruler)
            return
        }
        let start = times.lowerBound + Design.DayLine.dot
        if let name = Self.note(names, behind: last + air, before: times.upperBound, ruler) {
            (side, dot, note) = (.behind, last + air, name)
        } else if let text = Self.note(names, behind: start, before: first - air, ruler)?.text {
            let left = first - air - text.width
            (side, dot) = (.before, left - Time.nameHead)
            note = DayNote(text: text, left: left)
        } else {
            side = .alone
            dot = times.lowerBound - (Time.head - Time.date).half * ruler.text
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
        let left = dot + Time.nameHead
        return ruler.first(of: names, Design.Text.note, in: end - left)
            .map { DayNote(text: $0, left: left) }
    }
}
