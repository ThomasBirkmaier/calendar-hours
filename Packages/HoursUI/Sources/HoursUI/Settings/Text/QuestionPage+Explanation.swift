import HoursScreen

extension QuestionPage {
    /// What a choice does, which stands above the titles as long as none is ticked, or nil.
    var explanation: String? {
        if case .titles(let page) = self { page.explanation } else { nil }
    }
}
