import HoursCore
import Testing

@Suite("Show why a day is off")
struct DayOffReasonTests {
    private static let goodFriday = Day(26, in: .march2027)

    private var scenario = Scenario()

    init() {
        scenario.select("Good Friday", in: .holidays)
        scenario.select("Sick", in: .sickness)
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-twk6] [SR-9ff76a83f7a6/AK-sy0v] a holiday has its title`()
        throws
    {
        let days = Self.goodFriday...Self.goodFriday
        scenario.addAllDay("Good Friday", on: days, in: Scenario.holidays)
        let week = Period(.week, containing: Self.goodFriday).days
        #expect(try reasons(in: week) == [Self.goodFriday: .holiday])
        #expect(try title(on: Self.goodFriday) == "Good Friday")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-cc2q] [SR-9ff76a83f7a6/AK-v0m4] a vacation has its title`()
        throws
    {
        scenario.addAllDay("Hiking", on: .monday ... .wednesday)
        #expect(try reasons(in: .wednesday ... .sunday) == [.wednesday: .vacation])
        #expect(try title(on: .monday) == "Hiking")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-hhds] a sickness has its title`() throws {
        scenario.addAllDay("Sick", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(try reasons(in: .monday ... .sunday) == [.wednesday: .sickness])
        #expect(try title(on: .wednesday) == "Sick")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-dp6v] [SR-9ff76a83f7a6/AK-ydpc] the first reason counts`()
        throws
    {
        scenario.addAllDay("Hiking", on: .wednesday ... .wednesday)
        scenario.addAllDay("Sick", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(try reasons(in: .monday ... .sunday) == [.wednesday: .sickness])
        scenario.addAllDay("Good Friday", on: .wednesday ... .wednesday, in: Scenario.holidays)
        #expect(try reasons(in: .monday ... .sunday) == [.wednesday: .holiday])
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-c7k6] a later week has its days off`() throws {
        let day = Day(10, in: .february2027)
        scenario.addAllDay("Hiking", on: day...day)
        #expect(try reasons(in: Period(.week, containing: day).days) == [day: .vacation])
        #expect(try title(on: day) == "Hiking")
    }

    private func reasons(in days: ClosedRange<Day>) throws -> [Day: DayOff.Reason] {
        let evaluation = scenario.evaluation(of: days)
        return try days.reduce(into: [:]) { reasons, day in
            reasons[day] = try #require(evaluation.record(of: day)).dayOff?.reason
        }
    }

    private func title(on day: Day) throws -> String? {
        try scenario.record(of: day).dayOff?.title.text
    }
}
