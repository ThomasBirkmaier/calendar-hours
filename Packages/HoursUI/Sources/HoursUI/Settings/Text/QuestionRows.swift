import HoursScreen

/// The rows of a question, which are what its choices stand in.
struct QuestionRows: Hashable {
    private typealias Design = SettingsDesign.Question

    /// How many rows there are.
    let count: Int
    /// How high each one is, in points.
    let height: Double
    /// Whether a text stands above the first one.
    let hasText: Bool

    /// Returns how far the first row stands below the upper edge of the question.
    ///
    /// - Parameter question: The height of the question.
    /// - Returns: The way in points.
    func start(in question: Double) -> Double {
        let rest = question - Design.head - Design.foot - Double(count) * height
        return Design.head + (hasText ? max(rest, 0) : 0)
    }
}

extension QuestionRows {
    /// Counts the rows of a question.
    ///
    /// - Parameters:
    ///   - question: The question.
    ///   - scale: How much larger than by default the device shows text.
    init(_ question: QuestionPage, scale: Double) {
        let (choice, row) = (Design.box(Design.choice, scale), Design.box(Design.row, scale))
        switch question {
        case .calendars(let page):
            self.init(count: page.choices.content?.count ?? 0, height: choice, hasText: false)
        case .titles(let page):
            let count = page.choices.content?.count ?? 0
            let hasText = page.explanation != nil || page.note != nil
            if page.all == nil {
                self.init(count: count, height: choice, hasText: hasText)
            } else {
                // The word for all of them stands behind the last one.
                let pairs = count / ChoiceDesign.pair + 1
                self.init(count: pairs, height: row, hasText: hasText)
            }
        case .targets(let page):
            self.init(count: page.rows.count + 1, height: row, hasText: false)
        case .goal: self.init(count: 1, height: row, hasText: false)
        }
    }
}
