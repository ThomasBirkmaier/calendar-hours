import HoursCore

/// The choices behind a word of the settings.
public enum QuestionPage: Hashable, Sendable {
    /// The calendars for a role.
    case calendars(CalendarsPage)
    /// The titles for a list.
    case titles(TitlesPage)
    /// The weekly targets.
    case targets(TargetsPage)
    /// The on-site goal.
    case goal(GoalPage)

    /// Creates the choices for a question.
    init(
        _ question: Place.Question,
        _ shown: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let settings = shown.document
        self =
            switch question {
            case .calendars(let role):
                .calendars(CalendarsPage(for: role, settings, facts, formats))
            case .titles(let list): .titles(TitlesPage(for: list, settings, facts, formats))
            case .targets: .targets(TargetsPage(shown, facts, formats))
            case .goal: .goal(GoalPage(shown, formats))
            }
    }
}
