import HoursCore

extension Place {
    /// Whether titles with their hours are on show: those of a calendar or of the work.
    private var hasTitles: Bool { if case .work = open { true } else { open?.calendar != nil } }

    /// Returns the title whose events are on show while the figures tell of a day, or nil when this
    /// lies in another period.
    func title(at day: Day) -> EventTitle? {
        title.flatMap { $0.period.days.contains(day) ? $0.title : nil }
    }

    /// Shows the events of a title of a period in place of those of another one, or hides them when
    /// they are on show.
    mutating func toggle(_ title: EventTitle, in period: Period) {
        guard hasTitles else { return }
        let closes = self.title?.title.isSame(as: title) == true
        self.title = closes ? nil : OpenTitle(title: title, period: period)
    }
}
