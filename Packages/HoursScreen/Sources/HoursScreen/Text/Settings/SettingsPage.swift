import HoursCore

/// What the settings say: one text, whose words open the questions behind them.
///
/// It tells of the settings and not of the reading, because a changed setting is on show at once.
public struct SettingsPage: Hashable, Sendable {
    /// What stands above the sentences at the first start, or nil later on.
    public let introduction: String?
    /// The sentences from the top to the bottom.
    public let sentences: [SettingsSentence]
    /// The choices behind the word that is open, or nil.
    ///
    /// They stand below the sentence of this word, whose step is the tap on what is open.
    public let question: QuestionPage?

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - settings: What is set, or what the app proposes.
    ///   - question: The question that is open, or nil.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    init(
        _ settings: ShownSettings,
        _ question: Place.Question?,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let document = settings.document
        introduction = settings.proposal.map { proposal in
            proposal.hasFoundRoles ? Wording.Settings.found : Wording.Settings.nothingFound
        }
        sentences = [
            .work(document, facts, formats),
            .vacation(document, facts, formats),
            .holidays(document, facts, formats),
            .sickness(document, formats),
            .commute(document, formats),
            .target(document, facts.moment.today, formats),
            .goal(document, formats),
        ]
        self.question = question.map { QuestionPage($0, document, facts, formats) }
    }
}
