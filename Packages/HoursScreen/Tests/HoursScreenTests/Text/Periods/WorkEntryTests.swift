import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Where the word for the work stands beside the other calendars.
struct WorkEntryTests {
    private static let training = CalendarID("Training")

    private var scenario = Scenario()

    /// Returns the word on the home screen once something has been tapped and everything rests.
    private func entry(after taps: Place.Open...) -> WorkEntry? {
        scenario.home(after: taps.map(Step.tap)).figures?.others?.work
    }

    /// Returns the figures soon after the last of some taps, before everything rests, and then.
    private func figures(after taps: [Place.Open]) throws -> (onWay: HomeFigures, rest: HomeFigures)
    {
        var screen = Screen.on(scenario.today)
        for tap in taps.dropLast() { screen.take(.tap(tap), at: start - 9) }
        try screen.take(.tap(#require(taps.last)), at: start)
        let onWay = try #require(scenario.home(on: screen, at: start + 0.1).figures)
        return (onWay, try #require(scenario.home(on: screen, at: start + 9).figures))
    }

    @Test(
        arguments: [
            (.hours(.week), nil), (.hours(.month), .closed), (.hours(.year), .closed),
            (.work(.month), .open), (.work(.year), .open), (.other(training, .week), nil),
            (.other(training, .month), .closed), (.other(training, .year), .closed),
            (.others(.month), nil), (.attendance(.month), nil), (.remaining, nil),
            (.settings(nil), nil),
        ] as [(Place.Open, SpokenHome.Element.Disclosure?)]
    )
    mutating func `it is there while the hours of a month or a year are open, and open or not`(
        open: Place.Open,
        state: SpokenHome.Element.Disclosure?,
    ) {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        #expect(entry(after: open).map(SpokenHome.Element.init)?.disclosure == state)
        #expect(entry() == nil)
    }

    @Test
    func `it says the period only to VoiceOver, because the hours stand above it`() {
        let (month, year) = (entry(after: .hours(.month)), entry(after: .work(.year)))
        #expect(month?.text == "Work" && month?.spoken == "Work, October")
        #expect(year?.text == "Work" && year?.spoken == "Work, 2026")
        #expect(month?.step == .tap(.work(.month)) && year?.step == .tap(.work(.year)))
    }

    @Test(arguments: [756.0, 1_120])
    mutating func `a wide window never has it`(width: Double) {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        for open in [Place.Open.hours(.month), .work(.month), .other(Self.training, .year)] {
            let figures = scenario.figures(in: width, after: [.tap(open)])
            #expect(figures?.others?.all.count == 1 && figures?.others?.work == nil)
            #expect(figures?.coveredOthers == nil && figures?.opened == nil)
        }
    }

    @Test
    mutating func `it stays while a month is read and while only days off are uncertain`() {
        let month = Step.tap(.hours(.month))
        let unread = scenario.home(after: [month, .move(300)]).figures
        #expect(unread?.month.hours.actual == .waiting && unread?.others?.work != nil)
        scenario.removeCalendar(Scenario.vacation)
        #expect(entry(after: .hours(.month)) != nil)
    }

    @Test(
        arguments: [
            [.hours(.month)], [.work(.month)], [.other(training, .month)],
        ] as [[Place.Open]]
    )
    mutating func `what is open stays so in the line while the settings come over it`(
        opened: [Place.Open]
    ) throws {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let (onWay, rest) = try figures(after: opened + [.settings(nil)])
        let covered = try #require(onWay.coveredOthers)
        #expect(covered == scenario.others(after: .tap(opened[0])))
        #expect(rest.others == nil && rest.coveredOthers == nil)
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `without other calendars it is known until its month or year has closed`(
        unit: Period.Unit
    ) throws {
        let entry = entry(after: .hours(unit))
        for last in [Place.Open.hours(unit), .hours(.week), .settings(nil)] {
            let (onWay, rest) = try figures(after: [.hours(unit), last])
            #expect(onWay.others == nil && onWay.coveredOthers?.work == entry)
            #expect(rest.others == nil && rest.coveredOthers == nil)
        }
        #expect(scenario.home(after: []).figures?.coveredOthers == nil)
    }

    @Test(arguments: [(.month, .year), (.year, .month)] as [(Period.Unit, Period.Unit)])
    func `the line that closes keeps the name of its period below a rate of the other length`(
        closes: Period.Unit,
        opens: Period.Unit,
    ) {
        var screen = scenario.screen(.hours(closes))
        screen.take(.tap(.attendance(opens)), at: start + 9)
        // Then the line has faded.
        for time in [0, 0.02, 0.05, 0.1] {
            let line = scenario.home(on: screen, at: start + 9 + time).figures?.coveredOthers
            #expect(line?.work == entry(after: .hours(closes)))
        }
    }

    @Test
    func `a menu of the calendars does not know it`() {
        let figures = scenario.figures(in: 440, after: [.tap(.hours(.month))])
        #expect(figures?.others?.work != nil && figures?.allOthers.isEmpty == true)
    }

    @Test
    func `the line of it is there as long as a month or a year is open`() {
        #expect(
            [nil, .hours(.week), .others(.week)].allSatisfy { Pose.resting($0).periodOpen == 0 }
        )
        let opens = [Place.Open.hours(.month), .work(.year), .other(Self.training, .month)]
        #expect(opens.allSatisfy { Pose.resting($0).periodOpen == 1 })
        var screen = scenario.screen(.work(.month))
        let opening = screen.pose(at: start + 0.1).periodOpen
        #expect(opening > 0.1 && opening < 0.9)
        // From the month to its year it does not go.
        screen.take(.frame(.year), at: start + 9)
        let ways = (0...10).map { screen.pose(at: start + 9 + Double($0) / 20).periodOpen }
        #expect(ways.allSatisfy { abs($0 - 1) < 1e-6 })
    }
}
