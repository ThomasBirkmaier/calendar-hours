public import HoursCore

extension WeekLine {
    /// The hours of a day on the line.
    public struct Block: Hashable, Sendable, Identifiable {
        /// The day.
        public let id: Day
        /// The letter of its weekday, such as “M”.
        public let letter: String
        /// The hours, such as “7.25”.
        public let hours: String
        /// Whether it is today.
        public let isToday: Bool
        /// Where the hours begin.
        public let start: Double
        /// How long they are.
        public let length: Double
        /// Whether it is filled, as a day on site is, and not only outlined, as a day at home is.
        ///
        /// For somebody who does not use days on site all days are alike and filled.
        public let isFilled: Bool
        /// What VoiceOver speaks of it, such as “Tuesday 7.5 hours on site”.
        let spoken: String

        /// Creates the block of a day at a place on the line, which the day takes a part of.
        init(
            _ record: DayRecord,
            at place: (start: Double, length: Double),
            _ facts: Facts,
            _ formats: Formats,
        ) {
            id = record.day
            letter = record.day.weekday.letter
            hours = formats.hours.hoursOfDay(record.actual)
            isToday = record.day == facts.moment.today
            (start, length) = place
            let isOnSite = facts.countsDaysOnSite && record.attendance == .onSite
            isFilled = !facts.countsDaysOnSite || isOnSite
            spoken = Wording.Days.spokenHours(
                formats.spoken(hours: hours),
                on: record.day.weekday.name,
                isOnSite: isOnSite,
            )
        }
    }
}
