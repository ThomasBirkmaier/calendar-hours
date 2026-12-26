import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripValueTests {
    @Test
    func `the strip is named after the periods that it frames`() {
        var screen = Screen.on()
        #expect(screen.strip.name == "Week")
        screen.take(.tap(.attendance(.month)), at: start)
        #expect(screen.strip.name == "Month")
        screen.take(.tap(.settings(nil)), at: start)
        #expect(screen.strip.name == "Year")
    }

    @Test
    func `the steps are named after what the strip frames`() {
        var screen = Screen.on()
        #expect(
            [screen.strip.previousName, screen.strip.nextName] == ["Previous Week", "Next Week"]
        )
        screen.take(.tap(.hours(.month)), at: start)
        #expect(screen.strip.previousName == "Previous Month")
        screen.take(.tap(.hours(.year)), at: start)
        #expect(screen.strip.nextName == "Next Year")
    }

    @Test
    func `the value is where the strip goes, not where it is on its way`() {
        var screen = Screen.on()
        screen.take(.move(1), at: start)
        #expect(screen.period(.week, at: start).days.contains(screen.today))
        #expect(screen.strip.value == "Week 43, 19 to 25 October")
        screen.take(.move(1), at: start + 0.01)
        #expect(screen.strip.value == "Week 44, 26 October to 1 November")
    }

    @Test
    func `the value follows a finger`() {
        var screen = Screen.on()
        let width = screen.scale(at: start).width
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(-2 * width), at: start)
        #expect(screen.strip.value == "Week 40, 28 September to 4 October")
    }

    @Test
    func `the value has the figures that a pointer reads on the strip`() {
        var scenario = Scenario()
        let monday = Day(12, 10, 2_026)
        scenario.addOrdinaryDays(monday...monday)
        scenario.calendars.append("Training")
        scenario.add("Run", on: monday, at(18)..<at(19, 30), in: "Training")
        var screen = Screen.on(scenario.today)
        let value = { StripValue(screen.place, scenario.facts, .british) }
        let week = "This week, 12 to 18 October"
        #expect(value().valueWithFigures == "\(week): actual 8.5 hours, 0 percent on site")
        screen.take(.tap(.other(CalendarID("Training"), .week)), at: start)
        #expect(value().valueWithFigures == "Training, \(week): 1.5 hours")
        #expect(value().value == week)
        scenario.calendars.append("Training@Club")
        #expect(value().valueWithFigures == "Training, Cloud, \(week): 1.5 hours")
        screen.take(.back, at: start)
        screen.take(.visit(week: Weeks.number(of: Day(1, 1, 2_050))), at: start)
        #expect(value().valueWithFigures == "Week 52, 27 December to 2 January")
    }
}
