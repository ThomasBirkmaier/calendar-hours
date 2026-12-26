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
    func `a weekly target begins on the first working day of its month`(
        change: SettingsChange,
        day: Day?,
    ) {
        #expect(firstDay(change) == day)
    }

    @Test
    func `a target that moves by a month changes the earlier one of both`() throws {
        let move = try #require(scenario.targets.rows.last?.move)
        #expect(firstDay(try #require(move.earlier.change)) == Day(1, 6, 2_026))
        #expect(firstDay(try #require(move.later.change)) == Day(1, 7, 2_026))
    }

    @Test
    mutating func `the only target counts on all days, so this year has it from its start on`()
        throws
    {
        scenario = Scenario()
        let august = Month(8, of: 2_026)
        #expect(firstDay(Journeys.target(38, from: august)) == Day(1, 1, 2_026))
        try scenario.setTarget(38, from: august)
        #expect(firstDay(Journeys.target(30, from: august)) == Day(1, 1, 2_026))
        #expect(firstDay(Journeys.target(nil, from: august)) == Day(1, 1, 2_026))
    }

    @Test
    mutating func `a change that takes the month of the earliest target begins there`() throws {
        scenario = Scenario()
        try scenario.setTarget(36, from: Month(3, of: 2_026))
        try scenario.setTarget(30, from: Month(4, of: 2_026))
        let change = try #require(scenario.targets.rows.last?.move?.earlier.change)
        // The first of March is a Sunday, and before it the earliest target goes on.
        #expect(firstDay(change) == Day(2, 3, 2_026))
    }

    @Test
    mutating func `a holiday that nothing else is on belongs to its first weekday in this year`() {
        let days = [
            Day(26, 12, 2_025)...Day(26, 12, 2_025), Day(25, 12, 2_026)...Day(28, 12, 2_026),
        ]
        for day in days { scenario.addAllDay("Boxing Day", on: day, in: Scenario.holidays) }
        scenario.addAllDay(
            "Half Term",
            on: Day(17, 10, 2_026)...Day(18, 10, 2_026),
            in: Scenario.holidays,
        )
        let monday = Day(12, 10, 2_026)
        scenario.addAllDay("Sick", on: monday...monday, in: Scenario.work)
        let change = { (title: String, list: TitleList) in
            SettingsChange.title(
                TitleChange(title: EventTitle(title), list: list, isSelected: true)
            )
        }
        #expect(firstDay(change("Boxing Day", .holidays)) == Day(25, 12, 2_026))
        #expect(firstDay(change("Half Term", .holidays)) == nil)
        #expect(firstDay(change("Easter", .holidays)) == nil)
        #expect(firstDay(change("Sick", .sickness)) == nil)
    }

    @Test
    mutating func `days that are off anyway are not what a target changes`() {
        // It is a Friday.
        let days = Day(1, 5, 2_026)...Day(1, 5, 2_026)
        scenario.addAllDay("May Day", on: days, in: Scenario.holidays)
        let target = Journeys.target(20, from: Month(5, of: 2_026))
        #expect(firstDay(target) == days.lowerBound)
        scenario.select("May Day", in: .holidays)
        #expect(firstDay(target) == Day(4, 5, 2_026))
        scenario.addAllDay("Hiking", on: Day(2, 5, 2_026)...Day(5, 5, 2_026))
        #expect(firstDay(target) == Day(6, 5, 2_026))
        // A year also begins on a Friday that is a holiday.
        let newYear = Day(1, 1, 2_027)...Day(1, 1, 2_027)
        scenario.addAllDay("New Year's Day", on: newYear, in: Scenario.holidays)
        scenario.select("New Year's Day", in: .holidays)
        let next = Journeys.target(20, from: Month(1, of: 2_027))
        #expect(firstDay(next) == Day(4, 1, 2_027))
        // One day less is off, and still for another reason.
        scenario.addAllDay("Hiking", on: days)
        let holiday = { (isSelected: Bool) in
            SettingsChange.title(
                TitleChange(title: EventTitle("May Day"), list: .holidays, isSelected: isSelected)
            )
        }
        #expect(firstDay(holiday(false)) == nil)
        scenario.select("May Day", in: .holidays, isSelected: false)
        #expect(firstDay(holiday(true)) == nil)
    }

    @Test
    mutating func `a holiday without a target still counts for the attendance rate`() {
        scenario = Scenario()
        let days = Day(4, 6, 2_026)...Day(4, 6, 2_026)
        scenario.addAllDay("Corpus Christi", on: days, in: Scenario.holidays)
        let title = EventTitle("Corpus Christi")
        let change = TitleChange(title: title, list: .holidays, isSelected: true)
        #expect(firstDay(.title(change)) == days.lowerBound)
        // Who was on site on the holiday stays so.
        scenario.addCommute(on: days.lowerBound)
        #expect(firstDay(.title(change)) == nil)
    }

    @Test
    mutating func `a target changes no day only while a calendar for days off is missing`() {
        let target = Journeys.target(20, from: Month(8, of: 2_026))
        // No commute changes a target, so it stays on show without the calendar of the commutes.
        scenario.removeCalendar(Scenario.commute)
        #expect(scenario.facts.cause != nil && firstDay(target) == Day(3, 8, 2_026))
        scenario.removeCalendar(Scenario.vacation)
        #expect(firstDay(target) == nil)
    }

    @Test
    func `every other change belongs to no week`() {
        let target = Journeys.target(38, from: Month(8, of: 2_026))
        let garden = DeviceCalendar(
            id: CalendarID("Garden"),
            description: CalendarDescription(title: "Garden", account: "Home"),
        )
        let leaving = OtherChange(calendar: garden, calendars: [garden], isLeftOut: true)
        for change in [
            SettingsChange.goal(nil), .all([]), .all([target, .goal(nil)]), .other(leaving),
        ] {
            #expect(firstDay(change) == nil)
        }
    }
}
