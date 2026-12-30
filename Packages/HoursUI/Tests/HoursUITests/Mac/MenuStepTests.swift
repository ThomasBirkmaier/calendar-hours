import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the menus of a Mac ask the screen for")
struct MenuStepTests {
    private let test: TestSession

    private var place: Place { test.session.screen.place }

    init() throws {
        test = try TestSession()
    }

    /// Lets the strip frame a length of time as the menu does it.
    private func frame(_ unit: Period.Unit) {
        test.session.command(.frame(unit))
        test.rest()
    }

    @Test
    func `at rest a length of time shows its hours, and the week shows nothing more`() {
        frame(.month)
        #expect(place.open == .hours(.month))
        frame(.year)
        #expect(place.open == .hours(.year))
        frame(.week)
        #expect(place.open == nil)
        frame(.week)
        #expect(place.open == nil)
    }

    @Test
    func `the open days of a week give way to a month`() {
        test.finish(.tap(.hours(.week)))
        frame(.month)
        #expect(place.open == .hours(.month))
    }

    @Test
    func `the days on site stay open for another length of time`() {
        test.session.command(place.stepToDaysOnSite)
        #expect(place.showsDaysOnSite && place.open == .attendance(.week))
        frame(.year)
        #expect(place.open == .attendance(.year))
        test.finish(.tap(.remaining))
        #expect(place.showsDaysOnSite)
        frame(.week)
        #expect(place.open == .attendance(.week))
        test.session.command(place.stepToDaysOnSite)
        #expect(!place.showsDaysOnSite && place.open == nil)
    }

    @Test
    func `[SR-93d00e07a1fa/AK-qvkr] the other calendars stay open for another length of time`()
        async throws
    {
        await test.follow()
        test.finish(.tap(.others(.week)))
        frame(.month)
        #expect(place.open == .others(.month))
        let calendar = try #require(test.figures().others?.all.first)
        test.finish(calendar.step)
        #expect(place.open == .other(calendar.id, .month))
        frame(.year)
        #expect(place.open == .other(calendar.id, .year))
    }

    @Test
    func `the titles of work stay open in a month and in a year only`() {
        test.finish(.tap(.work(.month)))
        frame(.year)
        #expect(place.open == .work(.year))
        frame(.month)
        #expect(place.open == .work(.month))
        frame(.week)
        #expect(place.open == nil)
    }

    @Test
    func `beside the events of a day an item does all that it says`() {
        func openDay() {
            test.finish(.tap(.hours(.week)))
            test.finish(.day(test.session.screen.today))
        }
        openDay()
        #expect(place.shownDay != nil)
        frame(.month)
        #expect(place.open == .hours(.month) && place.shownDay == nil)
        frame(.week)
        openDay()
        #expect(place.shownDay != nil)
        test.session.command(place.stepToDaysOnSite)
        #expect(place.open == .attendance(.week) && place.shownDay == nil)
    }

    @Test
    func `the settings frame a year and nothing else`() {
        test.finish(.tap(.settings(nil)))
        frame(.week)
        #expect(place.open == .settings(nil) && place.unit == .year)
    }

    @Test(arguments: WideWindow.allCases)
    func `in a window the settings give way to what the menu asks for`(window: WideWindow) {
        window.open(test)
        for unit in Period.Unit.allCases {
            test.finish(.tap(.settings(.goal)))
            frame(unit)
            #expect(!place.isInSettings && place.unit == unit)
        }
        // Below the settings the hours of the year are open, so the item keeps to the year.
        test.finish(.tap(.settings(nil)))
        test.session.command(place.stepToDaysOnSite)
        #expect(place.open == .attendance(.year))
    }

    @Test
    func `the rules go with every item, also when all is as asked`() {
        test.session.take(.rules)
        frame(.week)
        #expect(!place.showsRules)
        test.session.take(.rules)
        frame(.month)
        #expect(!place.showsRules && place.unit == .month)
    }
}
