import HoursCore
import Testing

@Suite("Show the hours of each title")
struct TitleHoursTests {
    private static let nextMonday = Day(18, in: .january2027)
    private static let february = Month.february2027.first

    private var scenario = Scenario()

    @Test
    mutating func `[SR-ac44485b21a5/AK-zbxn] the title with the most hours comes first`() {
        train("Run", on: .tuesday, at(18)..<at(19, 30))
        train("Ride", on: .saturday, at(9)..<at(12))
        #expect(scenario.titles() == ["Ride 3: 16", "Run 1.5: 12"])
        #expect(total() == "4.5")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-c6pf] capitals and spaces at the ends do not matter`() {
        train("run ", on: .thursday, at(18)..<at(19))
        train("Run", on: .tuesday, at(18)..<at(19))
        #expect(scenario.titles() == ["Run 2: 12, 14"])
        #expect(total() == "2")
    }

    @Test
    mutating func `the first spelling by its text in the period is the one that is shown`() {
        train("RUN", on: Self.nextMonday, at(18)..<at(19))
        train("run", on: .monday, at(18)..<at(19))
        train("Run", on: .tuesday, at(18)..<at(19))
        #expect(scenario.titles() == ["Run 2: 11, 12"])
        #expect(scenario.titles(with: Self.nextMonday) == ["RUN 1: 18"])
        #expect(scenario.titles(in: .month) == ["RUN 3: 11, 12, 18"])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-p4ms] events with the same title count once`() {
        train("Run", on: .tuesday, at(18)..<at(19))
        train("Run", on: .tuesday, at(18, 30)..<at(19, 30))
        train("Swim", on: .wednesday, at(7)..<at(8))
        #expect(scenario.titles() == ["Run 1.5: 12, 12", "Swim 1: 13"])
        #expect(total() == "2.5")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-x4c3] two titles at the same time both count`() {
        train("Ride", on: .saturday, at(9)..<at(12))
        train("Coffee", on: .saturday, at(10)..<at(11))
        #expect(scenario.titles() == ["Ride 3: 16", "Coffee 1: 16"])
        #expect(total() == "3")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-pz3f] the same hours follow the alphabet`() {
        let days = Day.tuesday ... .saturday
        for (title, day) in zip(["run", "Swim", "Élan", "Elan", ""], days) {
            train(title, on: day, at(18)..<at(19))
        }
        #expect(
            scenario.titles() == [" 1: 16", "Elan 1: 15", "Élan 1: 14", "run 1: 12", "Swim 1: 13"]
        )
        #expect(total() == "5")
    }

    @Test
    mutating func `a space before a title does not move it in the alphabet`() {
        for (title, day) in zip([" Swim", "Ride"], [Day.monday, .tuesday]) {
            train(title, on: day, at(18)..<at(19))
        }
        #expect(scenario.titles() == ["Ride 1: 12", " Swim 1: 11"])
    }

    @Test
    mutating func `similar titles stay apart`() {
        train("Run", on: .tuesday, at(18)..<at(19))
        train("Run 5 km", on: .thursday, at(18)..<at(18, 30))
        #expect(scenario.titles() == ["Run 1: 12", "Run 5 km 0.5: 14"])
        #expect(total() == "1.5")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-bmk0] all events without a title belong together`() {
        train("", on: .tuesday, at(18)..<at(19))
        train("  ", on: .wednesday, at(18)..<at(18, 30))
        train("Run", on: .thursday, at(18)..<at(19))
        #expect(scenario.titles() == [" 1.5: 12, 13", "Run 1: 14"])
        #expect(total() == "2.5")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-xxpt] each week has its part of a night`() {
        train("Night hike", on: .sunday, at(22)..<at(26))
        #expect(scenario.titles() == ["Night hike 2: 17"])
        #expect(scenario.titles(with: Self.nextMonday) == ["Night hike 2: 18"])
        #expect(total() == "2" && total(with: Self.nextMonday) == "2")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-wpqh] each month has its part of a night`() {
        train("Night hike", on: Day(31, in: .january2027), at(23)..<at(25))
        #expect(scenario.titles(in: .month) == ["Night hike 1: 31"])
        #expect(scenario.titles(in: .month, with: Self.february) == ["Night hike 1: 1"])
        #expect(scenario.titles(in: .year) == ["Night hike 2: 31"])
        #expect(total(in: .month) == "1" && total(in: .month, with: Self.february) == "1")
        #expect(total(in: .year) == "2")
    }

    @Test
    mutating func `an event of several days stands once, on the first one in the period`() {
        train("Hike", on: .newYearsEve.advanced(by: -1), at(12)..<at(12 + 14 * 24))
        #expect(scenario.titles(in: .month, with: .newYearsEve) == ["Hike 36: 30"])
        #expect(scenario.titles() == ["Hike 60: 11"])
        #expect(scenario.titles(in: .month) == ["Hike 300: 1"])
    }

    @Test
    mutating func `midnight belongs to the week that begins with it`() {
        train("Night hike", on: .sunday, at(22)..<at(24))
        train("Swim", on: Self.nextMonday, 0..<at(1))
        train("Reminder", on: Self.nextMonday, 0..<0)
        #expect(scenario.titles() == ["Night hike 2: 17"])
        #expect(scenario.titles(with: Self.nextMonday) == ["Swim 1: 18", "Reminder 0: 18"])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-yych] an all-day event has no title here`() {
        scenario.addAllDay("Rest week", on: .monday ... .sunday, in: Scenario.training)
        #expect(scenario.titles().isEmpty && total() == nil)
    }

    @Test
    mutating func `planned events count, whatever day it is`() {
        train("Run", on: .tuesday, at(18)..<at(19))
        train("Run", on: .thursday, at(18)..<at(19))
        #expect(scenario.titles() == ["Run 2: 12, 14"])
        #expect(total() == "2")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-d0gk] an event without length is listed with nothing`() {
        train("Reminder", on: .tuesday, at(18)..<at(18))
        train("Run", on: .tuesday, at(18)..<at(19))
        #expect(scenario.titles() == ["Run 1: 12", "Reminder 0: 12"])
        #expect(total() == "1")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-mwc1] quarter hours are exact`() {
        for title in ["Run", "Ride", "Swim"] {
            train(title, on: .tuesday, at(18)..<at(18, 15))
        }
        train("Row", on: .wednesday, at(18)..<at(18, 15))
        train("Row", on: .thursday, at(18)..<at(18, 15))
        #expect(
            scenario.titles() == [
                "Row 0.5: 13, 14", "Ride 0.25: 12", "Run 0.25: 12", "Swim 0.25: 12",
            ]
        )
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-r1qw] ten minutes round to a hundredth`() {
        train("Run", on: .tuesday, at(18)..<at(18, 10))
        #expect(scenario.titles() == ["Run 0.17: 12"])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-n621] a month has its own titles and order`() {
        train("Run", on: Self.february, at(8)..<at(12))
        train("Ride", on: Self.february.advanced(by: 9), at(8)..<at(17))
        train("Run", on: .monday, at(8)..<at(18))
        #expect(scenario.titles(in: .month, with: Self.february) == ["Ride 9: 10", "Run 4: 1"])
        #expect(scenario.titles(in: .year) == ["Run 14: 11, 1", "Ride 9: 10"])
    }

    @Test
    mutating func `each calendar has its own titles, and one with a role has none`() {
        train("Run", on: .monday, at(8)..<at(9))
        scenario.add("Run", on: .monday, at(8)..<at(10), in: Scenario.household)
        scenario.add("Run", on: .monday, at(8)..<at(11), in: Scenario.vacation)
        #expect(scenario.titles() == ["Run 1: 11"])
        #expect(scenario.titles(of: Scenario.household) == ["Run 2: 11"])
        #expect(scenario.titles(of: Scenario.vacation).isEmpty)
        #expect(scenario.titles(of: Scenario.work).isEmpty)
        #expect(scenario.titles(of: nil).isEmpty)
    }

    /// Returns the hours of the calendar itself, as they stand in the line.
    private func total(in unit: Period.Unit = .week, with day: Day = .monday) -> String? {
        try? scenario.shows(unit, of: day).otherCalendars[Scenario.training]
    }

    private mutating func train(_ title: String, on day: Day, _ time: Range<Int>) {
        scenario.add(title, on: day, time, in: Scenario.training)
    }
}
