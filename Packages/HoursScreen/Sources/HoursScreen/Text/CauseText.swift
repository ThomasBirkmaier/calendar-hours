public import HoursCore

/// What is said instead of figures, and the way that leads to them.
public struct CauseText: Hashable, Sendable {
    /// What a tap on the button does.
    public enum Way: Hashable, Sendable {
        /// Lets the system ask for the calendar access.
        case accessQuestion
        /// Opens the calendar access of the app in the system settings.
        case systemSettings
        /// Does a step on the screen.
        case step(Step)
    }

    /// What is wrong, such as “Vacation calendar missing”.
    public let title: String
    /// Why the app needs the access, or nil when it has it.
    public let detail: String?
    /// The words on the button.
    public let button: String
    /// What a tap on the button does.
    public let way: Way

    /// Creates the text for a cause.
    ///
    /// Of several missing calendars it names all, and the way leads to the choice for the first
    /// one: work before vacation, vacation before holidays.
    public init(_ cause: Cause) {
        typealias Words = Wording.Causes
        switch cause {
        case .accessUndecided:
            title = Words.noAccess
            detail = Words.whyAccess
            button = Words.askForAccess
            way = .accessQuestion
        case .accessDenied:
            title = Words.noAccess
            detail = Words.whyAccess
            button = Words.openSettings
            way = .systemSettings
        case .noWorkCalendar:
            title = Words.noWorkCalendar
            detail = nil
            button = Words.choose
            way = .step(.tap(.settings(.calendars(.work))))
        case .missingCalendars(let calendars):
            let roles = CalendarRole.allCases.filter(calendars.values.contains)
            let names = roles.flatMap { role in
                calendars.filter { $0.value == role }.map(\.key.title).sorted()
            }
            title = Words.missing(names)
            detail = nil
            button = Words.chooseAnother
            way = .step(.tap(.settings(roles.first.map(Place.Question.calendars))))
        }
    }
}
