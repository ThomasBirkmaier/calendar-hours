import HoursCore

extension Facts {
    /// Returns what is known when the time of an entry has come, without another look at the
    /// calendars.
    func at(_ entry: WidgetSchedule.Entry) -> Self {
        let later = Moment(at: entry.date, clock: moment.clock, access: moment.access)
        return Self(reading.content, use.content, daysOnSite, at: later)
    }
}
