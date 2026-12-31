import HoursCore

extension WidgetPage {
    /// A week of the large widget, which is the one on the glass or one of the list below it, or a
    /// column of the widget of seven weeks.
    public struct Week: Hashable, Sendable, Identifiable {
        /// The number of the week, by which a tap chooses it.
        public let id: Int
        /// Where it stands.
        public let place: Place
        /// What stands before its days, such as “5 Oct”, or below its column, such as “W41”.
        ///
        /// That is the date of its Monday or its number, and for the present week “Now”.
        public let label: String
        /// Whether it is the present week.
        public let isNow: Bool
        /// The actual hours and the target hours.
        public let hours: HoursFigure
        /// The days with their hours, or nil for a week that is off as a whole and as long as
        /// nobody knows them.
        public let line: WeekLine?
        /// Why a week is off as a whole, in ever fewer words, or nothing for any other week.
        public let reasons: [String]

        /// Whether it is the week that is read.
        public var isRead: Bool {
            switch place {
            case .glass: true
            case .row: false
            case .column(_, let isRead): isRead
            }
        }

        /// The sentence that VoiceOver speaks, for a week that is off as a whole with the reasons.
        public var spoken: String { hours.spoken }
    }
}

extension WidgetPage.Week {
    /// Where a week stands.
    public enum Place: Hashable, Sendable {
        /// On the glass, enlarged.
        case glass
        /// In a row of the list, counted from 0 at the top.
        case row(Int)
        /// In a column, counted from 0 at the left, below the glass if it is the one that is read.
        case column(Int, isRead: Bool)
    }

    /// Creates a week.
    private init(
        _ week: Period,
        at place: Place,
        room: Duration,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let isPresent = week.days.contains(facts.moment.today)
        let daysOff =
            facts.isOff(week) ? WeekPage.DaysOffLine.all(in: week, facts, formats) : []
        let texts = daysOff.map(\.text)
        id = Weeks.number(of: week.days.lowerBound)
        self.place = place
        let name = facts.name(of: week, formats)
        label = isPresent ? Wording.Widgets.now : Self.label(of: week, at: place, formats.dates)
        isNow = isPresent
        hours = HoursFigure(
            of: name,
            .nothing,
            facts,
            formats,
            saying: texts.first,
        )
        line = WeekLine(of: week, room: room, facts, formats)
        reasons = texts
    }

    /// Returns what stands beside an earlier week at a place.
    private static func label(of week: Period, at place: Place, _ format: DateFormat) -> String {
        switch place {
        case .glass, .row: format.date(week.days.lowerBound)
        case .column: Wording.Widgets.week(format.number(PeriodName.number(of: week)))
        }
    }

    /// Returns the weeks of a widget in their order.
    static func all(
        in form: WidgetPage.Form,
        reading read: Period,
        _ facts: Facts,
        _ formats: Formats,
    ) -> [Self] {
        form == .sevenWeeks
            ? columns(reading: read, facts, formats) : list(reading: read, facts, formats)
    }

    /// Returns the week that is read and the list below it, from the top to the bottom.
    ///
    /// The list goes back in time. As long as another week is read, its last row holds the present
    /// one, so that there is always a way back to it.
    private static func list(reading read: Period, _ facts: Facts, _ formats: Formats) -> [Self] {
        let present = Period(.week, containing: facts.moment.today)
        let isPresent = read == present
        let count = Design.LargeWidget.rows
        let earlier = (1...count).dropLast(isPresent ? 0 : 1).map { read.advanced(by: -$0) }
        let list = earlier + (isPresent ? [] : [present])
        let room = WeekLine.room(for: [read] + list, facts)
        return [Self(read, at: .glass, room: room, facts, formats)]
            + list.enumerated()
            .map { Self($1, at: .row($0), room: room, facts, formats) }
    }

    /// Returns the present week and those before it, from the left to the right.
    ///
    /// They keep their places, whichever is read.
    private static func columns(
        reading read: Period,
        _ facts: Facts,
        _ formats: Formats,
    ) -> [Self] {
        let present = Period(.week, containing: facts.moment.today)
        let weeks = (-Design.SevenWeeks.earlierWeeks...0).map(present.advanced)
        let room = WeekLine.room(for: weeks, facts)
        return weeks.enumerated()
            .map { index, week in
                let place = Place.column(index, isRead: week == read)
                return Self(week, at: place, room: room, facts, formats)
            }
    }
}
