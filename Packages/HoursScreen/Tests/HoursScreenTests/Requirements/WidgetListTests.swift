import HoursCore
import Testing

@testable import HoursScreen

/// The weeks in the list of the large widget.
struct WidgetListTests {
    private var scenario = Scenario()
    /// The Mondays of the four weeks before the current one, the newest first.
    private let mondays = [
        Day(4, 1, 2_027), Day(28, 12, 2_026), Day(21, 12, 2_026), Day(14, 12, 2_026),
    ]

    init() {
        scenario.today = Day(13, 1, 2_027)
    }

    @Test
    func `[SR-2f176a635318/AK-txfy] each week has the date of its Monday`() throws {
        let american = try scenario.widget(.large, .american)
        #expect(american.list.map(\.label) == ["Jan 4", "Dec 28", "Dec 21", "Dec 14"])
        #expect(
            try scenario.widget(.large).list.map(\.label) == [
                "4 Jan", "28 Dec", "21 Dec", "14 Dec",
            ]
        )
    }

    @Test
    mutating func `[SR-2f176a635318/AK-fcjc] each week has its actual hours`() throws {
        for (monday, time) in zip(mondays, [(38, 30), (28, 48), (21, 30), (34, 48)]) {
            scenario.addWork(from: monday, time.0, time.1)
        }
        let list = try scenario.widget(.large).list
        #expect(list.map(\.hours.text) == ["38.5", "28.8", "21.5", "34.8"])
        #expect(list.allSatisfy { !$0.isNow && $0.reasons.isEmpty })
    }

    @Test
    mutating func `[SR-2f176a635318/AK-r79h] [SR-edf58fbbb0eb/AK-fjck] days on site are filled`()
        throws
    {
        scenario.addWeek(
            from: mondays[0],
            Array(repeating: at(8), count: 5),
            onSite: [.tuesday, .wednesday],
        )
        let line = try #require(try scenario.widget(.large).list.first?.line)
        #expect(line.blocks.map(\.id) == Array(mondays[0]...mondays[0].advanced(by: 4)))
        #expect(line.blocks.map(\.isFilled) == [false, true, true, false, false])
        #expect(line.blocks.allSatisfy { !$0.isToday })
    }

    @Test
    mutating func `[SR-2f176a635318/AK-qvtw] a week that is off has its reason`() throws {
        scenario.addOrdinaryDays(mondays[3]...mondays[3].advanced(by: 6))
        scenario.addAllDay("Ski trip", on: mondays[2]...mondays[2].advanced(by: 4))
        let list = try scenario.widget(.large).list
        #expect(list.map(\.reasons) == [[], [], ["Ski trip"], []])
        #expect(list[2].hours.actual == .nothing && list[2].line == nil)
        #expect(list[2].spoken == "Week 52, 21 to 27 December: off, Ski trip")
    }
}
