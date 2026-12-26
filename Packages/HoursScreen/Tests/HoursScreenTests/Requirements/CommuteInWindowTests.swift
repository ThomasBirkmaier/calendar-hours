import HoursCore
import Testing

@testable import HoursScreen

/// The time with the commute in a wide window, where the days of the week always stand.
struct CommuteInWindowTests {
    private static let training = CalendarID("Training")
    /// Everything that can be open there apart from the hours of a month and of a year.
    private static let opens: [Place.Open?] = [
        nil, .hours(.week), .attendance(.week), .attendance(.month), .attendance(.year),
        .remaining, .other(training, .week), .other(training, .month), .settings(nil),
    ]

    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.add("Project work", on: monday, at(8)..<at(12))
        scenario.add("Train", on: monday, at(7)..<at(8), in: Scenario.commute)
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    /// Returns the hours of the week, the month and the year in a window once the person has opened
    /// something.
    private func hours(
        _ open: Place.Open? = nil,
        in width: Double = 1_120,
        after steps: [Step] = [],
    ) throws -> [HoursFigure] {
        let page = try #require(scenario.figures(in: width, after: steps + [open.map(Step.tap)]))
        return [page.week.hours, page.month.hours, page.year.hours]
    }

    @Test(arguments: [680.0, 1_120])
    func `[SR-ffd7e36d99bb/AK-xkd3] that of the week is there whatever is open`(
        width: Double
    ) throws {
        for open in Self.opens + [.hours(.month), .hours(.year), .others(.month)] {
            let week = try hours(open, in: width)[0]
            #expect(week.text == "4" && week.withCommute == "5 with commute")
            // VoiceOver speaks what is seen, also while something else is open.
            #expect(week.spoken.hasSuffix("actual 4 hours, with the commute 5 hours"))
        }
        // The column of a narrow window has it only below the opened hours.
        #expect(try hours(in: 440).allSatisfy { $0.withCommute == nil })
        #expect(try hours(.hours(.month), in: 440)[0].withCommute == nil)
    }

    @Test(arguments: [680.0, 1_120], [Period.Unit.month, .year])
    mutating func `that of a month or a year is there with their hours only`(
        width: Double,
        unit: Period.Unit,
    ) throws {
        let place = unit == .month ? 1 : 2
        for open in Self.opens {
            for figure in try hours(open, in: width).dropFirst() {
                #expect(figure.withCommute == nil && !figure.spoken.contains("commute"))
            }
        }
        let opened = try hours(.hours(unit), in: width)
        #expect(opened[place].withCommute == "5 with commute")
        #expect(opened[3 - place].withCommute == nil)
        // What only a column has open are these hours in a page and in a sheet.
        for open in [Place.Open.others(unit), .work(unit)] {
            var screen = Screen.on(scenario.today, scenario.settings)
            for step in [Step.tap(.hours(unit)), .tap(open)] { screen.take(step, at: start) }
            screen.adapt(to: .window(width), at: start)
            let page = scenario.home(on: screen, at: screen.restsFrom(at: start)).figures
            let figure = unit == .month ? page?.month.hours : page?.year.hours
            #expect(figure?.withCommute == "5 with commute" && figure?.isOpen == true)
        }
        // A year in a low sheet has it in the place of the target up to today. Both are spoken.
        scenario.setGoal(60)
        try scenario.setTarget(36)
        let spoken = try hours(.hours(unit), in: width)[place].spoken
        #expect(spoken.contains("with the commute 5 hours, target"))
        #expect(spoken.contains("target up to today"))
    }

    @Test
    mutating func `a week without a commute, one that is off and an unknown one have none`() throws
    {
        let next = Step.visit(week: Weeks.number(of: monday) + 1)
        #expect(try hours(after: [next])[0].withCommute == nil)
        scenario.addAllDay("Hiking", on: monday.advanced(by: 7)...monday.advanced(by: 11))
        scenario.addCommute(on: monday.advanced(by: 7))
        #expect(try hours(after: [next])[0].spoken.hasSuffix(": off"))
        // Nobody knows the time in a calendar that is missing.
        scenario.removeCalendar(Scenario.commute)
        #expect(try hours()[0].withCommute == nil)
        #expect(try hours()[0].spoken.hasSuffix(": actual 4 hours"))
    }
}
