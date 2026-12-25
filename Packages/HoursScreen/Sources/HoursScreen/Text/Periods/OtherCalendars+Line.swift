import HoursCore

extension OtherCalendars {
    /// Some of the calendars side by side.
    public struct Line: Hashable, Sendable {
        /// How many calendars a line has room for in every window, if need be with short names.
        public static let least = Design.OtherCalendars.leastInLine

        /// The calendars that the line names.
        public let figures: [OtherCalendarFigure]
        /// How many calendars it leaves out, such as “+3”, which shows all of them, or nil when it
        /// names each one.
        public let rest: TapText?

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
            let left = all.dropFirst(count)
            let hidden = left.first(where: \.isOpen)
            figures = hidden.map { [$0] + first.dropLast() } ?? Array(first)
            rest = left.isEmpty ? nil : Self.rest(left.count, unit, formats)
        }

        /// Returns the number of calendars that a line leaves out.
        private static func rest(_ count: Int, _ unit: Period.Unit, _ formats: Formats) -> TapText {
            TapText(
                text: Wording.more(formats.dates.number(count)),
                spoken: formats.count(count, Wording.OtherCalendars.spokenMore),
                tap: .step(.tap(.others(unit))),
            )
        }
    }
}
