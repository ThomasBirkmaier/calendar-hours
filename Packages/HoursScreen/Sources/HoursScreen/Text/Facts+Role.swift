import HoursCore

extension Facts {
    /// The calendars of the device that have no role and that the user has not left out.
    var otherCalendars: Slot<Set<CalendarID>> {
        reading.map { reading in
            Set(reading.snapshot.calendars.map(\.id))
                .subtracting(reading.assignment.roles.keys)
                .subtracting(reading.assignment.leftOut)
        }
    }

    /// Whether the calendars are known and the list of the other ones has nothing to name.
    ///
    /// Once one is left out, those with nothing but full days do not count, such as birthdays:
    /// they cannot be left out, and alone they would keep an empty list open. One of which nothing
    /// has been read does count, because its hours can lie in another year.
    var listsNoCalendar: Bool {
        guard let reading = reading.content, let others = otherCalendars.content else {
            return false
        }
        guard !reading.assignment.leftOut.isEmpty else { return others.isEmpty }
        return reading.evaluation?.hasOtherCalendars == false
            && others.isSubset(of: reading.snapshot.allDayEvents.map(\.calendar))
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
