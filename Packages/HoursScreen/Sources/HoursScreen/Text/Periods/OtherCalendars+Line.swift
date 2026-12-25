import HoursCore

extension OtherCalendars {
    /// Some of the calendars side by side.
    public struct Line: Hashable, Sendable {
        /// The calendars that the line names.
        public let figures: [OtherCalendarFigure]
        /// How many calendars it leaves out, such as “+3”, which shows all of them, or nil when it
        /// names each one.
        ///
        /// Its words are made only when somebody asks, because a line is chosen among those of
        /// every length, in each frame.
        public var rest: TapText? {
            guard left > 0 else { return nil }
            return TapText(
                text: Wording.more(formats.dates.number(left)),
                spoken: formats.count(left, Wording.OtherCalendars.spokenMore),
                tap: .step(.tap(.others(unit))),
            )
        }

        /// How many calendars it leaves out.
        private let left: Int
        private let unit: Period.Unit
        private let formats: Formats

        /// Creates a line with a number of the calendars.
        ///
        /// These are the first ones. The one whose events are open is always among them, if need be
        /// at the first place.
        init(
            of count: Int,
            among all: [OtherCalendarFigure],
            _ unit: Period.Unit,
            _ formats: Formats,
        ) {
            let first = all.prefix(count)
            let others = all.dropFirst(count)
            let hidden = others.first(where: \.isOpen)
            figures = hidden.map { [$0] + first.dropLast() } ?? Array(first)
            left = others.count
            self.unit = unit
            self.formats = formats
        }
    }
}
