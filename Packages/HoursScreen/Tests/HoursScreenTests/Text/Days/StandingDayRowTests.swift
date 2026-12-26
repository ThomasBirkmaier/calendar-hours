import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the days of the week say in a window in which they always stand.
struct StandingDayRowTests {
    private static let training = Step.tap(.other(CalendarID("Training"), .week))

    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.addOrdinaryDays(monday...monday)
        scenario.calendars.append("Training")
        scenario.add("Run", on: monday, at(18)..<at(19, 30), in: "Training")
        scenario.add("Ride", on: monday.advanced(by: 5), at(9)..<at(12), in: "Training")
    }

    /// Returns the days in a window of a width once some steps are done.
    private func days(_ width: Double, after steps: Step...) -> [DayRow] {
        scenario.rows(in: .window(width), after: steps)
    }

    @Test(arguments: [760, 1_120.0])
    func `they tell of the calendar on the strip, with a row for its Saturday`(width: Double) {
        let days = days(width, after: Self.training)
        #expect(days.map(\.weekday) == ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"])
        #expect(days.map(\.text) == ["1.5", "–", "–", "–", "–", "3"])
        #expect(days.allSatisfy { $0.kind == nil && $0.dayOff == nil && $0.noEvents == nil })
        #expect(
            days[0].spoken
                == "Monday, 12 October: Training, 1.5 hours, Run from 18:00 to 19:30"
        )
        #expect(days[1].spoken == "Tuesday, 13 October: Training, no events")
        #expect(self.days(width).map(\.text) == ["8.5", "–", "–", "–", "–"])
    }

    @Test
    func `in the column they stay those of the work`() {
        #expect(days(440, after: Self.training).map(\.text) == ["8.5", "–", "–", "–", "–"])
    }

    @Test
    func `the space bar goes through the events of a day`() {
        let days = days(1_120)
        #expect(days[0].step == .nextEvent(last: DayEvent(day: monday, position: 1)))
        #expect(days[1].step == .day(monday.advanced(by: 1)))
        #expect(self.days(440)[0].step == .day(monday))
    }

    @Test
    func `a key means what it does in the column as soon as the window is one`() {
        var screen = Screen.on(scenario.today)
        screen.adapt(to: .window(1_120), at: start - 9)
        screen.adapt(to: .window(440), at: start)
        let state = OpenState(of: screen, at: start + 0.1, scenario.facts)
        let week = Period(.week, containing: monday)
        let days = DayRow.all(in: week, state, scenario.facts, .british).content
        #expect(state.standingDays != nil)
        #expect(days?.first?.step == .day(monday))
    }

    @Test
    mutating func `without a calendar for the work they have a dash and say what is missing`() {
        scenario.removeCalendar(Scenario.work)
        let days = days(1_120)
        #expect(days.map(\.text) == ["–", "–", "–", "–", "–"])
        #expect(days[0].spoken == "Monday, 12 October: Work calendar missing: Office")
        #expect(self.days(1_120, after: Self.training).map(\.text).first == "1.5")
        #expect(self.days(440).isEmpty)
    }

    @Test
    func `a week that has not been read has none, whoever stands there`() {
        let far = Step.visit(week: Weeks.number(of: Day(1, 1, 2_050)))
        #expect(days(1_120, after: far).isEmpty && days(1_120, after: Self.training, far).isEmpty)
    }

    @Test
    func `they are not there before the first reading`() {
        var screen = Screen.on(scenario.today)
        screen.adapt(to: .window(1_120), at: start)
        let state = OpenState(of: screen, at: start, scenario.unread)
        let week = Period(.week, containing: monday)
        #expect(DayRow.all(in: week, state, scenario.unread, .british) == .waiting)
    }
}
