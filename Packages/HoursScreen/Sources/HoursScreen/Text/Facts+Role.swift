import HoursCore

extension Facts {
    /// The calendars of the device that have no role.
    var otherCalendars: Slot<Set<CalendarID>> {
        reading.map { reading in
            Set(reading.snapshot.calendars.map(\.id)).subtracting(reading.assignment.roles.keys)
        }
    }
}
