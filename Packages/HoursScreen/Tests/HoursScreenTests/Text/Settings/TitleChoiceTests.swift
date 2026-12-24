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
        #expect(spoken(for: .commute) == ["Commute, no events"])
        for day in 0..<3 {
            scenario.add("Commute", on: monday.advanced(by: day), at(7, 15)..<at(8))
        }
        scenario.add("", on: monday, at(9)..<at(12))
        #expect(
            spoken(for: .commute) == ["Commute, 3 times, from 7:15", "No title, once, from 9:00"]
        )
    }

    @Test
    mutating func `a sick title says on how many days it stands`() {
        #expect(spoken(for: .sickness) == ["Sick, none this year"])
        scenario.addAllDay("Sick", on: monday...monday.advanced(by: 6), in: Scenario.work)
        scenario.addAllDay("Sick", on: monday...monday, in: Scenario.work)
        scenario.addAllDay("Fair", on: monday...monday, in: Scenario.work)
        #expect(spoken(for: .sickness) == ["Sick, 5 days this year", "Fair, 1 day this year"])
    }

    @Test
    mutating func `a holiday says its day`() {
        addHoliday("Christmas Day", Day(25, 12, 2_026))
        addHoliday("Carnival", Day(16, 2, 2_026))
        addHoliday("Carnival", Day(17, 2, 2_026))
        scenario.select("Former holiday", in: .holidays)
        #expect(
            Set(spoken(for: .holidays)) == [
                "Carnival, 2 days this year", "Christmas Day, Friday, 25 December",
                "Former holiday, none this year",
            ]
        )
        let texts = scenario.titles(for: .holidays).choices.content?.compactMap(\.evidence?.text)
        #expect(texts?.contains("Fri 25 Dec") == true)
    }

    @Test
    mutating func `all holidays can be ticked and cleared at once`() throws {
        #expect(scenario.titles(for: .holidays).all == nil)
        addHoliday("New Year", Day(1, 1, 2_026))
        addHoliday("Good Friday", Day(3, 4, 2_026))
        scenario.select("New Year", in: .holidays)
        let tick = try #require(scenario.titles(for: .holidays).all)
        #expect(tick.title == "Tick all")
        try scenario.apply(tick.change)
        #expect(scenario.titles(for: .holidays, .chosen) == ["New Year", "Good Friday"])
        let clear = try #require(scenario.titles(for: .holidays).all)
        #expect(clear.title == "Clear all")
        try scenario.apply(clear.change)
        #expect(scenario.titles(for: .holidays, .open) == ["New Year", "Good Friday"])
        #expect(scenario.titles(for: .commute).all == nil)
    }

    @Test(arguments: [
        (TitleList.commute, "Your work calendar has no events yet."),
        (.sickness, "Your work calendar has no all-day events yet."),
        (.holidays, "Your holiday calendar has no all-day events yet."),
    ])
    mutating func `calendars without titles are told`(list: TitleList, note: String) {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.select("Sick", in: .sickness, isSelected: false)
        #expect(scenario.titles(for: list).choices == .known([]))
        #expect(scenario.titles(for: list).note == note)
    }

    @Test(arguments: [
        (TitleList.commute, "Choose the calendar of your work first."),
        (.sickness, "Choose the calendar of your work first."),
        (.holidays, "Choose the calendar of the holidays first."),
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
        #expect(scenario.titles(for: .commute).note == "Office calendar missing")
        #expect(
            scenario.titles(for: .holidays).note == "Your holiday calendar has no all-day "
                + "events yet."
        )
    }

    @Test
    mutating func `nothing is offered before the events are known`() {
        let waiting = Facts(nil, at: scenario.moment)
        let page = TitlesPage(for: .commute, scenario.settings, waiting, .british)
        #expect(page.choices == .waiting && page.note == nil && page.all == nil)
    }

    @Test
    mutating func `times and dates are written as the device does`() {
        scenario.add("Commute", on: monday, at(7, 15)..<at(8))
        addHoliday("Christmas Day", Day(25, 12, 2_026))
        let formats = Formats(locale: Locale(identifier: "en_US"))
        let texts = [TitleList.commute, .holidays]
            .flatMap { list in
                TitlesPage(for: list, scenario.settings, scenario.facts, formats).choices.content
                    ?? []
            }
            .compactMap(\.evidence?.text)
        #expect(texts == ["once, from 7:15\u{202F}AM", "Fri Dec 25"])
    }
}
