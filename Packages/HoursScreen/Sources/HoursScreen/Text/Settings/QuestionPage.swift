import HoursCore

/// The choices behind a word of the settings.
public enum QuestionPage: Hashable, Sendable {
    /// The calendars for a role, or the other ones that are shown.
    case calendars(CalendarsPage)
    /// The titles for a list.
    case titles(TitlesPage)
    /// The weekly targets.
    case targets(TargetsPage)
    /// The on-site goal.
    case goal(GoalPage)

    /// Creates the choices for a question, or nil for the on-site goal of somebody who does not use
    /// days on site, and for the other calendars without any and at the first start.
    init?(
        _ question: Place.Question,
        _ shown: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let settings = shown.document
        switch question {
        case .calendars(let role):
            self = .calendars(CalendarsPage(for: role, settings, facts, formats))
        case .titles(let list): self = .titles(TitlesPage(for: list, settings, facts, formats))
        case .targets: self = .targets(TargetsPage(shown, facts, formats))
        case .goal:
            guard let daysOnSite = settings.daysOnSite else { return nil }
            self = .goal(GoalPage(daysOnSite, lastGoal: shown.lastGoal, formats))
        case .others:
            let page = CalendarsPage(ofOthers: settings, facts, formats)
            guard !shown.isProposal, page.choices.content?.isEmpty != true else { return nil }
            self = .calendars(page)
        }
    }
}
