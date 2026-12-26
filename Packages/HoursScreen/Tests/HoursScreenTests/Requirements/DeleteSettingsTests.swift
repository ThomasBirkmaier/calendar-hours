import HoursCore
import Testing

@testable import HoursScreen

/// Where the app offers to delete all settings, and what it says afterwards.
struct DeleteSettingsTests {
    private static let both = ["Privacy policy", "Delete all settings"]

    private var scenario = Scenario()

    /// The words below the reason why there is no access.
    private var linksWithoutAccess: [String] {
        scenario.home(after: []).noAccess?.links.map(\.text) ?? []
    }

    @Test
    mutating func `[SR-e78ff9773c85/AK-fkf7] the settings end with both words, also when empty`() {
        #expect(scenario.settingsPage(asking: .goal).links.map(\.text) == Self.both)
        scenario.settings = SettingsDocument()
        let page = scenario.home(after: [.tap(.settings(nil))]).settings
        #expect(page?.introduction != nil && page?.links.map(\.text) == Self.both)
        #expect(page?.links.map(\.spoken) == Self.both)
        #expect(page?.links.map(\.tap) == [.privacyPolicy, .deletionQuestion])
    }

    @Test
    mutating func `[SR-e8d09acc1cc9/AK-c85z] before the access only the policy is offered`() {
        scenario.access = .undecided
        #expect(linksWithoutAccess == ["Privacy policy"])
    }

    @Test
    mutating func `once the access is denied, what is stored can be deleted`() {
        scenario.access = .denied
        #expect(linksWithoutAccess == Self.both)
        // A choice that was taken back holds a name as well.
        scenario.settings = SettingsDocument()
        scenario.assign(nil, to: "Office")
        #expect(linksWithoutAccess == Self.both)
        scenario.settings.deleteAll(at: start)
        #expect(linksWithoutAccess == ["Privacy policy"])
        scenario.settings = SettingsDocument()
        #expect(linksWithoutAccess == ["Privacy policy"])
    }

    @Test
    func `the question says what is deleted and what stays`() {
        #expect(DeletionQuestion.title == "Delete all settings?")
        #expect(
            DeletionQuestion.text == "This applies to all your devices and can’t be undone. "
                + "Your calendars stay as they are."
        )
        #expect(DeletionQuestion.cancel == "Cancel" && DeletionQuestion.confirm == "Delete")
    }

    @Test
    mutating func `[SR-e78ff9773c85/AK-n2jh] nothing is set any more, and the week asks for work`()
        throws
    {
        try scenario.setTarget(36, from: Month(3, of: 2_026))
        scenario.settings.setOnSiteGoal(try #require(OnSiteGoal(percent: 60)), at: start)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        #expect(scenario.home(after: []).figures?.week.hours.target == .known("36"))

        scenario.settings.deleteAll(at: start)
        #expect(scenario.settings.assignedCalendars.isEmpty)
        #expect(scenario.settings.weeklyTargets.byStartMonth.isEmpty)
        #expect(scenario.settings.onSiteGoal == nil)
        let figures = try #require(scenario.home(after: []).figures)
        #expect(figures.week.note == .cause(CauseText(.noWorkCalendar)))
        #expect(figures.month.onSite == nil && figures.opened == nil)
    }

    @Test
    mutating func `afterwards the settings are those of a first start`() {
        scenario.calendars = ["Work", "Vacation"]
        scenario.settings.deleteAll(at: start)
        let figures = scenario.home(after: [.tap(.settings(.calendars(.work)))])
        #expect(figures.settings?.introduction == "Found in your calendars. Please check.")
        #expect(figures.settings?.sentences.first?.written == "Work is in [Work]")
        #expect(figures.figures?.settings.text == "Start")
        #expect(scenario.settings.isEmpty)

        var screen = Screen.on(scenario.today)
        screen.openSettingsAtFirstStart(scenario.settings, scenario.facts, at: start)
        #expect(screen.place.open == .settings(nil))
    }
}
