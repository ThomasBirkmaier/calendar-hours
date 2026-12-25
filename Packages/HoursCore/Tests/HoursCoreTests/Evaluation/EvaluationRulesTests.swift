import HoursCore
import Testing

@Suite("The settings become the rules of the evaluation")
struct EvaluationRulesTests {
    @Test
    func `the calendars of this device get their roles`() {
        let expected: [CalendarID: CalendarRole] = [
            Scenario.work: .work,
            Scenario.vacation: .vacation,
            Scenario.holidays: .holidays,
        ]
        #expect(Scenario().rules.roles == expected)
    }

    @Test
    func `each start month gets its target, and the time before the first one has it as well`()
        throws
    {
        var scenario = Scenario()
        #expect(scenario.rules.targets.target(on: .monday) == nil)
        try scenario.setTarget(40, from: .january2027)
        try scenario.setTarget(32, from: .april2027)
        #expect(scenario.rules.targets.target(on: .monday) == .hours(40))
        #expect(scenario.rules.targets.target(on: Month.april2027.first) == .hours(32))
        #expect(scenario.rules.targets.target(on: .newYearsEve) == .hours(40))
    }
}
