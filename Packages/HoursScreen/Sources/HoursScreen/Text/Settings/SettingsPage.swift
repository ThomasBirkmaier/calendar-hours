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
    /// They stand below the sentence of this word.
    public let question: QuestionPage?

    /// What stands below everything else: the way to the privacy policy and to the deletion of all
    /// settings.
    ///
    /// Both are always there. A device that has just got the app does not know yet what iCloud
    /// holds, so it cannot say that there is nothing to delete.
    public var links: [TapText] { [.privacyPolicy, .deletion] }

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
        let context = SettingsContext(
            settings: document,
            question: question,
            facts: facts,
            formats: formats,
        )
        sentences =
            [
                .work(context), .vacation(context), .holidays(context), .sickness(context),
                .commutes(context), .target(context),
            ]
            + [
                document.daysOnSite.map { .goal($0, context) },
                settings.isProposal ? nil : .others(context),
            ]
            .compactMap(\.self)
        self.question = question.flatMap { QuestionPage($0, settings, facts, formats) }
    }
}
