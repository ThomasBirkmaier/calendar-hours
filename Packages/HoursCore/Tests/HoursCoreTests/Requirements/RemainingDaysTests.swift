import HoursCore
import Testing

@Suite("Show the remaining on-site days")
struct RemainingDaysTests {
    /// The number of weekdays of each kind, in the order in which they lie in the month.
    private struct Weekdays {
        var onSite = 0
        var atHome = 0
        var empty = 0
        var open = 0

        /// A month with as many weekdays: February 2027 has 20 and January 2027 has 21.
        var month: Month {
            onSite + atHome + empty + open == 21 ? .january2027 : .february2027
        }
    }

    private var scenario = Scenario()

    init() {
        scenario.assign(.commute, to: Scenario.commute)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-mhjh] half a month on the goal needs the same again`()
        throws
    {
        #expect(try remaining(in: .init(onSite: 6, atHome: 4, open: 10), goal: 60) == 6)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-j63y] past days without an event do not count`() throws {
        let weekdays = Weekdays(onSite: 4, atHome: 4, empty: 2, open: 10)
        #expect(try remaining(in: weekdays, goal: 60) == 7)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-fbkr] a goal that is reached needs nothing more`() throws {
        let weekdays = Weekdays(onSite: 9, atHome: 1, empty: 5, open: 5)
        #expect(try remaining(in: weekdays, goal: 60) == 0)
    }

    @Test
    mutating func `more days on site than the goal needs leave none to do`() throws {
        #expect(try remaining(in: .init(onSite: 12, empty: 3, open: 5), goal: 60) == 0)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-jhcd] more days can be needed than are left`() throws {
        #expect(try remaining(in: .init(onSite: 9, atHome: 9, open: 2), goal: 60) == 3)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-jkw9] a rate that rounds up to the goal is enough`() throws {
        #expect(try remaining(in: .init(onSite: 14, atHome: 7), goal: 67) == 0)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-m2qj] without an open day a day can still be missing`()
        throws
    {
        #expect(try remaining(in: .init(onSite: 12, atHome: 9), goal: 60) == 1)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-vhps] days off in a coming month count as attendance`()
        throws
    {
        scenario.addAllDay("Away", on: .monday ... .friday)
        #expect(try remaining(in: .january2027, today: .newYearsEve) == 8)
        let kinds = kinds(in: .january2027, today: .newYearsEve)
        #expect(kinds.count { $0 == .recorded(.dayOff) } == 5)
        #expect(kinds.count { $0 == .open } == 16)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-x125] a past month needs nothing more`() throws {
        scenario.addWork(on: .monday ... .friday)
        #expect(try remaining(in: .january2027, today: Month.february2027.first) == nil)
        #expect(try remaining(in: .january2027, today: .init(31, in: .january2027)) != nil)
    }

    @Test
    func `[SR-b0b4788b2c7d/AK-ycxd] a month whose days are all empty needs nothing`() throws {
        #expect(try remaining(in: .january2027, today: .init(31, in: .january2027)) == nil)
    }

    @Test
    mutating func `[SR-6344ecbbbdb3/AK-v2t3] each weekday has its kind`() {
        let weekdays = Weekdays(onSite: 4, atHome: 4, empty: 2, open: 10)
        let today = fill(weekdays)
        let kinds = kinds(in: weekdays.month, today: today)
        #expect(kinds.prefix(4).allSatisfy { $0 == .recorded(.onSite) })
        #expect(kinds.dropFirst(4).prefix(4).allSatisfy { $0 == .recorded(.atHome) })
        #expect(kinds.dropFirst(8).prefix(2).allSatisfy { $0 == .notRecorded })
        #expect(kinds.dropFirst(10).allSatisfy { $0 == .open })
        #expect(kinds.count == 20)
    }

    @Test
    mutating func `[SR-6344ecbbbdb3/AK-n398] an all-day event at work is not a recorded day`() {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        scenario.addWork(on: [.tuesday])
        let kinds = kinds(in: .january2027, today: .wednesday)
        #expect(kinds[6] == .notRecorded && kinds[7] == .recorded(.atHome))
    }

    private mutating func remaining(in weekdays: Weekdays, goal: Int) throws -> Int? {
        let today = fill(weekdays)
        return try remaining(in: weekdays.month, today: today, goal: goal)
    }

    /// Fills the month of the weekdays and returns its first open day, or else its last day.
    private mutating func fill(_ weekdays: Weekdays) -> Day {
        let days = weekdays.month.days.filter(\.weekday.isWorkingDay)
        let recorded = weekdays.onSite + weekdays.atHome
        scenario.addCommute(on: days.prefix(weekdays.onSite))
        scenario.addWork(on: days.prefix(recorded))
        let open = days.dropFirst(recorded + weekdays.empty)
        return open.first ?? weekdays.month.days.upperBound
    }

    private func remaining(in month: Month, today: Day, goal: Int = 60) throws -> Int? {
        let chosen = OnSiteGoal(percent: goal)
        return scenario.evaluation(of: month.days)
            .remainingDays(in: month, goal: try #require(chosen), today: today)
    }

    /// Returns what each weekday of a month means, from the first one on.
    private func kinds(in month: Month, today: Day) -> [DayKind] {
        let evaluation = scenario.evaluation(of: month.days)
        return month.days.compactMap(evaluation.record).compactMap { DayKind($0, today: today) }
    }
}
