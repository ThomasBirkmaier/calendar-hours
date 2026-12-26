import HoursCore
import Testing

@testable import HoursScreen

/// What the settings say about nine other calendars, and when they say it.
struct OthersSentenceTests {
    private var scenario = Scenario.withNineOthers

    /// Leaves all other calendars out but some.
    private mutating func leaveOutAll(but shown: [String]) {
        for (name, _) in Scenario.nine where !shown.contains(name) { scenario.leaveOut(name) }
    }

    @Test(arguments: [
        ([String](), "[All] other calendars shown"),
        (["Garden", "Boat club", "Repairs"], "[6 of 9] other calendars shown"),
        (Scenario.nine.map(\.name).filter { $0 != "Leisure" }, "[1 of 9] other calendars shown"),
        (Scenario.nine.map(\.name), "[No] other calendars shown"),
    ])
    mutating func `it counts the ticks and the rows`(leftOut: [String], sentence: String) throws {
        for calendar in leftOut { try scenario.tapOthers(calendar) }
        #expect(scenario.sentences.last == sentence)
        let word = try #require(scenario.settingsPage.sentences.last?.words.first)
        #expect(word.spoken == sentence.filter { !"[]".contains($0) })
        #expect(word.step == .tap(.settings(.others)) && !word.isMissing)
        #expect(word.isQuiet == (word.text == "No"))
    }

    @Test
    mutating func `it is the last one with and without days on site`() {
        #expect(scenario.settingsPage.sentences.suffix(2).map(\.id) == [.goal, .others])
        scenario.select("Commute", in: .commute, isSelected: false)
        #expect(scenario.settingsPage.sentences.suffix(2).map(\.id) == [.targets, .others])
    }

    @Test
    mutating func `calendars that come, go or get another name are counted`() {
        for calendar in ["Garden", "Boat club", "Repairs"] { scenario.leaveOut(calendar) }
        var more = scenario
        more.addOther("Pottery", 18..<19, on: scenario.today)
        #expect(more.sentences.last == "[7 of 10] other calendars shown")
        scenario.removeCalendar("Garden")
        #expect(scenario.sentences.last == "[6 of 8] other calendars shown")
        #expect(
            scenario.settingsPage.sentences.allSatisfy { !$0.words.contains(where: \.isMissing) }
        )
        var renamed = scenario
        renamed.addOther("Allotment", 18..<19, on: scenario.today)
        #expect(renamed.sentences.last == "[7 of 9] other calendars shown")
        scenario.addOther("Garden", 18..<19, on: scenario.today)
        #expect(scenario.sentences.last == "[6 of 9] other calendars shown")
    }

    @Test
    mutating func `a role ends the choice`() throws {
        for calendar in ["Garden", "Boat club", "Repairs"] { scenario.leaveOut(calendar) }
        // It is offered like any calendar without a role.
        try scenario.tap("Garden", for: .work)
        #expect(scenario.sentences.last == "[6 of 8] other calendars shown")
        try scenario.tap("Garden", for: .work)
        #expect(scenario.sentences.last == "[7 of 9] other calendars shown")
    }

    @Test
    mutating func `a single calendar is offered only once it is left out`() throws {
        scenario = Scenario()
        #expect(scenario.sentenceOfOthers == nil)
        #expect(scenario.settingsPage(asking: .others).question == nil)
        scenario.addOther("Garden", 18..<19, on: scenario.today)
        #expect(scenario.sentenceOfOthers == nil)
        try scenario.tapOthers("Garden")
        #expect(scenario.sentenceOfOthers == "[No] other calendars shown")
        // Ticked again it stays as long as its own question is open.
        try scenario.tapOthers("Garden")
        #expect(scenario.sentenceOfOthers(asking: .others) == "[All] other calendars shown")
        #expect(scenario.settingsPage(asking: .others).question != nil)
        #expect(scenario.sentenceOfOthers(asking: .targets) == nil)
    }

    @Test
    mutating func `before the calendars are read it does not count`() {
        let unread = { (scenario: Scenario, question: Place.Question?) in
            SettingsPage(scenario.shown, question, scenario.unread, .british)
        }
        #expect(unread(scenario, nil).sentences.last?.id == .goal)
        #expect(unread(scenario, .others).sentences.last?.written == "[All] other calendars shown")
        // A role goes before the choice, also when both have arrived.
        var other = scenario
        other.assign(.work, to: "Garden")
        scenario.leaveOut("Garden")
        scenario.settings = scenario.settings.merged(with: other.settings)
        #expect(!scenario.settings.leftOutCalendars.isEmpty)
        #expect(unread(scenario, nil).sentences.last?.id == .goal)
        scenario.leaveOut("Choir")
        #expect(unread(scenario, nil).sentences.last?.written == "[Some] other calendars shown")
        guard case .calendars(let page) = unread(scenario, .others).question else {
            Issue.record("The question is not open.")
            return
        }
        #expect(page.choices == .waiting && page.note == nil)
    }
}
