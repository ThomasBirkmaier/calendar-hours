import HoursCore
import Testing

@testable import HoursScreen

/// The titles behind the hours of an other calendar, in the week from 12 to 18 October 2026.
struct TitlesTests {
    private let monday = Day(12, 10, 2_026)
    private var scenario = Scenario()

    init() { scenario.calendars.append("Training") }

    /// Adds an event to the calendar on a weekday, counted from Monday as 0.
    private mutating func add(_ title: String, on weekday: Weekday, _ time: Range<Int>) {
        scenario.add(title, on: monday.advanced(by: weekday.rawValue), time, in: "Training")
    }

    /// Returns the titles once the person has opened the total of the calendar in a period.
    private func titles(after steps: Step..., in unit: Period.Unit = .week) -> [[String]] {
        let open = Step.tap(.other(CalendarID("Training"), unit))
        return scenario.titlePage(after: steps + [open])?.titles.content?.map(\.texts) ?? []
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-zbxn] the most hours stand first, each with its day`() {
        add("Run", on: .tuesday, at(18)..<at(19, 30))
        add("Ride", on: .saturday, at(9)..<at(12))
        #expect(titles() == [["Ride", "Sat 17", "3"], ["Run", "Tue 13", "1.5"]])
        // Only the days of a year need their month.
        #expect(titles(in: .month) == titles())
        #expect(titles(in: .year) == [["Ride", "Sat 17 Oct", "3"], ["Run", "Tue 13 Oct", "1.5"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-c6pf] capitals and spaces make no other title`() {
        add("Run", on: .tuesday, at(18)..<at(19))
        add("run ", on: .thursday, at(18)..<at(19))
        #expect(titles() == [["Run", "2"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-p4ms] an overlap within a title counts once`() {
        add("Run", on: .tuesday, at(18)..<at(19))
        add("Run", on: .tuesday, at(18, 30)..<at(19, 30))
        add("Swim", on: .wednesday, at(7)..<at(8))
        #expect(titles() == [["Run", "1.5"], ["Swim", "Wed 14", "1"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-x4c3] an overlap counts for each title`() {
        add("Ride", on: .saturday, at(9)..<at(12))
        add("Coffee", on: .saturday, at(10)..<at(11))
        #expect(titles() == [["Ride", "Sat 17", "3"], ["Coffee", "Sat 17", "1"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-pz3f] the same hours follow the alphabet`() {
        let named = [Weekday.tuesday: "run", .wednesday: "Swim", .thursday: "Élan"]
        for (weekday, title) in named { add(title, on: weekday, at(18)..<at(19)) }
        add("Elan", on: .friday, at(18)..<at(19))
        add("", on: .saturday, at(18)..<at(19))
        #expect(titles().map { $0[0] } == ["No title", "Elan", "Élan", "run", "Swim"])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-bmk0] all events without a title are one`() {
        add("", on: .tuesday, at(18)..<at(19))
        add("  ", on: .wednesday, at(18)..<at(18, 30))
        add("Run", on: .thursday, at(18)..<at(19))
        #expect(titles() == [["No title", "1.5"], ["Run", "Thu 15", "1"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-xxpt] an event over Sunday night is in both weeks`() {
        scenario.today = Day(13, 1, 2_027)
        scenario.add("Night hike", on: Day(17, 1, 2_027), at(22)..<at(26), in: "Training")
        for (day, date) in [(Day(17, 1, 2_027), "Sun 17"), (Day(18, 1, 2_027), "Mon 18")] {
            let visit = Step.visit(week: Weeks.number(of: day))
            #expect(titles(after: visit) == [["Night hike", "2"]])
            let page = scenario.other("Training", in: .week, at: day)
            #expect(page?.titles.content?.flatMap(\.events).map { $0[0] } == [date])
        }
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-wpqh] each month has its part of an event`() {
        scenario.today = Day(13, 1, 2_027)
        scenario.add("Night hike", on: Day(31, 1, 2_027), at(23)..<at(25), in: "Training")
        let february = Step.visit(week: Weeks.number(of: Day(18, 2, 2_027)))
        #expect(titles(in: .month) == [["Night hike", "1"]])
        #expect(titles(after: february, in: .month) == [["Night hike", "1"]])
        #expect(titles(in: .year) == [["Night hike", "2"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-yych] an all-day event makes no title`() {
        scenario.addAllDay("Rest week", on: monday...monday.advanced(by: 6), in: "Training")
        let page = scenario.titlePage(after: [.tap(.other(CalendarID("Training"), .week))])
        #expect(page?.titles == .known([]) && page?.noEvents == "No events")
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-d0gk] an event without length has its title`() {
        add("Reminder", on: .tuesday, at(18)..<at(18))
        add("Run", on: .tuesday, at(18)..<at(19))
        #expect(titles() == [["Run", "Tue 13", "1"], ["Reminder", "Tue 13", "0"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-mwc1] a quarter of an hour stays one`() {
        for title in ["Run", "Ride", "Swim"] { add(title, on: .tuesday, at(18)..<at(18, 15)) }
        #expect(titles().map { $0[2] } == ["0.25", "0.25", "0.25"])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-n621] the titles of an open month`() {
        scenario.today = Day(10, 2, 2_027)
        scenario.add("Run", on: Day(2, 2, 2_027), at(8)..<at(12), in: "Training")
        for day in [8, 9, 10] {
            scenario.add("Ride", on: Day(day, 2, 2_027), at(9)..<at(12), in: "Training")
        }
        let shown = titles(after: .tap(.hours(.month)), in: .month)
        #expect(shown == [["Ride", "9"], ["Run", "Tue 2", "4"]])
    }

    @Test
    mutating func `[SR-ac44485b21a5/AK-r1qw] ten minutes have two decimals`() {
        add("Run", on: .tuesday, at(18)..<at(18, 10))
        #expect(titles() == [["Run", "0.17"]])
    }
}
