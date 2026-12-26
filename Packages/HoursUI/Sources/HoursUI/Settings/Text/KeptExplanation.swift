import HoursScreen

/// The text above the calendars, which stays as it was when their question opened.
///
/// The page has it only as long as no calendar is ticked. It would come and go with a tick, and
/// the calendars would move below the finger.
struct KeptExplanation: Equatable {
    private var hasCalendars = false
    private var text: String?

    /// Returns the text that stands above the choices of a question, or nil without one.
    func text(of question: QuestionPage) -> String? {
        hasCalendars ? text : question.explanation
    }

    /// Notes the text as soon as there are calendars that can be ticked.
    mutating func keep(_ question: QuestionPage?) {
        guard !hasCalendars, case .calendars(let page) = question,
            page.choices.content?.isEmpty == false
        else { return }
        (hasCalendars, text) = (true, page.explanation)
    }
}
