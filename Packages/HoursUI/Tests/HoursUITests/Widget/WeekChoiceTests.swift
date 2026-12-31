import Foundation
import HoursCore
import HoursScreen
import Testing
import WidgetKit

@testable import HoursUI

@Suite("The week that a tap in a widget has chosen")
struct WeekChoiceTests {
    private static let week = Period(.week, containing: Day(8, in: Month(10, of: 2_026)))

    @Test
    func `the widget finds the week and the time of the tap`() throws {
        let name = UUID().uuidString
        let storage = try #require(UserDefaults(suiteName: name))
        defer { storage.removePersistentDomain(forName: name) }
        #expect(storage.weekChoice == nil)
        let choice = WeekChoice(Self.week, at: Date(timeIntervalSinceReferenceDate: 814_000_000))
        storage.weekChoice = choice
        #expect(UserDefaults(suiteName: name)?.weekChoice == choice)
    }

    @Test
    func `what is no choice counts as none`() throws {
        let name = UUID().uuidString
        let storage = try #require(UserDefaults(suiteName: name))
        defer { storage.removePersistentDomain(forName: name) }
        storage.set("2026", forKey: "widget-week")
        #expect(storage.weekChoice == nil)
        storage.set(["week": 1_345], forKey: "widget-week")
        #expect(storage.weekChoice == nil)
    }

    @Test
    func `a tap names the week by its number`() {
        let number = Weeks.number(of: Self.week.days.lowerBound)
        #expect(ReadWeek(number).week == number && Weeks.week(number) == Self.week)
        #expect(!ReadWeek.isDiscoverable)
    }

    @Test
    func `only the large widgets follow the choice`() async throws {
        let reader = try WidgetReader(on: Day(14, in: Month(10, of: 2_026)), weeksBack: 1)
        let large = try #require(await reader.timeline(.large).entries.first).page
        #expect(large.glass?.name.title == "Week 41" && large.weeks.last?.isNow == true)
        let calm = try #require(await reader.timeline(.sevenWeeks).entries.first).page
        #expect(calm.glass?.name.title == "Week 41" && calm.weeks.map(\.isRead)[5])
        let medium = try #require(await reader.timeline(.medium).entries.first).page
        #expect(medium.rows.first?.name.title == "This week")
    }
}
