public import HoursCore

/// What is said instead of figures, and the way that leads to them.
public struct CauseText: Hashable, Sendable {
    /// What is wrong, such as “Vacation calendar missing”.
    public let title: String
    /// Why the app needs the access, or nil when it has it.
    public let detail: String?
    /// The button that leads to the figures.
    public let button: TapText

    /// Creates the text for a cause.
    ///
    /// Of several missing calendars it names all, and the button leads to the choice for the first
    /// one: work before vacation, vacation before holidays.
    public init(_ cause: Cause) {
        typealias Words = Wording.Causes
        switch cause {
        case .accessUndecided:
            title = Words.noAccess
            detail = Words.whyAccess
            button = TapText(Words.askForAccess, .accessQuestion)
        case .accessDenied:
            title = Words.noAccess
            detail = Words.whyAccess
            button = TapText(Words.openSettings, .systemSettings)
        case .noWorkCalendar:
            title = Words.noWorkCalendar
            detail = nil
            button = TapText(Words.choose, .step(.tap(.settings(.calendars(.work)))))
        case .missingCalendars(let calendars):
            let roles = CalendarRole.allCases.filter(calendars.values.contains)
            let names = roles.flatMap { role in
                calendars.filter { $0.value == role }.map(\.key.title).sorted()
            }
            title = Words.missing(names)
            detail = nil
            let question = roles.first.map(Place.Question.calendars)
            button = TapText(Words.chooseAnother, .step(.tap(.settings(question))))
        }
    }
}
