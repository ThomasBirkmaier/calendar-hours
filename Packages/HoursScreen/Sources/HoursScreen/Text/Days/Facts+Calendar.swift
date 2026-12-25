import HoursCore

extension Facts {
    /// Returns the name of a calendar as the device has it, or nothing when the device does not
    /// hold it any more.
    func name(of calendar: CalendarID) -> Slot<String> {
        snapshot.flatMap { snapshot in
            let device = snapshot.calendars.first { $0.id == calendar }
            return Slot(device?.description.name, withheldBy: nil)
        }
    }

    /// Returns the days that have a row in an opened or standing week: each weekday, and a day at
    /// the weekend when it holds an event.
    ///
    /// - Parameters:
    ///   - week: The week.
    ///   - calendar: The calendar whose events stand there, or nil for the work.
    /// - Returns: The days, as far as anything is known of the events.
    func rows(in week: Period, of calendar: CalendarID?) -> Slot<[Day]> {
        guard let calendar else {
            return records(of: week.days).map { $0.filter(\.hasRow).map(\.day) }
        }
        return evaluation.flatMap { evaluation in
            guard evaluation.covers(week.days) else { return .waiting }
            let days = week.days.filter { day in
                day.weekday.isWorkingDay || !evaluation.events(of: calendar, on: day).isEmpty
            }
            return .known(days)
        }
    }
}
