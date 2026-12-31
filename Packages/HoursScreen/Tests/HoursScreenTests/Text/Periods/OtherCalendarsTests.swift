import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct OtherCalendarsTests {
    private var scenario = Scenario()
    private let training = CalendarID("Training")

    init() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    @Test(
        arguments: [
            (nil, .week), (.remaining, .week), (.hours(.month), .month),
            (.others(.month), .month), (.other(CalendarID("Training"), .year), .year),
        ] as [(Place.Open?, Period.Unit)]
    )
    func `the hours are those of the period that is on show`(
        open: Place.Open?,
        unit: Period.Unit,
    ) throws {
        let steps = open.map { [Step.tap($0)] } ?? []
        let others = try #require(scenario.home(after: steps).figures?.others)
        let names = [Period.Unit.week: "This week", .month: "October", .year: "2026"]
        #expect(others.name.title == names[unit])
        #expect(others.all.map(\.step) == [.tap(.other(training, unit))])
    }

    @Test
    func `a line is measured with hours that are as wide as they become`() {
        let units: [Place.Open] = [.others(.week), .others(.month), .others(.year)]
        let widest = units.map { scenario.others(after: .tap($0))?.widestHours }
        #expect(widest == ["8.8", "88.8", "888.8"])
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-c65c] only VoiceOver tells namesakes from each other`() {
        let month = Step.tap(.hours(.month))
        scenario.addOther("Diary@Home", 8..<14, on: scenario.today)
        scenario.addOther("Diary@Club", 8..<9, on: scenario.today)
        let all = { (scenario: Scenario) in scenario.others(after: month)?.all }
        #expect(
            all(scenario)?.map(\.spoken) == [
                "Diary, Home, October: 6 hours", "Training, October: 2 hours",
                "Diary, Club, October: 1 hour",
            ]
        )
        #expect(all(scenario)?.map(\.name) == ["Diary", "Training", "Diary"])
        // One that is left out or has a role is no other calendar, so nothing is mixed up.
        scenario.leaveOut("Diary@Club")
        #expect(all(scenario)?.first?.spoken == "Diary, October: 6 hours")
        scenario.assign(.work, to: "Diary@Club")
        #expect(all(scenario)?.first?.spoken == "Diary, October: 6 hours")
        #expect(scenario.unread.namesakes.isEmpty)
    }

    @Test(arguments: [(Period.Unit.week, "88.8"), (.month, "888.8"), (.year, "8,888.8")])
    mutating func `the open calendar is measured with one digit more`(
        unit: Period.Unit,
        widest: String,
    ) throws {
        scenario.addOther("Choir", 18..<21, on: scenario.today)
        let others = try #require(scenario.others(after: .tap(.other(training, unit))))
        let room = Dictionary(
            uniqueKeysWithValues: others.all.map { ($0.name, others.widestHours(of: $0)) }
        )
        #expect(room == ["Training": widest, "Choir": others.widestHours])
    }

    @Test
    func `an open calendar stays on show in a year without its events`() throws {
        let open = Step.tap(.other(training, .week))
        let next = Step.visit(week: Weeks.number(of: Day(14, 10, 2_027)))
        #expect(scenario.others(after: next) == nil)
        let others = try #require(scenario.others(after: open, next))
        #expect(others.all.map(\.name) == ["Training"] && others.all.map(\.hours) == [.nothing])
        // The list that takes the place of its titles marks it there as well.
        let list = scenario.others(after: open, next, .tap(.others(.week)))
        #expect(list?.all.map(\.isMarked) == [true])
    }

    @Test
    mutating func `where nobody turns pages, there is only the first one`() {
        scenario.addOther("Choir", 18..<19, on: scenario.today)
        let others = scenario.others(after: .tap(.others(.week)))
        #expect(others?.page { _ in true } == others?.lines.first)
        #expect(others?.page { $0.figures.count == 1 } == others?.lines.last)
    }

    @Test(
        arguments: [
            ([.hours(.week)], .week), ([.hours(.month), .attendance(.month)], .week),
            ([.hours(.month), .settings(nil)], .month), ([.others(.year), .settings(nil)], .year),
            ([.hours(.week), .settings(nil)], nil),
        ] as [([Place.Open], Period.Unit?)]
    )
    func `what is covered is known as long as something comes or goes`(
        taps: [Place.Open],
        unit: Period.Unit?,
    ) throws {
        var screen = Screen.on(scenario.today)
        for tap in taps.dropLast() { screen.take(.tap(tap), at: start - 9) }
        try screen.take(.tap(#require(taps.last)), at: start)
        let onWay = scenario.home(on: screen, at: start + 0.1).figures
        #expect(onWay?.others == nil && onWay?.coveredOthers?.name.period.unit == unit)
        #expect(onWay?.coveredOthers?.all.map(\.id) == unit.map { _ in [.calendar(training)] })
        let rest = scenario.home(on: screen, at: start + 9).figures
        #expect(rest?.others == nil && rest?.coveredOthers == nil)
    }

    @Test(
        arguments: [
            [.others(.week)], [.other(CalendarID("Training"), .week)],
            [.others(.month), .other(CalendarID("Training"), .month)],
        ] as [[Place.Open]]
    )
    mutating func `they are the same while the settings come above them`(taps: [Place.Open]) {
        scenario.addOther("Choir", 18..<21, on: scenario.today)
        var screen = Screen.on(scenario.today)
        for tap in taps { screen.take(.tap(tap), at: start - 9) }
        let before = scenario.home(on: screen, at: start).figures?.others
        screen.take(.tap(.settings(nil)), at: start)
        let covered = scenario.home(on: screen, at: start + 0.1).figures?.coveredOthers
        #expect(covered != nil && covered == before)
    }

    @Test
    mutating func `a calendar without a name has the same words wherever it stands`() {
        scenario.addOther("", 8..<10, on: scenario.today)
        #expect(scenario.others()?.all.map(\.name) == ["No name", "Training"])
        #expect(scenario.other("", in: .week)?.name == .known("No name"))
        let offered = scenario.calendars(for: .work).choices.content?.map(\.name)
        #expect(offered?.contains("No name") == true && offered?.contains("") == false)
    }

    @Test
    func `before the first reading no calendar is named`() {
        let unread = scenario.unread
        let shown = scenario.shown
        #expect(HomePage(.on(), at: start, shown, unread, .british).figures?.others == nil)
    }
}
