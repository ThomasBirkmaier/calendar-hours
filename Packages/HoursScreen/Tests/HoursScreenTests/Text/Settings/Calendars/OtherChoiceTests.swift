import HoursCore
import Testing

@testable import HoursScreen

/// What stands beside each other calendar on 14 October 2026.
struct OtherChoiceTests {
    private var scenario = Scenario.withNineOthers

    private var rows: [CalendarChoice] { scenario.otherChoices.content ?? [] }

    @Test
    mutating func `the rows keep their order, whatever is left out`() throws {
        let names = Scenario.nine.map(\.name)
        #expect(scenario.others(.chosen) == names)
        #expect(
            rows.map(\.evidence?.text)
                == ["373.8", "132", "90", "67.5", "62", "60", "45", "30", "16"]
                .map { "\($0)\u{202F}h" }
        )
        try scenario.tapOthers("Garden", "Boat club", "Repairs")
        #expect(rows.map(\.name) == names)
        #expect(scenario.others(.leftOut) == ["Garden", "Boat club", "Repairs"])
        #expect(rows.allSatisfy { $0.account == nil })
        try scenario.tapOthers("Garden")
        #expect(scenario.others(.leftOut) == ["Boat club", "Repairs"])
    }

    @Test
    mutating func `the role commute ends the choice, and its calendar is in no list`() throws {
        try scenario.tapOthers("Garden")
        try scenario.tap("Garden", for: .commute)
        let named = scenario.others(after: nil)?.all.map(\.name) ?? []
        #expect(named.count == 8 && rows.count == 8)
        #expect(!(named + rows.map(\.name)).contains("Garden"))
        try scenario.tap("Garden", for: .commute)
        #expect(scenario.others(.chosen).contains("Garden") && rows.count == 9)
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-h5rk] VoiceOver speaks the hours, and no tick`() throws {
        try scenario.tapOthers("Garden")
        let garden = try #require(rows.first { $0.name == "Garden" })
        #expect(garden.spoken == "Garden, 45 hours this year" && garden.state != .chosen)
        #expect(garden.id == .device(CalendarID("Garden")))
    }

    @Test
    mutating func `the bars are those of an average week`() throws {
        for monday in [14, 21, 28] {
            scenario.addOther("Choir", 18..<20, on: Day(monday, 9, 2_026))
        }
        scenario.addOther("Choir", 18..<20, on: Day(5, 10, 2_026))
        let work = scenario.calendars(for: .work).choices.content?.first { $0.name == "Choir" }
        let choir = try #require(rows.first { $0.name == "Choir" })
        #expect(choir.week == work?.week && choir.week.count == 7 && choir.week[0] > 0)
        #expect(choir.evidence?.text == "68\u{202F}h")
        // They are still there once it is left out.
        try scenario.tapOthers("Choir")
        #expect(rows.first { $0.name == "Choir" }?.week == choir.week)
        // An event of June says nothing about the last weeks.
        #expect(rows.first?.name == "Leisure" && rows.first?.week.isEmpty == true)
    }

    @Test
    mutating func `calendars without an hour in this year come last and have no bars`() {
        scenario = Scenario()
        scenario.today = Day(6, 1, 2_027)
        scenario.addOther("Study", 18..<20, on: Day(14, 12, 2_026))
        scenario.addOther("Choir", 18..<20, on: Day(14, 12, 2_026))
        scenario.addOther("Garden", 18..<19, on: scenario.today)
        #expect(
            rows.map(\.spoken) == [
                "Garden, 1 hour this year", "Choir, none this year", "Study, none this year",
            ]
        )
        #expect(rows.last?.evidence?.text == "none this year")
        #expect(rows.flatMap(\.week).isEmpty)
        let work = scenario.calendars(for: .work).choices.content?.first { $0.name == "Study" }
        #expect(work?.week.isEmpty == false)
    }

    @Test
    mutating func `one that is left out stays offered when its events are long ago`() throws {
        scenario = Scenario()
        scenario.addOther("Choir", 18..<20, on: Day(4, 3, 2_024))
        #expect(rows.isEmpty)
        scenario.leaveOut("Choir")
        #expect(rows.map(\.spoken) == ["Choir, none this year"])
        #expect(scenario.sentenceOfOthers == "[No] other calendars shown")
        try scenario.tapOthers("Choir")
        #expect(rows.isEmpty)
    }

    @Test
    mutating func `twins go together, and namesakes say their account`() throws {
        scenario = Scenario()
        for (index, name) in ["Diary@Home@1", "Diary@Home@2", "Diary@Club", "Garden"].enumerated() {
            scenario.addOther(name, 8..<(18 - index), on: scenario.today)
        }
        #expect(rows.map(\.account) == ["Home", "Home", "Club", nil])
        #expect(rows.first?.spoken == "Diary, Home, 10 hours this year")
        try scenario.tapOthers("Diary@Home@1")
        #expect(rows.map(\.state) == [.leftOut, .leftOut, .chosen, .chosen])
        #expect(scenario.sentences.last == "[2 of 4] other calendars shown")
        // A calendar with a role is a namesake as well.
        scenario.assign(.work, to: "Garden@Club")
        scenario.addOther("Garden@Club", 8..<9, on: scenario.today)
        #expect(rows.last?.account == "Cloud")
    }

    @Test
    mutating func `a tap changes nothing about a namesake that another device has`() throws {
        scenario = Scenario()
        scenario.addOther("Diary@School", 8..<9, on: scenario.today)
        scenario.leaveOut("Diary@School")
        let choices = scenario.settings.leftOutCalendars
        scenario.removeCalendar("Diary@School")
        // The one with a role is not offered here, but it is a namesake as well.
        for name in ["Diary@Home", "Diary@Club"] {
            scenario.addOther(name, 8..<9, on: scenario.today)
        }
        scenario.assign(.work, to: "Diary@Club")
        try scenario.tapOthers("Diary@Home")
        #expect(scenario.settings.leftOutCalendars.count == 2)
        try scenario.tapOthers("Diary@Home")
        #expect(scenario.settings.leftOutCalendars == choices && choices.count == 1)
    }

    @Test
    mutating func `nothing is offered before the calendars are known`() {
        let page = CalendarsPage(ofOthers: scenario.settings, scenario.unread, .british)
        #expect(page.choices == .waiting && page.note == nil)
        scenario.access = .denied
        #expect(scenario.otherChoices == .withheld(.accessDenied))
    }
}
