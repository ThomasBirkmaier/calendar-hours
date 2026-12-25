import HoursCore

extension Place {
    /// Closes what the newest reading leaves nothing of.
    ///
    /// Settings and calendars also change on other devices. Without a commute title there are no
    /// rates, a calendar can get a role or leave the device while its events are open here, and the
    /// row of a day at the weekend goes with its last event. What lies behind it is on show then.
    mutating func follow(_ facts: Facts) {
        if facts.countsDaysOnSite != countsDaysOnSite { count(daysOnSite: facts.countsDaysOnSite) }
        if case .other(let calendar, _) = open, !facts.isOther(calendar) { closeCalendar() }
        if let day = shownDay, !facts.hasRow(day) { shownDay = nil }
    }
}
