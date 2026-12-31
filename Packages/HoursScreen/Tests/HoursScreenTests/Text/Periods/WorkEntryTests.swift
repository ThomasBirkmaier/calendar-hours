import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Where the work stands beside the other calendars.
struct WorkEntryTests {
    private static let training = CalendarID("Training")

    private var scenario = Scenario()

    /// Returns the hours of the work beside the calendars once something has been tapped and
    /// everything rests.
    private func entry(after taps: Place.Open...) -> OtherCalendarFigure? {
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
            (nil, [false]), (.hours(.week), []), (.hours(.month), [false]),
            (.hours(.year), [false]),
            (.work(.week), [true]), (.work(.month), [true]), (.work(.year), [true]),
            (.other(training, .week), [false]), (.others(.month), [false]),
            (.attendance(.month), []),
            (.remaining, [false]), (.settings(nil), []),
        ] as [(Place.Open?, [Bool])]
    )
    mutating func `it is known wherever the calendars stand, and open or not`(
        open: Place.Open?,
        isOpen: [Bool],
    ) {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let work = scenario.home(after: [open.map(Step.tap)]).figures?.others?.work
        let entries = [work].compactMap(\.self)
        #expect(entries.map(\.isOpen) == isOpen && entries.map(\.isMarked) == isOpen)
    }

    @Test
    mutating func `it has the actual hours of the period`() {
        scenario.add("Focus", on: scenario.today, at(8)..<at(12))
        let (month, year) = (entry(after: .hours(.month)), entry(after: .work(.year)))
        #expect(month?.name == "Work" && month?.spoken == "Work, October: 4 hours")
        #expect(month?.hours == .known("4") && month?.hoursNumber == 4)
        #expect(year?.spoken == "Work, 2026: 4 hours")
        #expect(month?.step == .tap(.work(.month)) && year?.step == .tap(.work(.year)))
    }

    @Test
    func `without other calendars nothing leads to it in a week at rest, but its titles stay`() {
        #expect(entry() == nil && scenario.others(after: nil) == nil)
        let week = scenario.others(after: .tap(.hours(.month)), .tap(.work(.month)), .frame(.week))
        #expect(week?.opened?.id == .work && week?.step == .tap(.work(.week)))
        #expect(week?.closing?.tap == .step(.close))
    }

    @Test(arguments: [756.0, 1_120])
    mutating func `a wide window never has it`(width: Double) {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        for open in [Place.Open.hours(.month), .work(.month), .other(Self.training, .year)] {
            let figures = scenario.figures(in: width, after: [.tap(open)])
            #expect(figures?.others?.all.count == 1 && figures?.others?.work == nil)
            #expect(figures?.others?.step == nil && figures?.others?.closing == nil)
            #expect(figures?.coveredOthers == nil && figures?.opened == nil)
        }
    }

    @Test
    mutating func `it stays while a month is read and while only days off are uncertain`() {
        let month = Step.tap(.hours(.month))
        let unread = scenario.home(after: [month, .move(300)]).figures
        #expect(unread?.month.hours.actual == .waiting && unread?.others?.work?.hours == .waiting)
        scenario.removeCalendar(Scenario.vacation)
        #expect(entry(after: .hours(.month)) != nil)
    }

    @Test(
        arguments: [
            [.hours(.month)], [.work(.month)], [.other(training, .month)], [.others(.month)],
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

    @Test
    func `without other calendars its titles of a week are known until they have closed`() throws {
        let (onWay, rest) = try figures(after: [.work(.week), .hours(.week)])
        #expect(onWay.others == nil && onWay.coveredOthers?.opened?.id == .work)
        #expect(rest.others == nil && rest.coveredOthers == nil)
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
