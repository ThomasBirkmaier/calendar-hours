import HoursCore
import Testing

@testable import HoursScreen

/// The attendance rate that the home screen shows for a week.
struct WeekShareTests {
    private var scenario = Scenario()
    private let monday = Day(11, 1, 2_027)

    private var share: ShareFigure { scenario.week(of: monday).share }

    init() {
        scenario.today = Day(13, 1, 2_027)
    }

    /// Adds work from Monday on, on the first days with a commute.
    private mutating func addWork(on days: Int, withCommute commutes: Int) {
        for day in monday..<monday.advanced(by: days) {
            scenario.add("Project", on: day, at(9)..<at(17))
        }
        for day in monday..<monday.advanced(by: commutes) { scenario.addCommute(on: day) }
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-g2bm] two of five days on site`() {
        addWork(on: 5, withCommute: 2)
        #expect(share.percent == .known("40\u{202F}%") && share.part == 0.4)
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-z5w2] days without a record do not count`() {
        addWork(on: 3, withCommute: 1)
        #expect(share.percent == .known("33\u{202F}%"))
    }

    @Test
    func `[SR-34259204ccc7/AK-jmd0] a week without a recorded day has no rate`() {
        #expect(share.percent == .nothing && share.part == 0)
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-j64z] a week off counts as on site`() {
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        #expect(share.percent == .known("100\u{202F}%") && share.part == 1)
    }
}
