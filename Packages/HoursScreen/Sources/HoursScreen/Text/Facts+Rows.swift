import HoursCore

extension Facts {
    /// Returns whether a day has a row in its opened week.
    ///
    /// As long as the day has not been read, it stays what it has been.
    func hasRow(_ day: Day) -> Bool {
        switch records(of: day...day) {
        case .known(let records): records.contains(where: \.hasRow)
        case .waiting: true
        case .nothing, .withheld: false
        }
    }

    /// Returns the events that stand in the row of a day, the earliest one first.
    ///
    /// They are those of the work, or in their place those of an other calendar whose hours are
    /// open where the days of the week always stand. The place of an event among them is that of a
    /// `DayEvent`.
    func events(of calendar: CalendarID?, on day: Day) -> Slot<[CountedEvent]> {
        guard let calendar else { return records(of: day...day).map { $0.flatMap(\.events) } }
        return evaluation.flatMap { evaluation in
            evaluation.covers(day...day)
                ? .known(evaluation.events(of: calendar, on: day)) : .waiting
        }
    }

    /// Returns whether an event still stands in the row of its day.
    ///
    /// As long as the day has not been read, it does.
    func has(_ event: DayEvent, of calendar: CalendarID?) -> Bool {
        switch events(of: calendar, on: event.day) {
        case .known(let events): events.indices.contains(event.position)
        case .waiting: true
        case .nothing, .withheld: false
        }
    }
}
