import HoursCore

extension Facts {
    /// Returns whether a calendar is one of the other calendars of the device, which have no role.
    ///
    /// As long as nothing is known, it stays what it has been.
    func isOther(_ calendar: CalendarID) -> Bool {
        guard let reading = reading.content else { return true }
        return reading.assignment.roles[calendar] == nil
            && reading.snapshot.calendars.contains { $0.id == calendar }
    }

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
}

extension DayRecord {
    /// Whether the day has a row in its opened week: Monday to Friday, and a day at the weekend
    /// when it holds an event.
    var hasRow: Bool { day.weekday.isWorkingDay || !events.isEmpty }
}
