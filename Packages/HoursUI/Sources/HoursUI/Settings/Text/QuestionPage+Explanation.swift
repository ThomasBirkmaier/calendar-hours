import HoursScreen

extension QuestionPage {
    /// What a choice does, which stands above the calendars as long as none is ticked, or nil.
    var explanation: String? {
        if case .calendars(let page) = self { page.explanation } else { nil }
    }
}
