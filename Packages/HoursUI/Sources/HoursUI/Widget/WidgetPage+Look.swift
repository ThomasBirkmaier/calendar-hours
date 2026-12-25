import HoursScreen

extension WidgetPage {
    /// What stands below a large figure when all is not well: why others are absent, or how old it
    /// is.
    ///
    /// There is no room for the role of a missing calendar.
    var words: [String] { [note?.short ?? age?.text].compactMap(\.self) }
}

extension WidgetPage.Row {
    /// Whether there are no hours, so that their figure is soft.
    var isFaint: Bool {
        guard hours.actual.content != nil else { return true }
        return (week?.filled ?? line?.filled) == 0
    }
}
