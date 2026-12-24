import Foundation
import HoursCore

/// Everything that the home screen says with calendar access.
///
/// The figures stay on show when something is open, also below the sentences of the settings.
public struct HomeFigures: Hashable, Sendable {
    /// What needs an answer or has gone wrong, although the figures are there.
    public let notices: [Notice]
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
    /// What the person has opened, or nil at rest and for the list of all other calendars.
    public let opened: OpenedPage?
    /// The day whose events are on show, or nil.
    public let shownDay: DayPage?
    /// The strip as VoiceOver offers it.
    public let strip: StripValue
    /// The way back to today, or nil in the week of today and in the settings.
    public let today: WayToToday?
    /// The rules by which the app counts, above everything else, or nil until somebody asks.
    public let shownRules: RulesPage?
    /// What shows and hides the rules; an icon stands for the words.
    public let rules: TapText
    /// What opens and closes the settings, and at the first start confirms them.
    ///
    /// An icon stands for the words until the settings are open.
    public let settings: TapText

    /// Creates the figures that a screen shows at a moment.
    init(
        _ screen: Screen,
        at time: Date,
        _ settings: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let open = screen.place.open
        let day = screen.day(at: time)
        let isInSettings = open?.isSettings == true
        notices = Notice.all(settings, isInSettings: isInSettings, facts)
        week = WeekPage(of: day, facts, formats)
        month = PeriodRow(of: Period(.month, containing: day), facts, formats)
        year = PeriodRow(of: Period(.year, containing: day), facts, formats)
        others = OtherCalendars(beside: open, at: day, facts, formats)
        opened = open.flatMap { OpenedPage($0, at: day, settings, facts, formats) }
        shownDay = screen.place.shownDay.map { DayPage(of: $0, facts, formats) }
        strip = StripValue(screen, formats)
        today =
            isInSettings
            ? nil : WayToToday(from: Period(.week, containing: day), today: screen.today)
        shownRules = screen.place.showsRules ? RulesPage() : nil
        rules = TapText(Wording.Home.rules, .step(.rules))
        self.settings =
            if let proposal = settings.proposal {
                TapText(Wording.Home.start, .start(proposal.change))
            } else {
                TapText(
                    isInSettings ? Wording.Home.done : Wording.Home.settings,
                    .step(.tap(.settings(nil))),
                )
            }
    }
}
