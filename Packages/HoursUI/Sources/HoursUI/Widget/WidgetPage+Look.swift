import HoursScreen

extension WidgetPage {
    /// Why figures are absent, or how old they are, in ever shorter forms.
    ///
    /// There are none when all is well.
    var words: [String] {
        if let note { [note.text, note.short] } else { [age?.text].compactMap(\.self) }
    }
}

extension WidgetPage.Row {
    /// Whether there are no hours, so that their figure is soft.
    var isFaint: Bool {
        guard hours.actual.content != nil else { return true }
        return (week?.filled ?? line?.filled) == 0
    }
}
