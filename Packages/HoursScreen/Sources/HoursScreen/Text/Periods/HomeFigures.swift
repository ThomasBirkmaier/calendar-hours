import Foundation
import HoursCore

/// Everything that the home screen says with calendar access.
///
/// The figures stay on show when something is open, also below the sentences of the settings.
public struct HomeFigures: Hashable, Sendable {
    /// The week under the cursor.
    ///
    /// Its note says why figures are absent, also those of the month and the year.
    public let week: WeekPage
    /// The month of the week.
    public let month: PeriodRow
    /// The year of the week.
    public let year: PeriodRow
    /// The other calendars, or nil when there are none or something else stands in their place.
    public let others: OtherCalendars?
    /// The way back to today, or nil in the week of today and in the settings.
    public let today: WayToToday?
    /// What opens and closes the rules by which the app counts; an icon stands for the words.
    public let rules: StepText
    /// What opens and closes the settings.
    ///
    /// An icon stands for the words until the settings are open. With one of their questions open,
    /// a tap closes only this question.
    public let settings: StepText

    /// Creates the figures that a screen shows at a moment.
    init(_ screen: Screen, at time: Date, _ facts: Facts, _ formats: Formats) {
        let open = screen.place.open
        let periods = ShownPeriods(screen, at: time, today: facts.moment.today)
        let isInSettings = if case .settings = open { true } else { false }
        week = WeekPage(of: screen.day(at: time), facts, formats)
        month = PeriodRow(of: periods[.month], facts, formats)
        year = PeriodRow(of: periods[.year], facts, formats)
        others = OtherCalendars(periods, open: open, facts, formats)
        today =
            isInSettings ? nil : WayToToday(from: periods[.week], today: facts.moment.today)
        rules = Self.button(Wording.Home.rules, .rules)
        settings = Self.button(
            isInSettings ? Wording.Home.closeSettings : Wording.Home.settings,
            .settings(nil),
        )
    }

    /// Returns a button that opens and closes something and speaks its own words.
    private static func button(_ words: String, _ target: Place.Open) -> StepText {
        StepText(text: words, spoken: words, step: .tap(target))
    }
}
