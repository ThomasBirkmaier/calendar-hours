import HoursCore

extension OtherCalendars {
    /// Some of the calendars side by side, or in the places of a sheet.
    public struct Line: Hashable, Sendable {
        /// The calendars that the line names.
        public let figures: [OtherCalendarFigure]
        /// How many calendars it leaves out, such as “+3”, or nil when it names each one.
        ///
        /// It shows all of them, or in a wide window the next ones. Its words are made only when
        /// somebody asks, because a line is chosen among those of every length, in each frame.
        public var rest: TapText? {
            guard left > 0 else { return nil }
            let words = formats.count(left, Wording.OtherCalendars.spokenMore)
            return TapText(
                text: Wording.more(formats.dates.number(left)),
                spoken: isPage ? Wording.OtherCalendars.nextPage : words,
                tap: .step(.tap(.others(unit))),
            )
        }

        /// How many calendars it leaves out, on this page and on all others.
        let left: Int
        private let unit: Period.Unit
        private let formats: Formats
        /// Whether the next calendars take the place of these, so that no list opens.
        private let isPage: Bool

        /// Creates a line with a part of the calendars.
        ///
        /// - Parameters:
        ///   - part: The places of these calendars.
        ///   - all: All calendars.
        ///   - open: One that is always among them, if need be at the first place, or nil.
        ///   - unit: The length of the period of their hours.
        ///   - formats: How the device writes numbers.
        ///   - isPage: Whether the next calendars take the place of these.
        init(
            _ part: Range<Int>,
            of all: [OtherCalendarFigure],
            keeping open: OtherCalendarFigure?,
            _ unit: Period.Unit,
            _ formats: Formats,
            isPage: Bool,
        ) {
            let shown = all[part]
            let hidden = open.flatMap { shown.contains($0) ? nil : $0 }
            figures = hidden.map { [$0] + shown.dropLast() } ?? Array(shown)
            left = all.count - part.count
            self.unit = unit
            self.formats = formats
            self.isPage = isPage
        }
    }

    /// Returns lines of every length from the first of some calendars on, the longest first.
    static func lines(
        of figures: [OtherCalendarFigure],
        _ unit: Period.Unit,
        _ formats: Formats,
        isPage: Bool,
    ) -> [Line] {
        let opened = figures.first(where: \.isOpen)
        return figures.indices.reversed()
            .map { last in
                Line(
                    0..<(last + 1),
                    of: figures,
                    keeping: opened,
                    unit,
                    formats,
                    isPage: isPage,
                )
            }
    }
}
