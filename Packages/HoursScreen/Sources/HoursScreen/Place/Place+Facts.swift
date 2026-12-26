import HoursCore

extension Place {
    /// Closes what the newest reading leaves nothing of, also below the settings.
    ///
    /// Settings and calendars also change on other devices. Without a commute calendar there are no
    /// rates, a calendar can get a role or leave the device while its titles are open here, one of
    /// the work calendars can go missing, and the row of a day at the weekend goes with its last
    /// event. What lies behind it is on show then. The question for the other calendars closes with
    /// the last one that it can ask for. As long as nothing is known of the calendars or of the
    /// day, nothing of them closes.
    mutating func follow(_ facts: Facts) {
        if facts.countsDaysOnSite != countsDaysOnSite {
            count(daysOnSite: facts.countsDaysOnSite)
        }
        if let others = facts.otherCalendars.content { opened = opened?.among(others) }
        if facts.listsNoCalendar { opened = opened?.withoutList }
        if facts.offersNoCalendar { close(.others) }
        if facts.reading.content?.cause?.of(.actualHours) != nil { opened = opened?.withoutWork }
        if let day = shownDay, !facts.hasRow(day) { hideDay() }
        if let read = event, !facts.has(read, of: calendar) { event = nil }
    }
}
