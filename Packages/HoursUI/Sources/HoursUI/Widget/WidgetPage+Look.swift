import HoursScreen

extension WidgetPage {
    /// Why figures are absent, or how old they are, or nil when all is well.
    var words: String? { note?.text ?? age?.text }
}

extension WidgetPage.Row {
    /// Whether there are no hours, so that their figure is soft.
    var isFaint: Bool {
        guard hours.actual.content != nil else { return true }
        return (week?.filled ?? line?.filled) == 0
    }
}
