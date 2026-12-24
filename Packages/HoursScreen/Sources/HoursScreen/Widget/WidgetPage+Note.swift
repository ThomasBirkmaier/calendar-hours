import HoursCore

extension WidgetPage {
    /// What a widget says when figures are absent.
    public struct Note: Hashable, Sendable {
        /// That the widget needs the app, because its figures no longer last.
        static let outdated = Self(
            text: Wording.Widgets.outdated,
            short: Wording.Widgets.outdatedShort,
        )

        /// The words that are shown and spoken, such as “Calendar missing: Office”.
        public let text: String
        /// Fewer words for where the text does not fit.
        public let short: String
    }
}

extension WidgetPage.Note {
    /// Creates the note about a cause.
    ///
    /// No widget can ask for the access, so an undecided one is as good as a denied one.
    init(_ cause: Cause) {
        typealias Words = Wording.Widgets
        switch cause {
        case .accessUndecided, .accessDenied:
            self.init(text: CauseText(cause).title, short: Words.noAccess)
        case .noWorkCalendar:
            self.init(text: Words.workNotChosen, short: Words.noWorkCalendar)
        case .missingCalendars(let calendars):
            self.init(
                text: CauseText(cause).title,
                short: Wording.Causes.missing(calendars.keys.names.count),
            )
        }
    }
}
