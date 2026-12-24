import HoursCore

extension WeekPage {
    /// What stands below the line of the week.
    ///
    /// It is one value, so two of them never compete for the same place.
    public enum Note: Hashable, Sendable {
        /// Why figures are withheld.
        case cause(CauseText)
        /// Why days are off, which says enough about an empty week.
        ///
        /// The reasons stand in ever shorter lines, each with at least one of them. The first line
        /// that fits is shown.
        case daysOff([DaysOffLine])
        /// That the calendars hold nothing for the week.
        case empty(String)

        /// Creates the note of a week, or nil when there is nothing to say.
        ///
        /// The settings have no room for it and ask for what is missing themselves. The days of an
        /// opened week each say why they are off or that they hold nothing.
        init?(_ week: Period, _ state: OpenState, _ facts: Facts, _ formats: Formats) {
            guard !state.isInSettings else { return nil }
            if let cause = facts.cause {
                self = .cause(CauseText(cause))
                return
            }
            guard !state.showsDays, let records = facts.records(of: week.days).content else {
                return nil
            }
            let daysOff = DaysOff.all(in: records)
            if !daysOff.isEmpty {
                self = .daysOff(DaysOffLine.all(daysOff, formats))
            } else if records.allSatisfy(\.events.isEmpty) {
                let isAhead = week.days.lowerBound > facts.moment.today
                self = .empty(
                    isAhead ? Wording.Week.nothingPlanned : Wording.Week.nothingRecorded
                )
            } else {
                return nil
            }
        }
    }
}
