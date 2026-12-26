import HoursScreen

/// The rows of a question, which are what its choices stand in.
struct QuestionRows: Hashable {
    private typealias Design = SettingsDesign.Question

    /// How many rows there are.
    let count: Int
    /// How high each one is, in points.
    let height: Double
    /// How many texts stand above the first one.
    let texts: Int

    /// Returns how far the first row stands below the upper edge of the question.
    ///
    /// - Parameter question: The height of the question.
    /// - Returns: The way in points.
    func start(in question: Double) -> Double {
        let rest = question - Design.head - Design.foot - Double(count) * height
        return Design.head + (texts > 0 ? max(rest, 0) : 0)
    }
}

extension QuestionRows {
    /// Counts the rows of a question.
    ///
    /// - Parameters:
    ///   - question: The question.
    ///   - explanation: What stands above its calendars, or nil.
    ///   - scale: How much larger than by default the device shows text.
    ///   - sizes: How high the rows are by default.
    init(_ question: QuestionPage, explanation: String?, scale: Double, _ sizes: SettingsSizes) {
        let choice = sizes.box(sizes.choice, scale)
        switch question {
        case .calendars(let page):
            let texts = explanation == nil ? 0 : 1
            self.init(count: page.choices.content?.count ?? 0, height: choice, texts: texts)
        case .titles(let page):
            let count = page.choices.content?.count ?? 0
            let texts = page.note == nil ? 0 : 1
            if page.all == nil {
                self.init(count: count, height: choice, texts: texts)
            } else {
                // The word for all of them stands behind the last one.
                let pairs = count / ChoiceDesign.pair + 1
                self.init(count: pairs, height: sizes.box(sizes.holiday, scale), texts: texts)
            }
        case .targets(let page):
            let row = sizes.box(sizes.target, scale)
            self.init(count: page.rows.count + 1, height: row, texts: 0)
        case .goal: self.init(count: 1, height: sizes.box(sizes.target, scale), texts: 0)
        }
    }
}
