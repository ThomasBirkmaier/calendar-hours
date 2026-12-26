import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the screen shows after another device has taken the role from the last commute calendar.
struct EndOfDaysOnSiteTests {
    private var scenario = Scenario()

    init() {
        scenario.setGoal(60)
        scenario.today = Day(10, 2, 2_027)
        scenario.addOrdinaryDays(Day(1, 2, 2_027)...Day(10, 2, 2_027))
    }

    /// Takes over settings that iCloud delivers, which know no commute calendar any more.
    private mutating func deliver() {
        var other = scenario.settings
        for (calendar, role) in other.assignedCalendars where role == .commute {
            other.assign(nil, to: calendar, at: .now)
        }
        scenario.settings = scenario.settings.merged(with: other)
    }

    /// Returns the screen before and after the delivery, once everything rests, with something open
    /// and maybe the events of a day on show.
    private mutating func end(
        of open: Place.Open,
        showing day: Day? = nil,
    ) throws -> (before: HomeFigures, after: HomeFigures) {
        var screen = scenario.screen(open)
        if let day { screen.take(.day(day), at: start) }
        let rest = screen.restsFrom(at: start)
        let before = try #require(scenario.home(on: screen, at: rest).figures)
        deliver()
        screen.follow(scenario.facts, at: rest)
        let end = screen.restsFrom(at: rest)
        #expect(end > rest)
        return (before, try #require(scenario.home(on: screen, at: end).figures))
    }

    @Test
    mutating func `[SR-f1a4e9d3f992/AK-mqrw] in a week nothing is open any more`() throws {
        let (before, after) = try end(of: .attendance(.week))
        #expect(before.week.onSite?.rate.isOpen == true && before.opened != nil)
        #expect(after.week.name.spoken == "This week, 8 to 14 February")
        #expect(after.week.name == before.week.name && after.week.onSite == nil)
        #expect(!after.week.hours.isOpen && after.opened == nil && after.parts == nil)
    }

    @Test(arguments: [Place.Open.attendance(.month), .remaining])
    mutating func `[SR-f1a4e9d3f992/AK-b3x9] in a month its hours are open`(open: Place.Open)
        throws
    {
        let (before, after) = try end(of: open)
        #expect(before.opened != nil && !before.month.hours.isOpen)
        #expect(after.month.name.title == "February" && after.month.hours.isOpen)
        #expect(after.opened == nil && after.parts?.content?.count == 4)
    }

    @Test
    mutating func `[SR-f1a4e9d3f992/AK-h5qv] in a year its hours are open`() throws {
        let (before, after) = try end(of: .attendance(.year))
        #expect(before.year.onSite?.rate.isOpen == true && !before.year.hours.isOpen)
        #expect(after.year.name.title == "2027" && after.year.hours.isOpen)
        #expect(after.opened == nil && after.parts?.content?.count == 12)
    }

    @Test
    mutating func `the sheet of a day stays, and its commutes go with their calendar`() throws {
        let (before, after) = try end(of: .hours(.week), showing: scenario.today)
        let kinds = [before, after].map { $0.shownDay?.events.content?.compactMap(\.kind) }
        #expect(kinds == [["Commute"], []])
        let titles = [before, after].map { $0.shownDay?.events.content?.map(\.title) }
        #expect(titles == [["Train", "Project", "Project"], ["Project", "Project"]])
    }

    @Test
    mutating func `the sheet of a day without an event stays and has no word for a commute`() throws
    {
        let friday = Day(12, 2, 2_027)
        let (before, after) = try end(of: .hours(.week), showing: friday)
        #expect(before.shownDay?.noEvents == "No work, no commute")
        #expect(after.shownDay?.noEvents == "No work" && after.week.hours.isOpen)
    }

    @Test
    mutating func `the events of a calendar stay open as they are`() throws {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let training = Place.Open.other(CalendarID("Training"), .week)
        let (before, after) = try end(of: training)
        #expect(before.others?.all.map(\.name) == ["Training"])
        #expect(after.others?.all.map(\.name) == ["Commute", "Training"])
        #expect(before.opened != nil && before.opened == after.opened)
    }

    @Test
    mutating func `a page is right before the screen has heard of it`() {
        let screen = scenario.screen(.attendance(.month))
        deliver()
        let state = OpenState(of: screen, at: screen.restsFrom(at: start), scenario.facts)
        #expect(state.open == .hours(.month))
    }
}
