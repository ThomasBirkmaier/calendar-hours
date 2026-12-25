import HoursCore
import Testing

@testable import HoursScreen

struct HoursFigureTests {
    private var scenario = Scenario()

    /// The hours of this week.
    private var hours: HoursFigure { scenario.week().hours }

    init() throws {
        try scenario.setTarget(36)
    }

    @Test
    mutating func `the numbers are those of the texts`() {
        scenario.addWork(lasting: at(7, 30), on: [scenario.today])
        #expect(hours.text == "7.5" && hours.target == .known("36") && !hours.isZero)
        let numbers = [hours.actualNumber, hours.targetNumber].compactMap(\.self)
        #expect(numbers.map { ($0 * 100).rounded() } == [750, 3_600])
    }

    @Test
    func `hours that are known can be none`() {
        #expect(hours.text == "0" && hours.actualNumber == 0 && hours.isZero)
    }

    @Test
    mutating func `a few minutes of work are not none`() {
        scenario.addWork(lasting: 20, on: [scenario.today])
        #expect(hours.text == "0.3" && !hours.isZero)
    }

    @Test
    mutating func `a missing calendar for days off leaves hours that are none`() {
        scenario.removeCalendar(Scenario.vacation)
        #expect(hours.text == "0" && hours.behindActual == "h" && hours.isZero)
        #expect(hours.targetNumber == nil)
    }

    @Test
    mutating func `days off that are not certain do not make a week off`() {
        let monday = Day(12, 10, 2_026)
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        #expect(hours.text == "Off" && hours.isZero && hours.actualNumber == 0)
        #expect(hours.targetNumber == nil)
        scenario.removeCalendar(Scenario.holidays)
        #expect(hours.text == "0" && hours.behindActual == "h")
    }

    @Test
    mutating func `hours that a cause withholds are a dash, and those on their way nothing`() {
        let unread = WeekPage(of: scenario.today, .nothing, scenario.unread, .british).hours
        scenario.removeCalendar(Scenario.work)
        #expect([unread.text, hours.text] == [nil, "–"])
        for unknown in [unread, hours] {
            #expect(unknown.actualNumber == nil && unknown.targetNumber == nil && !unknown.isZero)
            #expect(unknown.behindActual == nil)
        }
    }
}
