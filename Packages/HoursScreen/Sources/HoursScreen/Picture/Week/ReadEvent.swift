/// The event that is read, with its begin, its end and its name on the line of the times of day.
///
/// What is written there, on which side the name stands and what of the scale makes room for it is
/// decided at rest.
struct ReadEvent {
    /// Where the name stands: behind both times, before them or, for an event that takes nearly
    /// all of the scale, between them.
    enum Side {
        case behind
        case before
        case between
    }

    /// A text and where it begins.
    struct Text {
        let text: MeasuredText
        let style: TextStyle
        let left: Double

        /// From its first to its last letter.
        var span: ClosedRange<Double> { left...(left + text.width) }
    }

    /// The number of its day from Monday on.
    let day: Int
    let times: ClosedRange<Double>
    let isCommute: Bool
    /// Its begin and its end as they are written.
    let ends: [MeasuredText]
    /// Its name, or nil when its block says all of it, and where it stands.
    var name: MeasuredText?
    var side = Side.behind
    /// The hours of the scale that make room for these texts, and whether the name of the calendar
    /// does so.
    var covered: Set<Double> = []
    var coversCalendar = false
    /// How much is seen of all this, from 0 to 1.
    var seen: Double

    /// Returns the texts where they stand on a scale: each time over its line, and the name beside
    /// them.
    ///
    /// The two times of a short event move apart as far as they need, and the last one stays before
    /// the end of the row.
    func texts(on scale: TimeScale, until end: Double) -> [Text] {
        typealias Reading = Design.Reading
        let block = scale.places(of: times)
        let widths = ends.map(\.width)
        let between = (widths[0] + widths[1]).half + Reading.gap
        let apart = max(between - block.length, 0).half
        let last = min(block.upperBound + apart, end - widths[1].half)
        let first = min(block.lowerBound - apart, last - between)
        let both = [
            Text(text: ends[0], style: Reading.time, left: first - widths[0].half),
            Text(text: ends[1], style: Reading.time, left: last - widths[1].half),
        ]
        let named = name.map { text in
            let left =
                switch side {
                case .behind: both[1].span.upperBound + Reading.gap
                case .before: both[0].left - Reading.gap - text.width
                case .between:
                    both[0].span.upperBound.mixed(with: both[1].left, 1.0.half) - text.width.half
                }
            return Text(text: text, style: Reading.name, left: left)
        }
        return both + [named].compactMap(\.self)
    }
}
