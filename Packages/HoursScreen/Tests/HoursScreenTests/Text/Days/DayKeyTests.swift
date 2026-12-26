import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the signs of the days mean in a window, while days on site are open.
struct DayKeyTests {
    private var scenario = Scenario()

    private var week: Period { Period(.week, containing: scenario.today) }

    /// Returns the key at rest in a window with a width, once the person has done some steps.
    private func key(after steps: Step..., in width: Double = 1_120) -> DayKey? {
        let screen = screen(after: steps, in: width)
        return scenario.home(on: screen, at: screen.restsFrom(at: start)).figures?.dayKey
    }

    private func screen(after steps: [Step], in width: Double) -> Screen {
        var screen = Screen.on(scenario.today, scenario.settings)
        screen.adapt(to: .window(width), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    @Test(arguments: [756.0, 1_120])
    mutating func `a window counts the days of each kind`(width: Double) throws {
        scenario.addOrdinaryDays(week.days)
        scenario.addAllDay("Hiking", on: week.days.lowerBound...week.days.lowerBound)
        let key = try #require(key(after: .tap(.attendance(.week)), in: width))
        #expect(key.name.title == "This week")
        #expect(key.entries.map(\.name) == ["On site", "Home", "Off"])
        #expect(key.entries.map(\.id) == [.onSite, .atHome, .dayOff])
        #expect(key.entries.map(\.count.content) == ["3", "1", "1"])
    }

    @Test
    mutating func `it tells of the period whose days are open`() {
        scenario.addOrdinaryDays(week.days)
        let names = [Place.Open.attendance(.month), .remaining, .attendance(.year)]
            .map { key(after: .tap($0))?.name.title }
        #expect(names == ["October", "October", "2026"])
        let next = key(after: .tap(.attendance(.week)), .move(1))
        #expect(next?.entries.map(\.count.content) == ["0", "0", "0"])
    }

    @Test
    mutating func `a missing calendar withholds the numbers, because it could make days off`() {
        scenario.addOrdinaryDays(week.days)
        scenario.removeCalendar(Scenario.vacation)
        let entries = key(after: .tap(.attendance(.week)))?.entries
        #expect(entries?.map(\.name) == ["On site", "Home", "Off"])
        #expect(entries?.allSatisfy { $0.count.content == nil } == true)
    }

    @Test
    mutating func `it stands only while days on site are open, and never in a narrow window`() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        #expect(key() == nil && key(after: .tap(.hours(.month))) == nil)
        #expect(key(after: .tap(.attendance(.week)), in: 440) == nil)
        var screen = screen(after: [.tap(.attendance(.month))], in: 1_120)
        let open = screen.restsFrom(at: start)
        screen.take(.tap(.attendance(.month)), at: open)
        // The calendars take the place back at once, so no other numbers are seen while it fades.
        let closing = scenario.home(on: screen, at: open + 0.05).figures
        #expect(closing?.dayKey == nil && closing?.others?.name.title == "This week")
    }

    @Test
    func `somebody who does not count days on site has no key while they fade`() {
        var screen = screen(after: [.tap(.attendance(.month))], in: 1_120)
        let open = screen.restsFrom(at: start)
        var without = scenario
        without.select("Commute", in: .commute, isSelected: false)
        screen.follow(without.facts, at: open)
        #expect(without.home(on: screen, at: open + 0.05).figures?.dayKey == nil)
    }
}
