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
    ///   - moment: What is true right now.
    public init(_ reading: Reading?, at moment: Moment) {
        self.moment = moment
        self.reading =
            if let missingAccess = moment.missingAccess {
                .withheld(missingAccess)
            } else if let reading, moment.confirms(reading) {
                .known(reading)
            } else {
                .waiting
            }
    }

    /// Returns the sums over a period.
    ///
    /// One that has not been read yet is on its way.
    func summary(of period: Period) -> Slot<HoursSummary> {
        evaluation.flatMap { $0.summary(of: period).map(Slot.known) ?? .waiting }
    }

    /// Returns what the calendars say about each of some days.
    ///
    /// Without all work calendars they say nothing about any day.
    func records(of days: ClosedRange<Day>) -> Slot<[DayRecord]> {
        evaluation.flatMap { evaluation in
            if let missingWork = cause?.ofActualHours { return .withheld(missingWork) }
            let records = days.compactMap(evaluation.record)
            return records.count == days.count ? .known(records) : .waiting
        }
    }
}
