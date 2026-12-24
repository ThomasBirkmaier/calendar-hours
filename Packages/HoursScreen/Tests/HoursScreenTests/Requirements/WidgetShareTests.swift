import HoursCore
import Testing

@testable import HoursScreen

/// The attendance rates that the medium widget shows.
struct WidgetShareTests {
    private var scenario = Scenario()

    private var week: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    /// Adds an ordinary week, with 3 of 5 days on site, and work on other weekdays of a period.
    private mutating func addWork(on days: Int, withCommute commutes: Int, in unit: Period.Unit) {
        scenario.addOrdinaryDays(week)
        let others = Period(unit, containing: scenario.today).days
            .filter { $0.weekday.isWorkingDay && !week.contains($0) }
        for day in others.prefix(days) { scenario.add("Project", on: day, at(9)..<at(17)) }
        for day in others.prefix(commutes) { scenario.addCommute(on: day) }
    }

    /// The attendance rates of the week, the month and the year.
    private func shares() throws -> [ShareFigure] {
        try scenario.widget(.medium).rows.compactMap(\.share)
    }

    @Test
    mutating func `[SR-d9269c88428c/AK-cth1] 12 of 20 days of the month`() throws {
        addWork(on: 15, withCommute: 9, in: .month)
        let month = try shares()[1]
        #expect(month.percent == .known("60\u{202F}%") && month.part == 0.6)
    }

    @Test
    func `[SR-d9269c88428c/AK-gh13] a month without a recorded day has no rate`() throws {
        #expect(try shares().map(\.percent) == [.nothing, .nothing, .nothing])
    }

    @Test
    mutating func `[SR-d9269c88428c/AK-zc2b] the rates of the week and of the year`() throws {
        addWork(on: 222, withCommute: 141, in: .year)
        let shares = try shares()
        #expect(shares[0].percent == .known("60\u{202F}%"))
        #expect(shares[2].percent == .known("63\u{202F}%"))
    }
}
