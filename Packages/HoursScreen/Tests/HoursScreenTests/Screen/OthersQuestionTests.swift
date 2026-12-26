import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the screen follows calendars that are left out on another device.
struct OthersQuestionTests {
    private static let garden = CalendarID("Garden")
    private static let question = Place.Question.others

    private var scenario = Scenario.withNineOthers

    /// Returns a screen on which some things have been tapped, at rest.
    private func screen(after taps: Place.Open...) -> Screen {
        var screen = Screen.on(scenario.today)
        for tap in taps { screen.take(.tap(tap), at: start - 9) }
        return screen
    }

    private mutating func leaveOutAll() {
        for (name, _) in Scenario.nine { scenario.leaveOut(name) }
    }

    /// Returns what the app knows while a year is on show.
    private func facts(showing year: Int) -> Facts {
        let period = Period(.year, containing: Day(1, 1, year))
        let snapshot = Snapshot(
            of: period.daysToRead(today: scenario.today),
            clock: scenario.clock,
            at: scenario.time,
            in: scenario.store,
        )
        let reading = Reading(snapshot, settings: scenario.settings)
        return Facts(reading, by: scenario.settings, at: scenario.moment)
    }

    @Test(arguments: [true, false])
    mutating func `the titles close, and the list stays without the calendar`(isFromList: Bool) {
        let titles = Place.Open.other(Self.garden, .week)
        var screen = isFromList ? screen(after: .others(.week), titles) : screen(after: titles)
        scenario.leaveOut("Garden")
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == (isFromList ? .others(.week) : nil))
        let all = scenario.home(on: screen, at: screen.restsFrom(at: start)).figures?.others?.all
        #expect(all?.count == 8)
    }

    @Test(
        arguments: [(.week, nil), (.month, .hours(.month)), (.year, .hours(.year))]
            as [(Period.Unit, Place.Open?)]
    )
    mutating func `the list closes once all are left out, whatever cannot be`(
        unit: Period.Unit,
        open: Place.Open?,
    ) {
        // Birthdays are never offered, and nobody wants an empty list because of them.
        scenario.calendars.append("Birthdays")
        scenario.addAllDay("Birthday", on: scenario.today...scenario.today, in: "Birthdays")
        var screen = screen(after: .others(unit))
        leaveOutAll()
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == open)
        // Where nothing is left out, it stays as it was.
        scenario = Scenario()
        scenario.calendars.append("Birthdays")
        screen.take(.tap(.others(unit)), at: start)
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .others(unit))
    }

    @Test(arguments: [.others(.year), .other(CalendarID("Training"), .year)] as [Place.Open])
    mutating func `what is open stays in years without an hour, whatever is left out`(
        open: Place.Open
    ) {
        // The years around today are read, and those around the one on show.
        scenario = Scenario()
        scenario.addOther("Garden", 18..<20, on: scenario.today)
        scenario.addOther("Training", 18..<20, on: Day(14, 6, 2_023))
        scenario.leaveOut("Garden")
        var screen = screen(after: open)
        for year in 2_023...2_026 {
            screen.follow(facts(showing: year), at: start)
            #expect(screen.place.open == open)
        }
    }

    @Test
    mutating func `titles stay while their calendar has only full days, whatever is left out`() {
        scenario = Scenario()
        scenario.calendars += ["Garden", "Training"]
        scenario.addAllDay("Camp", on: scenario.today...scenario.today, in: "Training")
        scenario.leaveOut("Garden")
        let titles = Place.Open.other(CalendarID("Training"), .year)
        var screen = screen(after: titles)
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == titles)
    }

    @Test
    mutating func `the question stays while there is one to ask for`() {
        var screen = screen(after: .settings(Self.question))
        scenario.leaveOut("Garden")
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .settings(Self.question))
        let page = scenario.home(on: screen, at: screen.restsFrom(at: start)).settings
        #expect(page?.sentences.last?.written == "[8 of 9] other calendars shown")
        #expect(page?.question != nil && scenario.others(.leftOut) == ["Garden"])
        leaveOutAll()
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .settings(Self.question))
    }

    @Test(arguments: [false, true])
    mutating func `it closes with the last one, and the settings stay`(isBeside: Bool) {
        scenario = Scenario()
        scenario.addOther("Garden", 18..<19, on: scenario.today)
        var screen = Screen.on(scenario.today)
        if isBeside { screen.adapt(to: .window(1_120), at: start - 9) }
        for target in [nil, Self.question] {
            screen.take(.tap(.settings(target)), at: start - 9)
        }
        let open = { (screen: Screen) in
            isBeside ? screen.place.beside : screen.place.open
        }
        screen.follow(scenario.unread, at: start)
        screen.follow(scenario.facts, at: start)
        #expect(open(screen) == .settings(Self.question))
        scenario.assign(.work, to: "Garden")
        #expect(scenario.sentenceOfOthers(asking: Self.question) == nil)
        screen.follow(scenario.facts, at: start)
        #expect(open(screen) == .settings(nil))
        // Another question has nothing to do with it.
        screen.take(.tap(.settings(.targets)), at: start)
        screen.follow(scenario.facts, at: start)
        #expect(open(screen) == .settings(.targets))
    }

    @Test
    mutating func `a tap in the settings counts before the next reading is there`() throws {
        let last = scenario.facts
        try scenario.tapOthers("Garden")
        let page = SettingsPage(scenario.shown, .others, last, .british)
        #expect(page.sentences.last?.written == "[8 of 9] other calendars shown")
        let rows = CalendarsPage(ofOthers: scenario.settings, last, .british).choices.content
        #expect(rows?.filter { $0.state == .leftOut }.map(\.name) == ["Garden"])
    }

    @Test
    mutating func `a tap in the settings shows at once and changes no week of work`() throws {
        let work = scenario.week()
        try scenario.tapOthers("Leisure", "Garden")
        #expect(scenario.week() == work)
        let row = scenario.otherChoices.content?.first
        #expect(row?.state == .leftOut)
        #expect(row?.change.firstDay(in: scenario.settings, scenario.facts, at: start) == nil)
    }
}
