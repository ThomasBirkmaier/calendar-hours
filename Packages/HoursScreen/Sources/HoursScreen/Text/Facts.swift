public import HoursCore

/// What is known at a moment.
///
/// Every page asks it and none asks a reading, so no page can show a figure of a reading that no
/// longer counts.
public struct Facts: Sendable {
    /// What is true right now, such as the day of today.
    let moment: Moment
    /// The newest reading, as long as it counts.
    let reading: Slot<Reading>
    /// What the user has set about days on site, or nil for somebody who does not use them.
    ///
    /// It belongs to the newest reading, also when that one no longer counts, so it changes in the
    /// same frame as the figures.
    let daysOnSite: DaysOnSite?
    /// How much each calendar has been used, by which the settings offer the other ones, or waiting
    /// as long as nobody knows.
    let use: Slot<CalendarUse>

    /// Whether the app may read the calendars.
    public var access: CalendarAccess { moment.access }

    /// Whether anything is said about days on site.
    var countsDaysOnSite: Bool { daysOnSite != nil }

    /// Why figures are absent, or nil when no cause is known.
    var cause: Cause? {
        switch reading {
        case .known(let reading): reading.cause
        case .withheld(let cause): cause
        case .nothing, .waiting: nil
        }
    }

    /// The calendars of the device and their events.
    ///
    /// They are known whatever a missing calendar leaves open.
    var snapshot: Slot<Snapshot> { reading.map(\.snapshot) }

    /// The evaluation of the reading, for what is neither a sum nor a day.
    ///
    /// It says nothing about a period that has not been read or that a cause leaves open, but not
    /// which of the two it is.
    var evaluation: Slot<Evaluation> {
        reading.flatMap { Slot($0.evaluation, withheldBy: $0.cause) }
    }

    /// Creates the facts.
    ///
    /// - Parameters:
    ///   - reading: The newest reading, or nil before the first one.
    ///   - settings: What the user has set. Before the first reading it says whether days on site
    ///     are used, so nothing about them comes and goes at the start.
    ///   - moment: What is true right now.
    ///   - use: How much the calendars of this reading have been used, or nil for a widget, which
    ///     has no settings.
    public init(
        _ reading: Reading?,
        by settings: SettingsDocument,
        at moment: Moment,
        use: CalendarUse? = nil,
    ) {
        let known = if let reading { reading.daysOnSite } else { settings.daysOnSite }
        self.init(reading, use, known, at: moment)
    }

    /// Creates the facts with what is known about days on site.
    init(
        _ reading: Reading?,
        _ use: CalendarUse?,
        _ daysOnSite: DaysOnSite?,
        at moment: Moment,
    ) {
        self.moment = moment
        self.daysOnSite = daysOnSite
        let counting: Slot<Reading> =
            if let missingAccess = moment.missingAccess {
                .withheld(missingAccess)
            } else if let reading, moment.confirms(reading) {
                .known(reading)
            } else {
                .waiting
            }
        self.reading = counting
        self.use = counting.flatMap { _ in use.map(Slot.known) ?? .waiting }
    }

    /// Returns the sums over a period.
    ///
    /// One that has not been read yet is on its way.
    func summary(of period: Period) -> Slot<HoursSummary> {
        evaluation.flatMap { $0.summary(of: period).map(Slot.known) ?? .waiting }
    }
}
