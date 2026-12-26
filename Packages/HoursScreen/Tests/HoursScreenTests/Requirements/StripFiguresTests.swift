import HoursCore
import Testing

@testable import HoursScreen

/// The figures below the weeks of an open month and below the months of an open year.
struct StripFiguresTests {
    private var scenario = Scenario()
    private let february = Month(2, of: 2_027)

    @Test
    mutating func `[SR-1f80bd1043c4/AK-v11d] the hours of each week stand below it`() {
        for day in [3, 10, 11] {
            scenario.add("Project", on: Day(day, in: february), at(9)..<at(17))
        }
        #expect(
            scenario.textsOfWeeks(.hours(.month), at: february.first) == ["8", "16", nil, nil]
        )
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-j1yz] below a week stand only its hours in the month`() {
        for (day, hours) in [(Day(31, 12, 2_026), 8), (Day(1, 1, 2_027), 7)] {
            scenario.add("Project", on: day, at(9)..<at(9 + hours))
        }
        #expect(scenario.textsOfWeeks(.hours(.month), at: Day(1, 1, 2_027)).first == "7")
        #expect(scenario.textsOfWeeks(.hours(.month), at: Day(31, 12, 2_026)).last == "8")
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-s0mk] whole hours stand above the name of each month`() {
        for day in 0..<10 {
            scenario.add("Project", on: february.first.advanced(by: day), at(5)..<at(20))
        }
        scenario.add("Project", on: Day(1, 3, 2_027), 0..<at(22, 30))
        let texts = scenario.textsOfMonths(.hours(.year), at: february.first)
        #expect(texts == ["–", "150", "23"] + Array(repeating: "–", count: 9))
    }

    @Test
    mutating func `no figure below the strip differs from the one on the page`() {
        var dice = Dice(7)
        let year = Period(.year, containing: scenario.today)
        for day in year.days where Int.random(in: 0..<4, using: &dice) > 0 {
            let minutes = Int.random(in: 1...900, using: &dice)
            scenario.add("Project", on: day, at(8)..<(at(8) + minutes))
            if minutes.isMultiple(of: 3) { scenario.addCommute(on: day) }
        }
        for month in year.parts {
            let day = Weeks.thursday(of: Weeks.first(in: month))
            let hours = scenario.textsOfWeeks(.hours(.month), at: day)
            let page = scenario.parts(of: .hours(.month), at: day).map(\.value.content)
            #expect(hours == page && hours.count >= 4)
        }
        for open in [Place.Open.hours(.year), .attendance(.year)] {
            let texts = scenario.textsOfMonths(open, at: scenario.today)
            let page = scenario.parts(of: open, at: scenario.today).map(\.value.text)
            #expect(texts == page && Set(texts).count > 6)
        }
    }

    @Test
    mutating func `the days above the strip have the hours of their week and month`() {
        var dice = Dice(8)
        let month = Period(.month, containing: scenario.today)
        for day in month.days {
            let minutes = Int.random(in: 0...900, using: &dice)
            scenario.add("Project", on: day, at(8)..<(at(8) + minutes))
        }
        let facts = scenario.facts
        let columns = scenario.picture.columns
        for week in Weeks.touching(month) {
            let days = Weeks.week(week).days
            let rows = scenario.days(of: days.lowerBound)
            #expect(rows.count >= 5)
            for row in rows {
                let hours = facts.hours(of: nil, on: row.id...row.id)
                #expect(row.hours.content == hours.map(Formats.british.hours.hoursOfDay).content)
            }
            let sum = facts.hours(of: nil, in: Weeks.week(week), of: Weeks.week(week)).content
            #expect(abs((columns[week]?.hours ?? 0) - (sum ?? .zero) / .hours(1)) < 1e-9)
        }
    }

    @Test
    mutating func `without a commute calendar no month has a rate, but each one its hours`() {
        scenario.add("Project", on: february.first, at(9)..<at(17))
        scenario.addCommute(on: february.first)
        let rates = { [february] (scenario: Scenario) in
            scenario.textsOfMonths(.attendance(.year), at: february.first)
        }
        #expect(rates(scenario) == ["–", "100"] + Array(repeating: "–", count: 10))
        scenario.removeCalendar(Scenario.commute)
        #expect(rates(scenario) == Array(repeating: nil, count: 12))
        let hours = scenario.textsOfMonths(.hours(.year), at: february.first)
        #expect(hours == ["–", "8"] + Array(repeating: "–", count: 10))
    }

    @Test
    mutating func `figures that are not known yet leave their places empty`() {
        scenario.access = .undecided
        #expect(scenario.textsOfWeeks(.hours(.month), at: scenario.today).allSatisfy { $0 == nil })
        let months = scenario.textsOfMonths(.hours(.year), at: scenario.today)
        #expect(months.count == 12 && months.allSatisfy { $0 == nil })
        #expect(scenario.picture.isEmpty)
        scenario.access = .granted
        #expect(!scenario.picture.isEmpty)
    }
}
