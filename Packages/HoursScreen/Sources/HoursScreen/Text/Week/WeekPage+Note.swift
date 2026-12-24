import HoursCore

extension WeekPage {
    /// What stands below the line of the week.
    ///
    /// It is one value, so two of them never compete for the same place.
    public enum Note: Hashable, Sendable {
        /// Why figures are withheld.
        case cause(CauseText)
        /// What needs an answer or has gone wrong, although the figures are there.
        case notice(Notice)
        /// Why days are off, which says enough about an empty week.
        ///
        /// The reasons stand in ever shorter lines, each with at least one of them. The first line
        /// that fits is shown.
        case daysOff([DaysOffLine])
        /// That the calendars hold nothing for the week.
        case empty(String)

        /// Creates the note of a week, or nil when there is nothing to say.
        ///
        /// The settings have a place of their own for a notice and ask for what is missing
        /// themselves. The days of an opened week each say why they are off or that they hold
        /// nothing. A notice belongs to no week, so it stands only in that of today and leaves all
        /// others to their days off.
        init?(
            _ week: Period,
            _ notice: Notice?,
            _ state: OpenState,
            _ facts: Facts,
            _ formats: Formats,
        ) {
            guard !state.isInSettings else { return nil }
            if let cause = facts.cause {
                self = .cause(CauseText(cause))
                return
            }
            guard !state.showsDays else { return nil }
            if let notice, week.days.contains(facts.moment.today) {
                self = .notice(notice)
                return
            }
            guard let records = facts.records(of: week.days).content else { return nil }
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
