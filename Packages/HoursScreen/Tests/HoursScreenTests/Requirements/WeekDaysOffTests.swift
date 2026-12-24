import HoursCore
import Testing

@testable import HoursScreen

/// Why days of a week are off, as the home screen shows it.
struct WeekDaysOffTests {
    private var scenario = Scenario()
    private let wednesday = Day(13, 1, 2_027)
    private let goodFriday = Day(26, 3, 2_027)

    init() {
        scenario.today = wednesday
        scenario.select("Good Friday", in: .holidays)
        scenario.addAllDay("Good Friday", on: goodFriday...goodFriday, in: Scenario.holidays)
    }

    private func reasons(of day: Day) -> [WeekPage.DaysOff] {
        if case .daysOff(let days) = scenario.week(of: day).note { days } else { [] }
    }

    @Test
    func `[SR-9ff76a83f7a6/AK-twk6] a holiday`() throws {
        let day = try #require(reasons(of: goodFriday).first)
        #expect(day.weekdays == [.friday])
        #expect(day.reason.title == "Good Friday" && day.reason.kind == "Holiday")
        #expect(day.spoken == "Friday: Holiday, Good Friday")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-cc2q] a day of vacation`() throws {
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        let day = try #require(reasons(of: wednesday).first)
        #expect(day.weekdays == [.wednesday])
        #expect(day.reason.title == "Hiking" && day.reason.kind == "Vacation")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-hhds] a sick day`() throws {
        scenario.addAllDay("Sick", on: wednesday...wednesday, in: Scenario.work)
        let day = try #require(reasons(of: wednesday).first)
        #expect(day.weekdays == [.wednesday])
        #expect(day.reason.title == "Sick" && day.reason.kind == nil)
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-ydpc] sickness goes before vacation`() {
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        scenario.addAllDay("Sick", on: wednesday...wednesday, in: Scenario.work)
        #expect(reasons(of: wednesday).map(\.reason.title) == ["Sick"])
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-dp6v] a holiday goes before sickness and vacation`() {
        scenario.select("New Holiday", in: .holidays)
        scenario.addAllDay("New Holiday", on: wednesday...wednesday, in: Scenario.holidays)
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        scenario.addAllDay("Sick", on: wednesday...wednesday, in: Scenario.work)
        #expect(reasons(of: wednesday).map(\.reason.title) == ["New Holiday"])
    }
}
