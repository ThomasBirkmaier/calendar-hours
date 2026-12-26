import HoursCore

extension Facts {
    /// The calendars of the device that have no role and that the user has not left out, or none
    /// once each one with an hour is left out.
    ///
    /// One with nothing but birthdays cannot be left out, and alone it would keep an empty list
    /// open.
    var otherCalendars: Slot<Set<CalendarID>> {
        reading.map { reading in
            let assignment = reading.assignment
            let hasHours = reading.evaluation?.hasOtherCalendars != false
            guard assignment.leftOut.isEmpty || hasHours else { return [] }
            return Set(reading.snapshot.calendars.map(\.id))
                .subtracting(assignment.roles.keys)
                .subtracting(assignment.leftOut)
        }
    }

    /// The names that more than one other calendar has, so that VoiceOver speaks their account.
    var namesakes: Set<String> {
        let others = otherCalendars.content ?? []
        let calendars = snapshot.content?.calendars ?? []
        return calendars.filter { others.contains($0.id) }.map(\.description).sharedNames
    }

    /// Whether the calendars are known and the settings can ask for none of the other ones.
    var offersNoCalendar: Bool {
        guard let assignment = reading.content?.assignment else { return false }
        return offeredCalendars(in: assignment).content?.isEmpty == true
    }

    /// Returns the calendars that the settings offer to leave out or to show again, in the order in
    /// which the device lists them.
    func offeredCalendars(in assignment: CalendarAssignment) -> Slot<[DeviceCalendar]> {
        use.flatMap { use in
            snapshot.map { use.offered(among: $0.calendars, in: assignment) }
        }
    }
}
