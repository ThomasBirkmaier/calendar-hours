import HoursCore
import Testing

@Suite("Show the days behind the attendance rate")
struct AttendanceDaysTests {
    private var scenario = Scenario()

    init() {
        scenario.assign(.commute, to: Scenario.commute)
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-ch49] each recorded day of a week has its kind`() throws {
        scenario.addCommute(on: [.monday])
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        scenario.addWork(on: [.tuesday, .thursday, .friday])
        let kinds = try attendance(on: .monday ... .friday)
        #expect(kinds == [.onSite, .atHome, .dayOff, .atHome, .atHome])
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-pz2n] each recorded day of a month has its kind`() throws {
        let days = Array(Month.february2027.days.prefix(5))
        scenario.addCommute(on: days.prefix(2))
        scenario.addAllDay("Away", on: days[2]...days[2])
        scenario.addWork(on: days.suffix(2))
        let kinds = try attendance(on: Month.february2027.days)
        #expect(kinds.prefix(5) == [.onSite, .onSite, .dayOff, .atHome, .atHome])
        #expect(kinds.dropFirst(5).allSatisfy { $0 == nil })
    }

    @Test
    func `[SR-bd72cb1b3771/AK-jrcz] a day that is not recorded has no kind`() throws {
        #expect(try attendance(on: .monday ... .monday) == [nil])
    }

    private func attendance(on days: ClosedRange<Day>) throws -> [DayRecord.Attendance?] {
        let evaluation = scenario.evaluation(of: days)
        return try days.map { try #require(evaluation.record(of: $0)).attendance }
    }
}
