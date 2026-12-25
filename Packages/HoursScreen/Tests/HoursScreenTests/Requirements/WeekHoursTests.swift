import HoursCore
import Testing

@testable import HoursScreen

/// The hours that the home screen shows for a week.
struct WeekHoursTests {
    private var scenario = Scenario()
    private let monday = Day(11, 1, 2_027)
    private let january2027 = Month(1, of: 2_027)

    private var days: ClosedRange<Day> { monday...monday.advanced(by: 4) }
    private var week: WeekPage { scenario.week(of: monday) }

    /// The page of the week on the home screen, once the person has opened its hours.
    private var openWeek: WeekPage? {
        let steps = [Step.visit(week: Weeks.number(of: monday)), .tap(.hours(.week))]
        return scenario.home(after: steps).figures?.week
    }

    init() {
        scenario.today = Day(13, 1, 2_027)
    }

    /// Adds work from midnight on, in one block for each day that it needs.
    private mutating func addWork(_ hours: Int, _ minutes: Int = 0) {
        var rest = at(hours, minutes)
        for day in days where rest > 0 {
            scenario.add("Project", on: day, 0..<min(rest, at(20)))
            rest -= at(20)
        }
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-ssqn] the actual hours of the week`() {
        scenario.add("Project", on: monday, at(9)..<at(12))
        scenario.add("Project", on: monday.advanced(by: 1), at(13)..<at(15, 30))
        #expect(week.hours.actual == .known("5.5"))
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-hf57] five minutes past a tenth round up`() {
        addWork(22, 15)
        #expect(week.hours.actual == .known("22.3"))
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-sp09] a whole number has no decimal place`() {
        addWork(35, 58)
        #expect(week.hours.actual == .known("36"))
    }

    @Test
    mutating func `[SR-475354f2ee89/AK-ztkf] a number has the format of the region`() {
        addWork(22, 30)
        #expect(scenario.week(of: monday, .german).hours.actual == .known("22,5"))
    }

    @Test
    mutating func `[SR-1f5b1473ecb8/AK-bn7v] the target hours of a week without a day off`() throws
    {
        try scenario.setTarget(40, from: january2027)
        #expect(week.hours.target == .known("40") && week.hours.behindActual == "/ 40")
    }

    @Test
    mutating func `[SR-1f5b1473ecb8/AK-wkrh] a week before the first target has no target hours`()
        throws
    {
        try scenario.setTarget(40, from: january2027)
        #expect(scenario.week(of: Day(21, 12, 2_026)).hours.target == .nothing)
    }

    @Test
    mutating func `[SR-1f5b1473ecb8/AK-mcbm] a target from a Saturday on gives none`() throws {
        try scenario.setTarget(40, from: Month(1, of: 2_028))
        #expect(scenario.week(of: Day(27, 12, 2_027)).hours.target == .nothing)
    }

    @Test
    mutating func `[SR-7c0d5e8a6b35/AK-tnc7] a day off lowers the target hours`() throws {
        try scenario.setTarget(40, from: january2027)
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        #expect(week.hours.target == .known("32"))
    }

    @Test
    mutating func `[SR-7c0d5e8a6b35/AK-jh3b] five days off leave no target hours`() throws {
        try scenario.setTarget(40, from: january2027)
        scenario.addAllDay("Hiking", on: days)
        scenario.add("Project", on: monday.advanced(by: 5), at(9)..<at(12))
        #expect(week.hours.target == .known("0"))
    }

    @Test(arguments: zip([38, 40], ["−2", "0"]))
    mutating func `[SR-b572f767c010/AK-y47q] [SR-b572f767c010/AK-yg3p] missing hours have a minus`(
        hours: Int,
        difference: String,
    ) throws {
        try scenario.setTarget(40, from: january2027)
        addWork(hours)
        #expect(openWeek?.difference.content?.text == difference)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-gj0m] additional hours have a plus`() throws {
        try scenario.setTarget(40, from: january2027)
        addWork(41, 30)
        #expect(openWeek?.difference.content?.text == "+1.5")
    }

    @Test
    mutating func `[SR-b572f767c010/AK-t3jj] while nothing is open there is no difference`() throws
    {
        try scenario.setTarget(40, from: january2027)
        addWork(38)
        let shown = scenario.home(after: [.visit(week: Weeks.number(of: monday))]).figures?.week
        #expect(shown?.hours.actual == .known("38") && shown?.hours.target == .known("40"))
        #expect(shown?.difference == .nothing)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-hgcx] without a target there is no difference`() {
        addWork(38)
        #expect(openWeek?.difference == .nothing)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-rfdh] without hours there is no difference`() throws {
        try scenario.setTarget(40, from: january2027)
        #expect(openWeek?.hours.text == "0" && openWeek?.hours.behindActual == "/ 40")
        #expect(openWeek?.difference == .nothing)
        scenario.addAllDay("Hiking", on: days)
        #expect(openWeek?.hours.text == "Off" && openWeek?.difference == .nothing)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-c6c2] the difference fits the hours beside it`() throws {
        try scenario.setTarget(40, from: january2027)
        addWork(22, 15)
        #expect(openWeek?.hours.actual == .known("22.3"))
        #expect(openWeek?.difference.content?.text == "−17.7")
        #expect(
            openWeek?.difference.content?.spoken
                == "This week, 11 to 17 January: 17.7 hours under the target"
        )
    }

    @Test
    mutating func `[SR-b572f767c010/AK-kmkg] a rounded target fits the difference`() throws {
        try scenario.setTarget(40, 6, from: january2027)
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        addWork(32, 2)
        let hours = openWeek?.hours
        #expect(hours?.actual == .known("32") && hours?.target == .known("32.1"))
        #expect(openWeek?.difference.content?.text == "−0.1")
    }
}
