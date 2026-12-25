import HoursScreen

/// The text above the titles, which stays as it was when their question opened.
///
/// The page has it only as long as no title is ticked. It would come and go with a tick, and the
/// titles would move below the finger.
struct KeptExplanation: Equatable {
    private var hasTitles = false
    private var text: String?

    /// Returns the text that stands above the choices of a question, or nil without one.
    func text(of question: QuestionPage) -> String? {
        hasTitles ? text : question.explanation
    }

    /// Notes the text as soon as there are titles that can be ticked.
    mutating func keep(_ question: QuestionPage?) {
        guard !hasTitles, case .titles(let page) = question,
            page.choices.content?.isEmpty == false
        else { return }
        (hasTitles, text) = (true, page.explanation)
    }
}
