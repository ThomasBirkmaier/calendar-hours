import HoursCore
import Testing

@testable import HoursScreen

/// The hours of the other calendars that the home screen shows.
struct OtherCalendarsHoursTests {
    private var scenario = Scenario()
    private let tuesday = Day(12, 1, 2_027)
    private let saturday = Day(16, 1, 2_027)

    init() {
        scenario.today = Day(13, 1, 2_027)
        scenario.calendars += ["Training", "Household"]
    }

    /// Returns the names and the hours that are shown once the person has done some steps, with a
    /// dash for no hours.
    private func shown(after steps: Step...) -> [String] {
        let figures = scenario.home(after: steps).figures?.others?.all ?? []
        return figures.map { "\($0.name) \($0.hours.text ?? "?")" }
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-zbfw] the events of the week add up`() {
        scenario.add("Run", on: tuesday, at(18)..<at(19, 30), in: "Training")
        scenario.add("Ride", on: saturday, at(9)..<at(12), in: "Training")
        #expect(shown() == ["Training 4.5"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-jvz5] overlapping events count once`() {
        scenario.add("Run", on: tuesday, at(18)..<at(19), in: "Training")
        scenario.add("Swim", on: tuesday, at(18, 30)..<at(19, 30), in: "Training")
        #expect(shown() == ["Training 1.5"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-x8nn] each calendar has its own hours`() {
        scenario.add("Run", on: tuesday, at(18)..<at(19), in: "Training")
        scenario.add("Laundry", on: tuesday, at(18)..<at(19), in: "Household")
        #expect(shown() == ["Household 1", "Training 1"])
        #expect(scenario.others()?.all.map(\.hoursNumber) == [1, 1])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-xtm2] an all-day event has no hours`() {
        scenario.addAllDay("Rest", on: tuesday...saturday, in: "Training")
        #expect(shown().isEmpty)
        scenario.add("Run", on: Day(2, 2, 2_027), at(18)..<at(19), in: "Training")
        #expect(shown() == ["Training –"])
        #expect(scenario.others()?.all.map(\.hoursNumber) == [nil])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-khbm] a calendar with a role is no other calendar`() {
        let calendars = [
            Scenario.work, Scenario.vacation, Scenario.holidays, Scenario.commute,
        ]
        for calendar in calendars {
            scenario.add("Event", on: tuesday, at(18)..<at(19), in: calendar)
        }
        #expect(scenario.home(after: []).figures?.week.hours.actual == .known("1"))
        #expect(scenario.others() == nil)
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-yhsf] without its role a calendar is an other one`() {
        scenario.add("Project", on: tuesday, at(9)..<at(17))
        #expect(shown().isEmpty)
        scenario.assign(nil, to: Scenario.work)
        #expect(shown() == ["Office 8"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-x1cr] [SR-a12787a3bdfc/AK-v2kt] an open month or year`() {
        for day in Day(1, 2, 2_027)...Day(10, 2, 2_027) {
            scenario.addOther("Training", 18..<20, on: day)
        }
        for day in Day(1, 3, 2_027)...Day(23, 3, 2_027) {
            scenario.addOther("Training", 8..<18, on: day)
        }
        let february = Step.visit(week: Weeks.number(of: Day(10, 2, 2_027)))
        #expect(shown(after: february, .tap(.hours(.month))) == ["Training 20"])
        #expect(shown(after: february, .tap(.hours(.year))) == ["Training 250"])
        #expect(shown(after: february) == ["Training 6"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-jxgb] a calendar without hours in the week keeps its place`()
    {
        scenario.add("Run", on: Day(2, 3, 2_027), at(18)..<at(19), in: "Training")
        #expect(shown() == ["Training –"])
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-sygc] the hours are rounded`() {
        scenario.add("Run", on: tuesday, at(8)..<at(12, 15), in: "Training")
        #expect(shown() == ["Training 4.3"])
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-jcp6] a missing work calendar leaves them their hours`() {
        scenario.add("Run", on: tuesday, at(8)..<at(12, 30), in: "Training")
        scenario.removeCalendar(Scenario.work)
        #expect(scenario.home(after: []).figures?.week.hours.actual.content == nil)
        #expect(shown() == ["Training 4.5"])
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-xdbc] a calendar is spoken with its period and its hours`() {
        scenario.add("Run", on: tuesday, at(8)..<at(12, 30), in: "Training")
        scenario.add("Laundry", on: Day(2, 2, 2_027), at(18)..<at(19), in: "Household")
        #expect(
            scenario.others()?.all.map(\.spoken) == [
                "Training, This week, 11 to 17 January: 4.5 hours",
                "Household, This week, 11 to 17 January: no hours",
            ]
        )
    }
}
