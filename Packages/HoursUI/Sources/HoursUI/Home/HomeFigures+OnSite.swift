import HoursScreen

extension HomeFigures {
    /// Whether there is a column of days on site beside the hours.
    ///
    /// Everything that a finger or a key does with it asks here. What is seen of it can still be on
    /// its way out.
    var hasDaysOnSite: Bool { OnSiteColumn(of: self) != nil }

    /// Returns what stands in this column beside a month or a year, or nil when there is none.
    func onSite(beside row: PeriodRow) -> OnSiteFigures? {
        hasDaysOnSite ? row.onSite : nil
    }
}
