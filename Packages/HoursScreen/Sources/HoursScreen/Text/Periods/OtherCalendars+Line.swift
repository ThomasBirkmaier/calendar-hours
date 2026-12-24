import HoursCore

extension OtherCalendars {
    /// Some of the calendars side by side.
    public struct Line: Hashable, Sendable {
        /// The calendars that the line names.
        public let figures: [OtherCalendarFigure]
        /// How many calendars it leaves out, such as “+3”, which shows all of them, or nil when it
        /// names each one.
        public let rest: StepText?

        /// Creates a line with a number of the calendars.
        ///
        /// These are the first ones. The one whose events are open is always among them, if need be
        /// at the first place.
        init(
            of count: Int,
            among all: [OtherCalendarFigure],
            open: Place.Open?,
            _ unit: Period.Unit,
            _ formats: Formats,
        ) {
            let first = all.prefix(count)
            let left = all.dropFirst(count)
            let hidden = left.first { open.map(Step.tap) == $0.step }
            figures = hidden.map { [$0] + first.dropLast() } ?? Array(first)
            rest = left.isEmpty ? nil : Self.rest(left.count, unit, formats)
        }

        /// Returns the number of calendars that a line leaves out.
        private static func rest(_ count: Int, _ unit: Period.Unit, _ formats: Formats) -> StepText
        {
            let number = formats.dates.number(count)
            return StepText(
                text: Wording.OtherCalendars.more(number),
                spoken: count == 1
                    ? Wording.OtherCalendars.spokenOneMore(number)
                    : Wording.OtherCalendars.spokenMore(number),
                step: .tap(.others(unit)),
            )
        }
    }
}
