import HoursCore

extension WidgetPage {
    /// A week of the large widget: the one on the glass or one of the list below it.
    public struct Week: Hashable, Sendable, Identifiable {
        /// The number of the week, by which a tap chooses it.
        public let id: Int
        /// Where it stands.
        public let place: Place
        /// What stands before its days: the date of its Monday, such as “5 Oct”, or “Now”.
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
        label = isPresent ? Wording.Widgets.now : formats.dates.date(week.days.lowerBound)
        isNow = isPresent
        hours = HoursFigure(
            of: facts.name(of: week, formats),
            .nothing,
            facts,
            formats,
            saying: texts.first,
        )
        line = WeekLine(of: week, room: room, facts, formats)
        reasons = texts
    }

    /// Returns the week that is read and the list below it, from the top to the bottom.
    ///
    /// The list goes back in time. As long as another week is read, its last row holds the present
    /// one, so that there is always a way back to it.
    static func all(reading read: Period, _ facts: Facts, _ formats: Formats) -> [Self] {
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
}
