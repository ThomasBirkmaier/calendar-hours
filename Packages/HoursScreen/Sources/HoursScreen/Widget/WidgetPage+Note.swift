import HoursCore

extension WidgetPage {
    /// What a widget says when figures are absent.
    public struct Note: Hashable, Sendable {
        /// That the widget needs the app, because its figures no longer last.
        static let outdated = Self(
            text: Wording.Widgets.outdated,
            short: Wording.Widgets.outdatedShort,
            spoken: Wording.Widgets.outdated,
        )

        /// The words that are shown, such as “Work calendar missing”.
        public let text: String
        /// Fewer words for where the text does not fit, as in the round widget.
        public let short: String
        /// What VoiceOver speaks, with the names of missing calendars.
        public let spoken: String
    }
}

extension WidgetPage.Note {
    /// Creates the note about a cause.
    ///
    /// No widget can ask for the access, so an undecided one is as good as a denied one.
    init(_ cause: Cause) {
        typealias Words = Wording.Widgets
        let words = CauseText(cause)
        switch cause {
        case .accessUndecided, .accessDenied:
            self.init(text: words.title, short: Words.noAccess, spoken: words.spoken)
        case .noWorkCalendar:
            self.init(
                text: Words.workNotChosen,
                short: Words.noWorkCalendar,
                spoken: Words.workNotChosen,
            )
        case .missingCalendars(let calendars):
            self.init(
                text: words.title,
                short: Wording.Causes.missing(calendars.count),
                spoken: words.spoken,
            )
        }
    }
}
