import HoursCore

extension Place {
    /// Whether titles with their hours are on show: those of a calendar or of the work.
    private var hasTitles: Bool { if case .work = open { true } else { open?.calendar != nil } }

    /// Shows the events of a title in place of those of another one, or hides them when they are on
    /// show.
    mutating func toggle(_ title: EventTitle) {
        guard hasTitles else { return }
        self.title = self.title?.isSame(as: title) == true ? nil : title
    }
}
