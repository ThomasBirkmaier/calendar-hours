import HoursScreen

extension HomeFigures {
    /// Whether there is a column of days on site beside the hours.
    ///
    /// Everything that belongs to it asks here, and without it the hours have the space for
    /// themselves.
    var hasDaysOnSite: Bool { week.rateTitle != nil }
}
