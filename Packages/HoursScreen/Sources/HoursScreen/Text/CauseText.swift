import HoursCore

/// What is said instead of figures, and the way that leads to them.
public struct CauseText: Hashable, Sendable {
    /// What is wrong, such as “Vacation calendar missing”.
    ///
    /// It has no name of a calendar, so it fits into a line and is never cut. The name stands
    /// where the button leads to.
    public let title: String
    /// What VoiceOver speaks for it, with the names of the calendars.
    public let spoken: String
    /// Why the app needs the access, or nil when it has it.
    public let detail: String?
    /// The button that leads to the figures.
    public let button: TapText

    /// Creates the text for a cause, with the settings of the system named as on a phone.
    init(_ cause: Cause) {
        self.init(cause, isInWindow: false)
    }

    /// Creates the text for a cause.
    ///
    /// With several missing calendars the button leads to the choice for the first one: work before
    /// vacation, vacation before holidays, holidays before commutes.
    ///
    /// - Parameters:
    ///   - cause: What is wrong.
    ///   - isInWindow: Whether it stands in a window of a Mac, whose settings of the system have
    ///     another name.
    init(_ cause: Cause, isInWindow: Bool) {
        typealias Words = Wording.Causes
        switch cause {
        case .accessUndecided:
            title = Words.noAccess
            spoken = title
            detail = Words.whyAccess
            button = TapText(Words.askForAccess, .accessQuestion)
        case .accessDenied:
            title = Words.noAccess
            spoken = title
            detail = Words.whyAccess
            button = TapText(
                isInWindow ? Words.openSystemSettings : Words.openSettings,
                .systemSettings,
            )
        case .noWorkCalendar:
            title = Words.noWorkCalendar
            spoken = title
            detail = nil
            button = TapText(Words.choose, .step(.tap(.settings(.calendars(.work)))))
        case .missingCalendars(let calendars):
            let roles = CalendarRole.allCases.filter(calendars.values.contains)
            let names = roles.flatMap { role in calendars.filter { $0.value == role }.keys.names }
            title = Words.missing(Array(calendars.values))
            spoken = Wording.sentence(title, [Wording.list(names)])
            detail = nil
            let question = roles.first.map(Place.Question.calendars)
            button = TapText(Words.choose, .step(.tap(.settings(question))))
        }
    }
}
