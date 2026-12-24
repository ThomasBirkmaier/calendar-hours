import HoursCore
import Testing

@testable import HoursScreen

/// What the choice of the calendars offers and what the home screen shows after it.
struct CalendarsPageTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-73bb906900a3/AK-r5x3] a calendar counts once it has its role`() throws {
        scenario.calendars.append("Shifts")
        scenario.add("Early shift", on: Day(12, 10, 2_026), at(9)..<at(12), in: "Shifts")
        try scenario.tap(Scenario.work, for: .work)
        #expect(scenario.week().hours.actual.content == nil)
        try scenario.tap("Shifts", for: .work)
        #expect(scenario.week().hours.actual == .known("3"))
        #expect(scenario.chosen(for: .work) == ["Shifts"])
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-tv8s] another role replaces the first one`() throws {
        try scenario.tap(Scenario.work, for: .vacation)
        #expect(scenario.chosen(for: .vacation) == [Scenario.work, Scenario.vacation])
        #expect(scenario.chosen(for: .work).isEmpty)
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-yhsf] a second tap takes the role away`() throws {
        try scenario.tap(Scenario.work, for: .work)
        #expect(scenario.settings.assignedCalendars.count == 2)
        for role in CalendarRole.allCases {
            #expect(!scenario.chosen(for: role).contains(Scenario.work))
        }
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-c4h4] several calendars can hold the work`() throws {
        scenario.calendars.append("Side project")
        scenario.add("Project", on: Day(12, 10, 2_026), at(9)..<at(12))
        scenario.add("Draft", on: Day(13, 10, 2_026), at(9)..<at(11), in: "Side project")
        try scenario.tap("Side project", for: .work)
        #expect(scenario.week().hours.actual == .known("5"))
        #expect(scenario.chosen(for: .work) == ["Office", "Side project"])
        #expect(scenario.sentences.first == "Work is in [Office and Side project]")
    }

    @Test
    mutating func `[SR-a8ccaacbc4eb/AK-rc7r] a missing calendar gives its role back`() throws {
        scenario.calendars.append("Side project")
        scenario.add("Draft", on: Day(13, 10, 2_026), at(9)..<at(11), in: "Side project")
        try scenario.tap("Side project", for: .work)
        scenario.removeCalendar(Scenario.work)
        #expect(scenario.week().hours.actual.content == nil)
        let missing = try #require(scenario.calendars(for: .work).choices.content?.first)
        #expect(missing.title == "Office" && missing.id == nil && missing.state == .chosen)
        #expect(missing.spoken == "Office, missing")
        try scenario.apply(missing.change)
        #expect(scenario.week().hours.actual == .known("2"))
        #expect(scenario.chosen(for: .work) == ["Side project"])
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-pb5f] a calendar with a new name is not chosen`() {
        scenario.removeCalendar(Scenario.work)
        scenario.calendars.append("Office 2027")
        let choices = scenario.calendars(for: .work).choices.content ?? []
        #expect(choices.first?.title == "Office" && choices.first?.evidence?.text == "missing")
        #expect(choices.first { $0.title == "Office 2027" }?.state == .open)
    }

    @Test
    mutating func `another calendar takes the place of a missing one at once`() throws {
        scenario.removeCalendar(Scenario.vacation)
        scenario.calendars.append("Time off")
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today, in: "Time off")
        try scenario.tap("Time off", for: .vacation)
        #expect(scenario.chosen(for: .vacation) == ["Time off"])
        #expect(scenario.facts.cause == nil && scenario.chosen(for: .work) == ["Office"])
    }

    @Test
    mutating func `several missing calendars stand first in the order of the alphabet`() {
        scenario.assign(.work, to: "Projects")
        scenario.assign(.work, to: "Archive")
        scenario.assign(.holidays, to: "Bank holidays")
        let titles = scenario.calendars(for: .work).choices.content?.map(\.title)
        #expect(titles == ["Archive", "Projects", "Holidays", "Office", "Vacation"])
        #expect(scenario.chosen(for: .work) == ["Archive", "Projects", "Office"])
    }
}
