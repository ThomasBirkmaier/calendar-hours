import HoursCore
import Testing

@testable import HoursScreen

/// The weeks of an opened month and the months of an opened year.
struct PeriodPartTests {
    private var scenario = Scenario()
    private let february = Month(2, of: 2_027)

    /// Returns the hours of the parts of a period by the dates or the name of each one.
    private func hours(of unit: Period.Unit, at day: Day) -> [[String?]] {
        scenario.parts(of: .hours(unit), at: day)
            .map { [$0.name.dates ?? $0.name.title, $0.value.text] }
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-v11d] a month has the hours of its weeks`() {
        for day in [3, 10, 11] {
            scenario.add("Project", on: Day(day, in: february), at(9)..<at(17))
        }
        #expect(
            hours(of: .month, at: february.first) == [
                ["1 – 7 Feb", "8"], ["8 – 14 Feb", "16"], ["15 – 21 Feb", "–"],
                ["22 – 28 Feb", "–"],
            ]
        )
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-j1yz] a week counts only its days in the month`() {
        for day in [Day(31, 12, 2_026), Day(1, 1, 2_027)] {
            scenario.add("Project", on: day, at(9)..<at(17))
        }
        #expect(hours(of: .month, at: Day(7, 1, 2_027)).first == ["28 Dec – 3 Jan", "8"])
        #expect(hours(of: .month, at: Day(31, 12, 2_026)).last == ["28 Dec – 3 Jan", "8"])
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-s0mk] a year has the whole hours of its months`() {
        for day in 0..<10 {
            scenario.add("Project", on: february.first.advanced(by: day), at(5)..<at(20))
        }
        scenario.add("Project", on: Day(1, 3, 2_027), 0..<at(22, 30))
        #expect(
            hours(of: .year, at: february.first).prefix(4) == [
                ["January", "–"], ["February", "150"], ["March", "23"], ["April", "–"],
            ]
        )
        let march = scenario.parts(of: .hours(.year), at: february.first)[2]
        #expect(march.spoken == "March: actual 23 hours")
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-fyp8] a week that two months share is spoken for one`() {
        for (day, hours) in [(Day(30, 9, 2_026), 8), (Day(1, 10, 2_026), 6)] {
            scenario.add("Project", on: day, at(9)..<at(9 + hours))
        }
        let sentences = ["28 to 30 September: actual 8 hours", "1 to 4 October: actual 6 hours"]
        let months = [Day(30, 9, 2_026), Day(1, 10, 2_026)]
            .map { scenario.parts(of: .hours(.month), at: $0).map(\.spoken) }
        #expect([months[0].last, months[1].first] == sentences.map { "Week 40, \($0)" })
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-p8k9] a week is spoken with its dates and hours`() {
        scenario.add("Project", on: Day(9, in: february), at(4)..<at(20))
        #expect(
            scenario.parts(of: .hours(.month), at: february.first)[1].spoken
                == "Week 6, 8 to 14 February: actual 16 hours"
        )
    }
}
