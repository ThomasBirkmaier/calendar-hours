import HoursScreen

extension HomeFigures {
    /// Whether there is a column of days on site beside the hours.
    ///
    /// Everything that belongs to it asks here. There is none for somebody who does not use days on
    /// site, and none while a calendar is missing.
    var hasDaysOnSite: Bool { week.rateTitle != nil }

    /// Returns what stands in this column beside a month or a year, or nil when there is none.
    func onSite(beside row: PeriodRow) -> OnSiteFigures? {
        hasDaysOnSite ? row.onSite : nil
    }
}
