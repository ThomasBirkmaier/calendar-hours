import HoursCore

/// What the settings say: one text, whose words open the questions behind them.
///
/// It tells of the settings and not of the reading, because a changed setting is on show at once.
public struct SettingsPage: Hashable, Sendable {
    /// What stands above the sentences at the first start, or nil later on.
    ///
    /// A second column has nothing to say there, but keeps the room free, so that its sentences
    /// stand beside those of the first one.
    public let introduction: String?
    /// The sentences from the top to the bottom.
    public let sentences: [SettingsSentence]
    /// The choices behind the word that is open, or nil.
    ///
    /// They stand below the sentence of this word.
    public let question: QuestionPage?
    /// What a tap beside these choices does, which closes the question, or nil.
    ///
    /// A column without the open word has it as well.
    public let closing: Tap?
    /// What stands below everything else: the way to the privacy policy and to the deletion of all
    /// settings.
    ///
    /// Both are always there. A device that has just got the app does not know yet what iCloud
    /// holds, so it cannot say that there is nothing to delete.
    public let links: [TapText]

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
        closing =
            sentences.contains(where: \.isOpen) ? question.map { .step(.tap(.settings($0))) } : nil
        links = [.privacyPolicy, .deletion]
    }

    /// Creates a column of a page with some of its sentences.
    private init(_ page: Self, _ part: ArraySlice<SettingsSentence>, isFirst: Bool) {
        introduction = page.introduction.map { isFirst ? $0 : "" }
        sentences = Array(part)
        question = part.contains(where: \.isOpen) ? page.question : nil
        closing = page.closing
        links = isFirst ? [] : page.links
    }

    /// Returns the page in one column, or in two that stand side by side.
    ///
    /// The second one ends with the links.
    public func columns(_ count: Int) -> [Self] {
        let half = Design.Curtain.sentencesOfPage
        guard count > 1 else { return [self] }
        return [
            Self(self, sentences.prefix(half), isFirst: true),
            Self(self, sentences.dropFirst(half), isFirst: false),
        ]
    }
}

extension SettingsSentence {
    /// Whether one of its questions is open.
    var isOpen: Bool {
        parts.contains { if case .word(let word) = $0 { word.isOpen } else { false } }
    }
}
