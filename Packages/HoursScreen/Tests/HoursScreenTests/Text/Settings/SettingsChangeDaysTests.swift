import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The first day that counts differently after a change of the settings.
struct SettingsChangeDaysTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36, from: Month(1, of: 2_025))
        try scenario.setTarget(30, from: Month(7, of: 2_026))
    }

    private func firstDay(_ change: SettingsChange) -> Day? {
        change.firstDay(in: scenario.settings, scenario.facts, at: .now)
    }

    @Test(
        arguments: [
            // The month begins at a weekend.
            (Journeys.target(38, from: Month(8, of: 2_026)), Day(3, 8, 2_026)),
            (Journeys.target(38, from: Month(7, of: 2_026)), Day(1, 7, 2_026)),
            (Journeys.target(38, from: Month(1, of: 2_027)), Day(1, 1, 2_027)),
            // Of a target that is older than this year, this year is what is seen.
            (Journeys.target(38, from: Month(1, of: 2_025)), Day(1, 1, 2_026)),
            (Journeys.target(nil, from: Month(7, of: 2_026)), Day(1, 7, 2_026)),
            // Nothing that is seen changes.
            (Journeys.target(30, from: Month(9, of: 2_026)), nil),
            (Journeys.target(38, from: Month(1, of: 2_028)), nil),
            (Journeys.target(200, from: Month(8, of: 2_026)), nil),
        ] as [(SettingsChange, Day?)]
    )
    func `a weekly target begins on the first working day that it changes`(
        change: SettingsChange,
        day: Day?,
    ) {
        #expect(firstDay(change) == day)
    }

    @Test
    func `a target that moves by a month changes the earlier one of both`() throws {
        let row = try #require(scenario.targets.rows.last)
        #expect(firstDay(try #require(row.earlier.change)) == Day(1, 6, 2_026))
        #expect(firstDay(try #require(row.later.change)) == Day(1, 7, 2_026))
    }

    @Test
    mutating func `a holiday belongs to its first weekday in this year`() {
        let days = [
            Day(26, 12, 2_025)...Day(26, 12, 2_025), Day(25, 12, 2_026)...Day(28, 12, 2_026),
        ]
        for day in days { scenario.addAllDay("Boxing Day", on: day, in: Scenario.holidays) }
        scenario.addAllDay(
            "Half Term",
            on: Day(17, 10, 2_026)...Day(18, 10, 2_026),
            in: Scenario.holidays,
        )
        let change = { (title: String, list: TitleList) in
            SettingsChange.title(
                TitleChange(title: EventTitle(title), list: list, isSelected: true)
            )
        }
        #expect(firstDay(change("Boxing Day", .holidays)) == Day(25, 12, 2_026))
        #expect(firstDay(change("Half Term", .holidays)) == nil)
        #expect(firstDay(change("Easter", .holidays)) == nil)
        #expect(firstDay(change("Commute", .commute)) == nil)
    }

    @Test
    func `every other change belongs to no week`() {
        let target = Journeys.target(38, from: Month(8, of: 2_026))
        for change in [SettingsChange.goal(nil), .all([]), .all([target, .goal(nil)])] {
            #expect(firstDay(change) == nil)
        }
    }
}
