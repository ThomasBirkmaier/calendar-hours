import HoursCore

/// What is said instead of figures, and the way that leads to them.
public struct CauseText: Hashable, Sendable {
    /// What is wrong, such as “Calendar missing: Vacation”, as VoiceOver always speaks it.
    public let title: String
    /// The same in fewer words, such as “Missing: Vacation”, for a line without room for the title,
    /// or nil when there are none.
    ///
    /// Only names of calendars can be too long even for it, so only they end with “…”.
    public let shortTitle: String?
    /// Why the app needs the access, or nil when it has it.
    public let detail: String?
    /// The button that leads to the figures.
    public let button: TapText

    /// Creates the text for a cause.
    ///
    /// Of several missing calendars it names all, and the button leads to the choice for the first
    /// one: work before vacation, vacation before holidays.
    init(_ cause: Cause) {
        typealias Words = Wording.Causes
        switch cause {
        case .accessUndecided:
            title = Words.noAccess
            shortTitle = nil
            detail = Words.whyAccess
            button = TapText(Words.askForAccess, .accessQuestion)
        case .accessDenied:
            title = Words.noAccess
            shortTitle = nil
            detail = Words.whyAccess
            button = TapText(Words.openSettings, .systemSettings)
        case .noWorkCalendar:
            title = Words.noWorkCalendar
            shortTitle = nil
            detail = nil
            button = TapText(Words.choose, .step(.tap(.settings(.calendars(.work)))))
        case .missingCalendars(let calendars):
            let roles = CalendarRole.allCases.filter(calendars.values.contains)
            let names = roles.flatMap { role in calendars.filter { $0.value == role }.keys.names }
            title = Words.missing(names)
            shortTitle = Words.missingShort(names)
            detail = nil
            let question = roles.first.map(Place.Question.calendars)
            button = TapText(Words.choose, .step(.tap(.settings(question))))
        }
    }
}
