import HoursCore
import Testing

@Suite("Leave out other calendars")
struct LeaveOutTests {
    private var scenario = Scenario()

    private var week: ShownFigures {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    init() throws {
        scenario.calendars += [Scenario.training, Scenario.garden]
        scenario.assign(.commute, to: Scenario.commute)
        try scenario.setTarget(36, from: .january2027)
        for day in Period(.week, containing: .monday).days.prefix(5) {
            scenario.add("Project", on: day, at(9)..<at(16, 30))
        }
        scenario.addCommute(on: [.monday, .tuesday, .wednesday])
        scenario.add("Running", on: .tuesday, at(18)..<at(20), in: Scenario.training)
        scenario.add("Weeding", on: .wednesday, at(12)..<at(14), in: Scenario.garden)
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-wz0d] a calendar that is left out has no hours`() throws {
        scenario.leaveOut(Scenario.garden)
        #expect(try week.otherCalendars == [Scenario.training: "2"])
        let evaluation = scenario.evaluation(of: .monday ... .sunday)
        #expect(evaluation.hours(of: Scenario.garden, on: .monday ... .sunday) == nil)
        #expect(evaluation.events(of: Scenario.garden, on: .wednesday).isEmpty)
        #expect(scenario.titles(of: Scenario.garden).isEmpty)
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-tmp0] the hours of work and their target stay`() throws {
        for _ in 1...2 {
            #expect(try week.actual == "37.5")
            #expect(try week.target == "36")
            #expect(try week.difference == "+1.5")
            #expect(try week.attendance == "60")
            scenario.leaveOut(Scenario.garden)
        }
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-f2sy] a new calendar is shown`() throws {
        scenario.leaveOut(Scenario.garden)
        let choir = CalendarID("choir")
        scenario.calendars.append(choir)
        scenario.add("Rehearsal", on: .thursday, at(19)..<at(20), in: choir)
        #expect(try week.otherCalendars == [Scenario.training: "2", choir: "1"])
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-cd8t] a calendar that is brought back has its hours`() throws
    {
        scenario.leaveOut(Scenario.garden)
        scenario.leaveOut(Scenario.garden, isLeftOut: false)
        #expect(try week.otherCalendars == [Scenario.training: "2", Scenario.garden: "2"])
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-yzmh] all of them can be left out`() throws {
        scenario.leaveOut(Scenario.training)
        #expect(scenario.evaluation(of: .monday ... .sunday).hasOtherCalendars)
        scenario.leaveOut(Scenario.garden)
        #expect(try week.otherCalendars.isEmpty)
        #expect(!scenario.evaluation(of: .monday ... .sunday).hasOtherCalendars)
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-tr0c] [SR-48a4cedc4c57/AK-htcq] a role ends the choice`()
        throws
    {
        scenario.leaveOut(Scenario.garden)
        #expect(scenario.assignment.roles[Scenario.garden] == nil)
        scenario.assign(.work, to: Scenario.garden)
        #expect(scenario.assignment.leftOut.isEmpty)
        // Two hours at noon on Wednesday lie within the work event of that day.
        scenario.add("Weeding", on: .saturday, at(9)..<at(11), in: Scenario.garden)
        #expect(try week.actual == "39.5")
        scenario.assign(nil, to: Scenario.garden)
        #expect(try week.actual == "37.5")
        #expect(try week.otherCalendars[Scenario.garden] == "4")
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-n26j] a deleted calendar is not missing`() throws {
        scenario.leaveOut(Scenario.garden)
        let events = scenario.events
        scenario.removeCalendar(Scenario.garden)
        #expect(scenario.assignment.missing.isEmpty)
        #expect(Figure.allCases.allSatisfy(scenario.rules.knows))
        #expect(try week.actual == "37.5" && week.target == "36" && week.attendance == "60")
        #expect(try week.otherCalendars == [Scenario.training: "2"])
        // It is left out again when it comes back.
        scenario.calendars.append(Scenario.garden)
        scenario.events = events
        #expect(try week.otherCalendars == [Scenario.training: "2"])
    }
}
