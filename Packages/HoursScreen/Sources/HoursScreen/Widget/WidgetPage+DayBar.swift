public import HoursCore

extension WidgetPage {
    /// A day beside the large figure of the widget of seven weeks: a bar as high as its hours.
    public struct DayBar: Hashable, Sendable, Identifiable {
        /// The day.
        public let id: Day
        /// The letter of its weekday, such as “M”.
        public let letter: String
        /// Whether it is today.
        public let isToday: Bool
        /// How high the bar is, as a part of the highest one, or 0 for a day without hours.
        public let height: Double
        /// Whether its hours are known to be at home.
        ///
        /// For somebody who does not use days on site all days are alike.
        public let isAtHome: Bool
    }
}

extension WidgetPage.DayBar {
    /// Returns the days of a week from Monday on, those of the weekend only with hours.
    ///
    /// There is none as long as nobody knows them and for a week that is off as a whole.
    static func all(in week: Period, _ facts: Facts) -> [Self] {
        guard !facts.isOff(week), let records = facts.records(of: week.days).content else {
            return []
        }
        let usual = Duration.hours(Design.SevenWeeks.leastHoursOfDay)
        let room = records.map(\.actual).reduce(usual, max)
        return records.filter { $0.day.weekday.isWorkingDay || $0.actual > .zero }
            .map { record in
                let isOnSite = record.attendance == .onSite
                return Self(
                    id: record.day,
                    letter: record.day.weekday.letter,
                    isToday: record.day == facts.moment.today,
                    height: record.actual / room,
                    isAtHome: facts.tellsDaysOnSite && record.actual > .zero && !isOnSite,
                )
            }
    }
}
