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
    /// The weeks or the months that the strip frames, with their hours or their rates, or nil
    /// while it shows days or nothing but a week is on show.
    public let parts: Slot<[PeriodPart]>?
    /// The other calendars, or nil when there are none or something else stands in their place.
    public let others: OtherCalendars?
    /// The other calendars as they stand there once nothing covers them, or nil.
    ///
    /// They are known while the days of a week, a rate or the settings come into their place or
    /// leave it, tell of the same time as all figures, and fade on this way. Nobody can tap them.
    /// Without other calendars it is the word for the work, also while its month or year closes.
    public let coveredOthers: OtherCalendars?
    /// All other calendars for a menu, also while something else has their place above the strip,
    /// or none on a screen without a title bar, which has no menus.
    public let allOthers: [OtherCalendarFigure]
    /// What the signs of the days mean, in the place of the other calendars, or nil while no rate
    /// is open and where the days of the week do not always stand.
    public let dayKey: DayKey?
    /// What stands on the screen only because the person has opened it, or nil.
    ///
    /// Where the days of the week always stand, they show the events of a calendar themselves.
    public let opened: OpenedPage?
    /// The settings in a window of their own, which cover nothing here, or nil while it is closed.
    public let settingsBeside: SettingsPage?
    /// The day whose events are on show, or nil, also while a finger that closes the week moves the
    /// rows of its days, and always where these rows say all of them.
    public let shownDay: DayPage?
    /// The rules by which the app counts, above everything else, or nil until somebody asks.
    public let shownRules: RulesPage?
    /// What needs an answer or has gone wrong although the figures are there.
    ///
    /// It belongs to no week, so it gives way to the way back to today, which has the same place.
    public let notices: [Notice]
    /// The way back to today, or nil while the person reads the week of today, and in the settings
    /// above the figures.
    ///
    /// A week to which a changed setting leads the strip is not read, because the strip goes home
    /// by itself.
    public let today: WayToToday?
    /// What shows and hides the rules; an icon stands for the words.
    public let rules: TapText
    /// What opens and closes the settings, and at the first start confirms them.
    ///
    /// There, with a calendar for work, it first opens the question which holidays are off, as long
    /// as nobody has answered it. An icon stands for the words until the settings are open.
    public let settings: TapText
    /// Whether all of this stands in a window, whose menu leads to the settings.
    let hasTitleBar: Bool

    /// Creates the figures that a screen shows at a moment.
    init(
        _ screen: Screen,
        at time: Date,
        _ settings: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let state = OpenState(of: screen, at: time, facts)
        let day = screen.day(at: time)
        let line = Weeks.week(Int(screen.pose(at: time).toldWeek.rounded()))
        week = WeekPage(of: day, noteOf: line, state, facts, formats)
        month = PeriodRow(of: Period(.month, containing: day), state, facts, formats)
        year = PeriodRow(of: Period(.year, containing: day), state, facts, formats)
        parts = PeriodPart.all(beside: state.open, at: day, facts, formats)
        let calendars = SeenCalendars(on: screen, state, at: day, facts, formats)
        (others, coveredOthers) = (calendars.shown, calendars.covered)
        allOthers = calendars.all
        dayKey = state.daysStand ? DayKey(state, at: day, facts, formats) : nil
        opened = OpenedPage(
            state.openOnPage,
            showing: state.title,
            at: day,
            settings,
            facts,
            formats,
        )
        settingsBeside = SettingsPage(beside: screen.place, settings, facts, formats)
        let shown = state.daysStand ? nil : state.shownDay
        shownDay = shown.map { DayPage(of: $0, facts, formats) }
        shownRules = screen.place.showsRules ? RulesPage(facts) : nil
        let read = Period(.week, containing: screen.isAway(at: time) ? screen.place.day : day)
        today = state.isInSettings ? nil : WayToToday(from: read, today: facts.moment.today)
        let isAsked = state.isInSettings || screen.place.asks(.titles(.holidays))
        notices = today == nil ? Notice.all(settings, facts, isAsked: isAsked) : []
        rules = TapText(Wording.Home.rules, .step(.rules))
        self.settings = Self.button(for: settings, screen.place, facts)
        hasTitleBar = screen.room.hasTitleBar
    }

    /// Returns what opens and closes the settings, or confirms what they propose.
    ///
    /// Without a calendar for work there are no hours that a holiday could change, so nothing is
    /// asked before the confirmation. While the holidays are open, it confirms with ticks or
    /// without.
    private static func button(
        for settings: ShownSettings,
        _ place: Place,
        _ facts: Facts,
    ) -> TapText {
        typealias Words = Wording.Home
        guard let proposal = settings.proposal else {
            let words = place.hasSettings ? Words.done : Words.settings
            return TapText(words, .step(.tap(.settings(nil))))
        }
        let question = Place.Question.titles(.holidays)
        let asksFirst =
            settings.document.assignedCalendars.values.contains(.work)
            && !place.asks(question) && facts.asksForHolidays(by: settings.document)
        return asksFirst
            ? TapText(
                text: Words.start,
                spoken: Words.spokenStart,
                tap: .step(.tap(.settings(question))),
            )
            : TapText(Words.start, .start(proposal.change))
    }
}
