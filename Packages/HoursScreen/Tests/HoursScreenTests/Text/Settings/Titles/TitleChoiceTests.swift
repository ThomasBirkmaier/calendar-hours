import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What stands beside each title on 14 October 2026.
struct TitleChoiceTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// Returns the titles for a list as VoiceOver speaks them.
    private func spoken(for list: TitleList) -> [String] {
        scenario.titles(for: list).choices.content?.map(\.spoken) ?? []
    }

    private mutating func addHoliday(_ title: String, _ day: Day) {
        scenario.addAllDay(title, on: day...day, in: Scenario.holidays)
    }

    @Test
    mutating func `a commute title says how often and from when`() {
        #expect(spoken(for: .commute) == ["Commute, none this year"])
        for day in 0..<3 {
            scenario.add("Commute", on: monday.advanced(by: day), at(7, 15)..<at(8))
        }
        scenario.add("", on: monday, at(9)..<at(12))
        #expect(
            spoken(for: .commute) == [
                "Commute, 3 times this year, from 07:15", "No title, once this year, from 09:00",
            ]
        )
    }

    @Test
    mutating func `a sick title says on how many weekdays it stands`() {
        #expect(spoken(for: .sickness) == ["Sick, none this year"])
        scenario.addAllDay("Sick", on: monday...monday.advanced(by: 6), in: Scenario.work)
        scenario.addAllDay("Sick", on: monday...monday, in: Scenario.work)
        scenario.addAllDay("Fair", on: monday...monday, in: Scenario.work)
        scenario.addAllDay(
            "Move",
            on: Day(17, 10, 2_026)...Day(18, 10, 2_026),
            in: Scenario.work,
        )
        #expect(
            spoken(for: .sickness) == [
                "Sick, 5 weekdays this year", "Fair, Monday, 12 October",
                "Move, no weekday this year",
            ]
        )
    }

    @Test(arguments: [Day(14, 10, 2_026), Day(14, 10, 2_029)])
    mutating func `what stands beside a title does not change with the year on show`(shown: Day) {
        for year in 2_024...2_030 {
            scenario.add("Commute", on: Day(3, 3, year), at(5)..<at(6))
            scenario.addAllDay("Sick", on: Day(4, 3, year)...Day(5, 3, year), in: Scenario.work)
        }
        let days = Period(.week, containing: shown).daysToRead(today: scenario.today)
        let snapshot = Snapshot(
            of: days,
            clock: scenario.clock,
            at: scenario.time,
            in: scenario.store,
        )
        let reading = Reading(snapshot, settings: scenario.settings)
        let facts = Facts(reading, by: scenario.settings, at: scenario.moment)
        let texts = [TitleList.commute, .sickness]
            .flatMap { list in
                TitlesPage(for: list, scenario.settings, facts, .british).choices.content ?? []
            }
            .map(\.evidence?.text)
        #expect(texts == ["once, from 05:00", "2 weekdays"])
    }

    @Test
    mutating func `a list of holidays counts the days as the sentence above it does`() {
        let christmas = Day(25, 12, 2_026)...Day(26, 12, 2_026)
        scenario.addAllDay("Christmas", on: christmas, in: Scenario.holidays)
        scenario.select("Christmas", in: .holidays)
        #expect(spoken(for: .holidays) == ["Christmas, Friday, 25 December"])
        #expect(scenario.sentences[2] == "plus [1 day] from [Holidays]")
    }

    @Test
    mutating func `a holiday says its day`() {
        addHoliday("Christmas Day", Day(25, 12, 2_026))
        addHoliday("Carnival", Day(16, 2, 2_026))
        addHoliday("Carnival", Day(17, 2, 2_026))
        scenario.select("Former holiday", in: .holidays)
        #expect(
            Set(spoken(for: .holidays)) == [
                "Carnival, 2 weekdays this year", "Christmas Day, Friday, 25 December",
                "Former holiday, none this year",
            ]
        )
        let texts = scenario.titles(for: .holidays).choices.content?.compactMap(\.evidence?.text)
        #expect(texts?.contains("Fri 25 Dec") == true)
    }

    @Test
    mutating func `[SR-402f3c572567/AK-v76y] a holiday that takes no weekday off says so`() {
        addHoliday("Christmas Day", Day(25, 12, 2_026))
        addHoliday("Boxing Day", Day(26, 12, 2_026))
        addHoliday("Next year only", Day(5, 5, 2_027))
        let texts = scenario.titles(for: .holidays).choices.content?
            .map { "\($0.title): \($0.evidence?.text ?? "")" }
        #expect(
            texts == [
                "Christmas Day: Fri 25 Dec", "Boxing Day: no weekday",
                "Next year only: none this year",
            ]
        )
    }

    @Test
    mutating func `all holidays can be ticked and cleared at once`() throws {
        #expect(scenario.titles(for: .holidays).all == nil)
        addHoliday("New Year", Day(1, 1, 2_026))
        addHoliday("Good Friday", Day(3, 4, 2_026))
        scenario.select("New Year", in: .holidays)
        let tick = try #require(scenario.titles(for: .holidays).all)
        #expect(tick.text == "Tick all")
        try scenario.apply(tick.change)
        #expect(scenario.titles(for: .holidays, .chosen) == ["New Year", "Good Friday"])
        let clear = try #require(scenario.titles(for: .holidays).all)
        #expect(clear.text == "Clear all")
        try scenario.apply(clear.change)
        #expect(scenario.titles(for: .holidays, .open) == ["New Year", "Good Friday"])
        #expect(scenario.titles(for: .commute).all == nil)
    }

    @Test(arguments: [
        (TitleList.commute, "No events with a time yet"),
        (.sickness, "No all-day events yet"),
        (.holidays, "No all-day events yet"),
    ])
    mutating func `calendars without titles are told`(list: TitleList, note: String) {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.select("Sick", in: .sickness, isSelected: false)
        #expect(scenario.titles(for: list).choices == .known([]))
        #expect(scenario.titles(for: list).note == note)
    }

    @Test
    mutating func `a work calendar with nothing but whole days has no events with a time`() {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.addAllDay("Fair", on: monday...monday, in: Scenario.work)
        #expect(scenario.titles(for: .commute).choices == .known([]))
        #expect(scenario.titles(for: .commute).note == "No events with a time yet")
    }

    @Test(arguments: [
        (TitleList.commute, "Choose your work calendar first."),
        (.sickness, "Choose your work calendar first."),
        (.holidays, "Choose your holiday calendar first."),
    ])
    mutating func `without a calendar there are no titles`(list: TitleList, note: String) {
        scenario.settings = SettingsDocument()
        #expect(scenario.titles(for: list).note == note)
    }

    @Test
    mutating func `a missing calendar keeps the titles but not what it says about them`() {
        scenario.add("Commute", on: monday, at(7)..<at(8))
        #expect(scenario.titles(for: .commute).note == nil)
        scenario.removeCalendar(Scenario.work)
        #expect(spoken(for: .commute) == ["Commute"])
        #expect(scenario.titles(for: .commute).note == "Calendar missing: Office")
        #expect(scenario.titles(for: .holidays).note == "No all-day events yet")
    }

    @Test
    mutating func `two missing calendars of one name are several`() {
        let twin = CalendarDescription(title: Scenario.work, account: "Mail")
        scenario.settings.assign(.work, to: twin, at: .now)
        scenario.removeCalendar(Scenario.work)
        #expect(scenario.titles(for: .commute).note == "Calendars missing: Office")
    }

    @Test
    mutating func `nothing is offered before the events are known`() {
        let waiting = scenario.unread
        let page = TitlesPage(for: .commute, scenario.settings, waiting, .british)
        #expect(page.choices == .waiting && page.note == nil && page.all == nil)
    }

    @Test
    mutating func `times and dates are written as the device does`() {
        scenario.add("Commute", on: monday, at(7, 15)..<at(8))
        addHoliday("Christmas Day", Day(25, 12, 2_026))
        let texts = [TitleList.commute, .holidays]
            .flatMap { list in
                TitlesPage(for: list, scenario.settings, scenario.facts, .american).choices.content
                    ?? []
            }
            .compactMap(\.evidence?.text)
        #expect(texts == ["once, from 7:15\u{202F}AM", "Fri Dec 25"])
    }
}
